"""Writes the icon and version information into a Windows executable (PE / PE32+).

    python tools/build/peResources.py katsa.exe out.exe --icon icon.png --info app.json

Pure Python, no Windows tools. It reads the existing resource tree (so the manifest the host was
built with is kept), replaces RT_GROUP_ICON / RT_ICON / RT_VERSION and writes the tree back. Run it
on the host BEFORE the game archive is appended (packageProject.py does): the new tree is stored
in the last section, or in a new `.rsrc` section when the old one is not the last. Signed
executables are refused, as any change would break the signature.
"""

from io import BytesIO
from pathlib import Path
import json
import struct
import sys

RT_ICON, RT_GROUP_ICON, RT_VERSION = 3, 14, 16
LANGUAGE = 0x0409  # English (US); the string table below is 040904b0
ICON_SIZES = [16, 24, 32, 48, 64, 128, 256]


class PeError(Exception):
    pass


def align(value: int, boundary: int) -> int:
    return (value + boundary - 1) // boundary * boundary


# --- parsing ---------------------------------------------------------------------------------

class Pe:
    def __init__(self, data: bytes):
        self.data = bytearray(data)
        if self.data[:2] != b'MZ':
            raise PeError('Not a PE file (no MZ header)')
        self.pe = struct.unpack_from('<I', self.data, 0x3C)[0]
        if self.data[self.pe:self.pe + 4] != b'PE\0\0':
            raise PeError('Not a PE file (no PE signature)')
        self.count = struct.unpack_from('<H', self.data, self.pe + 6)[0]
        optional_size = struct.unpack_from('<H', self.data, self.pe + 20)[0]
        self.opt = self.pe + 24
        magic = struct.unpack_from('<H', self.data, self.opt)[0]
        if magic not in (0x10B, 0x20B):
            raise PeError('Unknown optional header magic %#x' % magic)
        self.directories = self.opt + (0x60 if magic == 0x10B else 0x70)
        self.sections_at = self.opt + optional_size
        self.section_alignment, self.file_alignment = struct.unpack_from('<II', self.data, self.opt + 32)
        self.headers_size = struct.unpack_from('<I', self.data, self.opt + 60)[0]
        if struct.unpack_from('<II', self.data, self.directories + 4 * 8) != (0, 0):
            raise PeError('The executable is signed; patch it before signing')

    def sections(self):
        result = []
        for index in range(self.count):
            at = self.sections_at + index * 40
            name = bytes(self.data[at:at + 8]).rstrip(b'\0').decode('latin1')
            vsize, va, raw_size, raw_at = struct.unpack_from('<IIII', self.data, at + 8)
            result.append({'at': at, 'name': name, 'vsize': vsize, 'va': va, 'raw_size': raw_size, 'raw_at': raw_at})
        return result

    def rva_to_offset(self, rva: int) -> int:
        for section in self.sections():
            if section['va'] <= rva < section['va'] + max(section['vsize'], section['raw_size']):
                return section['raw_at'] + rva - section['va']
        raise PeError('RVA %#x is outside every section' % rva)

    def resource_directory(self):
        return struct.unpack_from('<II', self.data, self.directories + 2 * 8)


def read_tree(pe: Pe) -> dict:
    """{type: {name: {language: bytes}}}; keys are ints or str."""
    rva, size = pe.resource_directory()
    if rva == 0 or size == 0:
        return {}
    base = pe.rva_to_offset(rva)
    data = pe.data

    def name_of(raw: int):
        if raw & 0x80000000:
            at = base + (raw & 0x7FFFFFFF)
            length = struct.unpack_from('<H', data, at)[0]
            return bytes(data[at + 2:at + 2 + length * 2]).decode('utf-16-le')
        return raw

    def entries(at: int):
        named, ids = struct.unpack_from('<HH', data, at + 12)
        for index in range(named + ids):
            name, target = struct.unpack_from('<II', data, at + 16 + index * 8)
            yield name_of(name), target

    tree = {}
    for type_key, type_target in entries(base):
        if not type_target & 0x80000000:
            continue
        names = tree.setdefault(type_key, {})
        for name_key, name_target in entries(base + (type_target & 0x7FFFFFFF)):
            if not name_target & 0x80000000:
                continue
            languages = names.setdefault(name_key, {})
            for language, leaf in entries(base + (name_target & 0x7FFFFFFF)):
                data_rva, data_size = struct.unpack_from('<II', data, base + leaf)
                at = pe.rva_to_offset(data_rva)
                languages[language] = bytes(data[at:at + data_size])
    return tree


# --- writing ---------------------------------------------------------------------------------

