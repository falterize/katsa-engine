#!/usr/bin/env python3
"""Converts the Remington FBX into a clean glb: Receiver, Pump and Trigger as separate parts.

Needs `assimp` (assimp-utils) on PATH. Every node transform is baked into the vertices, the units
are changed from centimeters to meters, and the gun is turned so that the barrel points along +Z
(the engine's forward) with the origin in the middle of the grip area.

    python tools/convertShotgun.py <GUN.fbx> <texture.png> <out.glb>
"""
import json
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np


def load_glb(path):
    data = Path(path).read_bytes()
    json_len = struct.unpack('<I', data[12:16])[0]
    doc = json.loads(data[20:20 + json_len])
    bin_start = 20 + json_len + 8
    return doc, data[bin_start:]


def accessor(doc, blob, index):
    acc = doc['accessors'][index]
    view = doc['bufferViews'][acc['bufferView']]
    dtype = {5126: '<f4', 5125: '<u4', 5123: '<u2', 5121: 'u1'}[acc['componentType']]
    count = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[acc['type']]
    offset = view.get('byteOffset', 0) + acc.get('byteOffset', 0)
    array = np.frombuffer(blob, dtype=dtype, count=acc['count'] * count, offset=offset)
    return array.reshape(-1, count) if count > 1 else array