def write_tree(tree: dict, section_va: int) -> bytes:
    """Serialises the tree as a resource section that will be loaded at `section_va`."""

    def ordered(keys):
        return sorted((k for k in keys if isinstance(k, str)), key=str.upper) + sorted(k for k in keys if isinstance(k, int))

    # Layout: all directories, then the name strings, then the data entries, then the data.
    directories, strings, leaves, blobs = [], BytesIO(), [], []
    root_keys = ordered(tree)
    plan = []  # (offset, count named, count ids, [(key, target kind, ref)])
    size = 16 + 8 * len(root_keys)
    type_offsets, name_offsets = {}, {}
    for type_key in root_keys:
        type_offsets[type_key] = size
        size += 16 + 8 * len(tree[type_key])
    for type_key in root_keys:
        for name_key in ordered(tree[type_key]):
            name_offsets[(type_key, name_key)] = size
            size += 16 + 8 * len(tree[type_key][name_key])
    leaf_count = sum(len(langs) for names in tree.values() for langs in names.values())
    strings_at = size
    string_offsets = {}
    for key in {k for k in root_keys if isinstance(k, str)} | {n for t in tree.values() for n in t if isinstance(n, str)}:
        string_offsets[key] = strings_at + strings.tell()
        strings.write(struct.pack('<H', len(key)) + key.encode('utf-16-le'))
    leaves_at = align(strings_at + strings.tell(), 4)
    data_at = leaves_at + 16 * leaf_count

    def key_field(key):
        return (0x80000000 | string_offsets[key]) if isinstance(key, str) else key

    def directory(keys, targets):
        named = sum(1 for k in keys if isinstance(k, str))
        out = struct.pack('<IIHHHH', 0, 0, 0, 0, named, len(keys) - named)
        for key in keys:
            out += struct.pack('<II', key_field(key), targets[key])
        return out

    out = BytesIO()
    out.write(directory(root_keys, {k: 0x80000000 | type_offsets[k] for k in root_keys}))
    for type_key in root_keys:
        keys = ordered(tree[type_key])
        out.write(directory(keys, {k: 0x80000000 | name_offsets[(type_key, k)] for k in keys}))
    leaf_index, blob_cursor = 0, data_at
    leaf_targets, blob_bytes = {}, BytesIO()
    for type_key in root_keys:
        for name_key in ordered(tree[type_key]):
            for language in sorted(tree[type_key][name_key]):
                leaf_targets[(type_key, name_key, language)] = leaves_at + 16 * leaf_index
                leaf_index += 1
    for type_key in root_keys:
        for name_key in ordered(tree[type_key]):
            keys = sorted(tree[type_key][name_key])
            out.write(directory(keys, {k: leaf_targets[(type_key, name_key, k)] for k in keys}))
    out.write(strings.getvalue())
    out.write(b'\0' * (leaves_at - out.tell()))
    for type_key in root_keys:
        for name_key in ordered(tree[type_key]):
            for language in sorted(tree[type_key][name_key]):
                payload = tree[type_key][name_key][language]
                out.write(struct.pack('<IIII', section_va + blob_cursor, len(payload), 0, 0))
                blob_bytes.write(payload + b'\0' * (align(len(payload), 4) - len(payload)))
                blob_cursor += align(len(payload), 4)
    out.write(blob_bytes.getvalue())
    return out.getvalue()


def store_tree(pe: Pe, tree: dict) -> bytes:
    """Returns the executable with `tree` as its resources."""
    sections = pe.sections()
    old_rva, old_size = pe.resource_directory()
    last = max(sections, key=lambda s: s['raw_at'])
    old = next((s for s in sections if old_rva and s['va'] <= old_rva < s['va'] + max(s['vsize'], s['raw_size'])), None)
    data = pe.data
    in_place = old is not None and old is last and old['va'] == max(s['va'] for s in sections) and old_rva == old['va']
    if in_place:
        section_va, raw_at, header_at = old['va'], old['raw_at'], old['at']
    else:
        section_va = align(max(s['va'] + max(s['vsize'], 1) for s in sections), pe.section_alignment)
        raw_at = align(max(max(s['raw_at'] + s['raw_size'] for s in sections), 0), pe.file_alignment)
        header_at = pe.sections_at + pe.count * 40
        first_raw = min(s['raw_at'] for s in sections if s['raw_size'])
        if header_at + 40 > min(first_raw, pe.headers_size):
            raise PeError('No room for another section header; build the host with a resource section')
    blob = write_tree(tree, section_va)
    raw_size = align(len(blob), pe.file_alignment)
    del data[raw_at:]
    data.extend(b'\0' * (raw_at - len(data)))
    data.extend(blob + b'\0' * (raw_size - len(blob)))
    flags = 0x40000040  # initialised data, readable
    data[header_at:header_at + 40] = b'.rsrc\0\0\0' + struct.pack('<IIIIIIHHI', len(blob), section_va, raw_size, raw_at, 0, 0, 0, 0, flags)
    if not in_place:
        struct.pack_into('<H', data, pe.pe + 6, pe.count + 1)
    struct.pack_into('<II', data, pe.directories + 2 * 8, section_va, len(blob))
    image_size = align(section_va + len(blob), pe.section_alignment)
    struct.pack_into('<I', data, pe.opt + 56, image_size)
    struct.pack_into('<I', data, pe.opt + 64, 0)  # checksum: zero is accepted for user programs
    return bytes(data)