def local_matrix(node):
    if 'matrix' in node:
        return np.array(node['matrix'], dtype=np.float64).reshape(4, 4).T
    matrix = np.eye(4)
    if 'scale' in node:
        matrix = np.diag(list(node['scale']) + [1.0]) @ matrix
    if 'rotation' in node:
        x, y, z, w = node['rotation']
        rot = np.array([
            [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
            [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
            [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
        ])
        full = np.eye(4)
        full[:3, :3] = rot
        matrix = full @ matrix
    if 'translation' in node:
        full = np.eye(4)
        full[:3, 3] = node['translation']
        matrix = full @ matrix
    return matrix


def collect(doc, blob):
    """Returns { meshName: (positions, normals, uvs, indices) } in world space."""
    nodes = doc['nodes']
    result = {}

    def walk(index, parent):
        node = nodes[index]
        world = parent @ local_matrix(node)
        if 'mesh' in node:
            mesh = doc['meshes'][node['mesh']]
            for prim in mesh['primitives']:
                if prim.get('mode', 4) != 4:
                    continue
                pos = accessor(doc, blob, prim['attributes']['POSITION']).astype(np.float64)
                nor = accessor(doc, blob, prim['attributes']['NORMAL']).astype(np.float64)
                uv = accessor(doc, blob, prim['attributes']['TEXCOORD_0']).astype(np.float64)
                idx = accessor(doc, blob, prim['indices']).astype(np.uint32)
                pos = (np.c_[pos, np.ones(len(pos))] @ world.T)[:, :3]
                nor = nor @ np.linalg.inv(world[:3, :3])
                nor /= np.maximum(np.linalg.norm(nor, axis=1, keepdims=True), 1e-9)
                result.setdefault(mesh['name'], []).append((pos, nor, uv, idx))
        for child in node.get('children', []):
            walk(child, world)

    scene = doc['scenes'][doc.get('scene', 0)]
    for root in scene['nodes']:
        walk(root, np.eye(4))
    return result


def merge(parts):
    positions, normals, uvs, indices, base = [], [], [], [], 0
    for pos, nor, uv, idx in parts:
        positions.append(pos)
        normals.append(nor)
        uvs.append(uv)
        indices.append(idx + base)
        base += len(pos)
    return (np.vstack(positions), np.vstack(normals), np.vstack(uvs), np.concatenate(indices))


def main(fbx, texture, out):
    with tempfile.TemporaryDirectory() as tmp:
        raw = Path(tmp) / 'raw.glb'
        subprocess.run(['assimp', 'export', fbx, str(raw), '-f', 'glb2'], check=True,
                       stdout=subprocess.DEVNULL)
        doc, blob = load_glb(raw)
    meshes = collect(doc, blob)
    # The FBX also holds loose props lying beside the gun (shells and a canister). One shell is
    # kept as its own part for the casing and reload effects; the rest is dropped.
    groups = {
        'Pump': merge(meshes['PUMP']),
        'Trigger': merge(meshes['TRIGGER']),
        'Receiver': merge(meshes['SHOTGUN']),
        'Shell': merge(meshes['pCylinder15']),
    }
    everything = np.vstack([groups[k][0] for k in ('Pump', 'Trigger', 'Receiver')])
    low, high = everything.min(axis=0), everything.max(axis=0)
    print('extent (cm):', low, high)
    # The long axis is the barrel. Turn it onto +Z, scale to meters, center on the grip.
    extent = high - low
    axis = int(np.argmax(extent))
    print('barrel axis:', 'xyz'[axis])
    # Which end is the muzzle: the end where the model is thinner is not reliable, so the
    # direction is chosen by the pump (it sits in front of the grip, nearer the muzzle).
    pump_c = groups['Pump'][0][:, axis].mean()
    receiver_c = groups['Receiver'][0][:, axis].mean()
    sign = 1.0 if pump_c > receiver_c else -1.0
    # Rotation that maps (axis, sign) to +Z, keeping +Y up.
    rot = np.eye(3)
    if axis == 0:
        rot = np.array([[0, 0, 1], [0, 1, 0], [-1, 0, 0]], dtype=float) if sign > 0 else \
            np.array([[0, 0, -1], [0, 1, 0], [1, 0, 0]], dtype=float)
    elif axis == 2 and sign < 0:
        rot = np.array([[-1, 0, 0], [0, 1, 0], [0, 0, -1]], dtype=float)
    # Origin: right behind the pump on the barrel axis, a bit below the barrel's top.
    center = (low + high) / 2.0
    scale = 0.01
    final = {}
    for name, (pos, nor, uv, idx) in groups.items():
        pos = ((pos - center) @ rot.T) * scale
        nor = nor @ rot.T
        final[name] = (pos, nor, uv, idx)
    allpos = np.vstack([g[0] for g in final.values()])
    print('extent (m):', allpos.min(axis=0), allpos.max(axis=0))
    # The pump pivots around its own center so the code can slide it; store it at the origin.
    pivots = {}
    for name in ('Pump', 'Trigger', 'Shell'):
        pos, nor, uv, idx = final[name]
        pivot = (pos.min(axis=0) + pos.max(axis=0)) / 2.0
        final[name] = (pos - pivot, nor, uv, idx)
        pivots[name] = pivot

    write_glb(out, final, pivots, Path(texture).read_bytes())


def write_glb(out, groups, pivots, png):
    blob = bytearray()
    views, accessors, meshes, nodes = [], [], [], []

    def add(array, ctype, atype, target, minmax=False):
        while len(blob) % 4:
            blob.append(0)
        views.append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': array.nbytes,
                      'target': target})
        blob.extend(array.tobytes())
        acc = {'bufferView': len(views) - 1, 'componentType': ctype, 'count': len(array),
               'type': atype}
        if minmax:
            acc['min'] = array.min(axis=0).tolist()
            acc['max'] = array.max(axis=0).tolist()
        accessors.append(acc)
        return len(accessors) - 1

    for name, (pos, nor, uv, idx) in groups.items():
        uv = uv.copy()
        uv[:, 1] = 1.0 - uv[:, 1] if uv[:, 1].max() <= 1.0 and False else uv[:, 1]
        attrs = {
            'POSITION': add(pos.astype('<f4'), 5126, 'VEC3', 34962, True),
            'NORMAL': add(nor.astype('<f4'), 5126, 'VEC3', 34962),
            'TEXCOORD_0': add(uv.astype('<f4'), 5126, 'VEC2', 34962),
        }
        indices = add(idx.astype('<u4'), 5125, 'SCALAR', 34963)
        meshes.append({'name': name, 'primitives': [
            {'attributes': attrs, 'indices': indices, 'material': 0, 'mode': 4}]})
        node = {'name': name, 'mesh': len(meshes) - 1}
        if name in pivots:
            node['translation'] = [float(v) for v in pivots[name]]
        nodes.append(node)
    while len(blob) % 4:
        blob.append(0)
    views.append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': len(png)})
    blob.extend(png)
    nodes.append({'name': 'Shotgun', 'children': list(range(len(groups)))})
    doc = {
        'asset': {'version': '2.0', 'generator': 'convertShotgun.py'},
        'scene': 0,
        'scenes': [{'nodes': [len(nodes) - 1]}],
        'nodes': nodes,
        'meshes': meshes,
        'materials': [{'name': 'Shotgun', 'pbrMetallicRoughness': {
            'baseColorTexture': {'index': 0}, 'metallicFactor': 0.0, 'roughnessFactor': 1.0}}],
        'textures': [{'source': 0, 'sampler': 0}],
        'samplers': [{'magFilter': 9728, 'minFilter': 9728, 'wrapS': 10497, 'wrapT': 10497}],
        'images': [{'bufferView': len(views) - 1, 'mimeType': 'image/png'}],
        'accessors': accessors,
        'bufferViews': views,
        'buffers': [{'byteLength': len(blob)}],
    }
    text = json.dumps(doc, separators=(',', ':')).encode()
    text += b' ' * (-len(text) % 4)
    total = 12 + 8 + len(text) + 8 + len(blob)
    with open(out, 'wb') as f:
        f.write(struct.pack('<4sII', b'glTF', 2, total))
        f.write(struct.pack('<I4s', len(text), b'JSON') + text)
        f.write(struct.pack('<I4s', len(blob), b'BIN\0') + bytes(blob))


if __name__ == '__main__':
    main(*sys.argv[1:4])