# --- icon and version information -------------------------------------------------------------

def icon_resources(png_path: Path):
    """(RT_ICON entries {id: png bytes}, RT_GROUP_ICON bytes)."""
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import icons

    image = icons.load(png_path)
    entries = {}
    group = struct.pack('<HHH', 0, 1, len(ICON_SIZES))
    for index, size in enumerate(ICON_SIZES, 1):
        png = icons.png_bytes(image, size)
        entries[index] = png
        group += struct.pack('<BBBBHHIH', size % 256, size % 256, 0, 0, 1, 32, len(png), index)
    return entries, group


def _utf16(text: str) -> bytes:
    return text.encode('utf-16-le') + b'\0\0'


def _block(key: str, value: bytes, children: bytes, text: bool, value_length: int) -> bytes:
    """One VS_VERSIONINFO node: length, value length, type, key, padding, value, padding, children."""
    head = struct.pack('<HHH', 0, value_length, 1 if text else 0) + _utf16(key)
    head += b'\0' * (align(len(head), 4) - len(head))
    body = head + value
    if children:
        body += b'\0' * (align(len(body), 4) - len(body)) + children
    return struct.pack('<H', len(body)) + body[2:]


def numeric(text: str):
    numbers = []
    for part in ''.join(c if c.isdigit() else ' ' for c in text).split():
        numbers.append(min(int(part), 65535))
    return (numbers + [0] * 4)[:4]


def version_info(info: dict, file_name: str) -> bytes:
    file_version, product_version = numeric(info['fileVersion']), numeric(info['version'])
    fixed = struct.pack(
        '<IIIIIIIIIIIII', 0xFEEF04BD, 0x00010000,
        file_version[0] << 16 | file_version[1], file_version[2] << 16 | file_version[3],
        product_version[0] << 16 | product_version[1], product_version[2] << 16 | product_version[3],
        0x3F, 0, 0x00040004, 1, 0, 0, 0,  # mask, flags, VOS_NT_WINDOWS32, VFT_APP, subtype, date
    )
    pairs = [
        ('CompanyName', info['company']),
        ('FileDescription', info['description'] or info['product']),
        ('FileVersion', info['fileVersion']),
        ('InternalName', file_name),
        ('LegalCopyright', info['copyright']),
        ('LegalTrademarks', info['trademark']),
        ('OriginalFilename', file_name + '.exe'),
        ('ProductName', info['product']),
        ('ProductVersion', info['informationalVersion']),
        ('Assembly Version', info['assemblyVersion']),
    ]
    strings = b''
    for key, value in pairs:
        text = _utf16(value)
        strings += _block(key, text, b'', True, len(text) // 2)
        strings += b'\0' * (align(len(strings), 4) - len(strings))
    table = _block('040904b0', b'', strings, True, 0)
    table += b'\0' * (align(len(table), 4) - len(table))
    string_info = _block('StringFileInfo', b'', table, True, 0)
    string_info += b'\0' * (align(len(string_info), 4) - len(string_info))
    var = _block('Translation', struct.pack('<HH', 0x0409, 0x04B0), b'', False, 4)
    var_info = _block('VarFileInfo', b'', var, True, 0)
    children = string_info + var_info
    return _block('VS_VERSION_INFO', fixed, children, False, len(fixed))


def patch(exe: bytes, info: dict, icon_png: Path, file_name: str) -> bytes:
    pe = Pe(exe)
    tree = read_tree(pe)
    entries, group = icon_resources(icon_png)
    tree[RT_ICON] = {key: {LANGUAGE: png} for key, png in entries.items()}
    tree[RT_GROUP_ICON] = {1: {LANGUAGE: group}}
    tree[RT_VERSION] = {1: {LANGUAGE: version_info(info, file_name)}}
    return store_tree(pe, tree)


def main():
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('target', type=Path)
    parser.add_argument('--icon', type=Path, required=True)
    parser.add_argument('--info', type=Path, required=True, help='JSON from appInfo.py')
    args = parser.parse_args()
    info = json.loads(args.info.read_text(encoding='utf-8'))
    args.target.write_bytes(patch(args.source.read_bytes(), info, args.icon, args.target.stem))


if __name__ == '__main__':
    main()
