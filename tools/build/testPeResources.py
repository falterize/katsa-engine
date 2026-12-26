"""Checks peResources.py on a synthetic PE32+ (no Windows toolchain needed).

    python tools/build/testPeResources.py

Builds a tiny executable with a .text section and a .rsrc holding a manifest, patches it, then
checks that: the manifest survives, the icon group points at stored PNGs, the PE still parses with
objdump, and the VERSIONINFO matches what llvm-rc produces for the same fields (when llvm-rc is
installed).
"""

from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import peResources as pr  # noqa: E402

ICON = Path(__file__).resolve().parents[2] / 'assets' / 'branding' / 'icon.png'
INFO = {
    'product': 'Test Game', 'assemblyName': 'TestGame', 'company': 'Test Studio', 'description': 'A test',
    'copyright': '(c) 2026', 'trademark': 'TG(tm)', 'version': '1.2.3', 'informationalVersion': '1.2.3-beta',
    'fileVersion': '1.2.3.4', 'assemblyVersion': '1.0.0.0', 'packageId': 'x', 'icon': None,
}
MANIFEST = b'<assembly manifestVersion="1.0"/>'


def synthetic(rsrc_last=True) -> bytes:
    """PE32+ with .text at 0x1000 and .rsrc at 0x2000 (file alignment 0x200, section alignment 0x1000)."""
    text = b'\xc3' + b'\0' * 0x1FF
    tree = pr.write_tree({24: {1: {0x409: MANIFEST}}}, 0x2000)
    rsrc = tree + b'\0' * (pr.align(len(tree), 0x200) - len(tree))
    headers = bytearray(0x400)
    headers[:2] = b'MZ'
    struct.pack_into('<I', headers, 0x3C, 0x80)
    headers[0x80:0x84] = b'PE\0\0'
    struct.pack_into('<HHIIIHH', headers, 0x84, 0x8664, 2, 0, 0, 0, 240, 0x22)
    opt = 0x98
    struct.pack_into('<H', headers, opt, 0x20B)
    struct.pack_into('<II', headers, opt + 32, 0x1000, 0x200)
    struct.pack_into('<I', headers, opt + 56, 0x3000)
    struct.pack_into('<I', headers, opt + 60, 0x400)
    struct.pack_into('<I', headers, opt + 108, 16)
    struct.pack_into('<II', headers, opt + 0x70 + 16, 0x2000, len(tree))
    sections = opt + 240
    headers[sections:sections + 40] = b'.text\0\0\0' + struct.pack('<IIIIIIHHI', 1, 0x1000, 0x200, 0x400, 0, 0, 0, 0, 0x60000020)
    headers[sections + 40:sections + 80] = b'.rsrc\0\0\0' + struct.pack('<IIIIIIHHI', len(tree), 0x2000, len(rsrc), 0x600, 0, 0, 0, 0, 0x40000040)
    return bytes(headers) + text + rsrc


def check(condition, message):
    print(('ok   ' if condition else 'FAIL ') + message)
    if not condition:
        check.failed = True


check.failed = False


def main():
    patched = pr.patch(synthetic(), INFO, ICON, 'TestGame')
    pe = pr.Pe(patched)
    tree = pr.read_tree(pe)
    check(tree[24][1][0x409] == MANIFEST, 'the manifest resource is kept')
    group = tree[pr.RT_GROUP_ICON][1][pr.LANGUAGE]
    count = struct.unpack_from('<H', group, 4)[0]
    check(count == len(pr.icons.ICO_SIZES) and set(tree[pr.RT_ICON]) == set(range(1, count + 1)), 'one RT_ICON per group entry')
    check(all(png[:8] == b'\x89PNG\r\n\x1a\n' for lang in tree[pr.RT_ICON].values() for png in lang.values()), 'icons are stored as PNG')
    version = tree[pr.RT_VERSION][1][pr.LANGUAGE]
    check(struct.unpack_from('<H', version, 0)[0] == len(version) and b'T\0e\0s\0t\0 \0G\0a\0m\0e\0' in version, 'VERSIONINFO length and product name')
    check(pe.count == 2 and pe.resource_directory()[0] == 0x2000, 'the resource section was rewritten in place')
    check(struct.unpack_from('<I', patched, pe.opt + 56)[0] % 0x1000 == 0, 'SizeOfImage stays aligned')
    again = pr.patch(patched, INFO, ICON, 'TestGame')
    check(pr.read_tree(pr.Pe(again)) == tree, 'patching twice gives the same resources')

    # A host whose .rsrc is not the last section: a new section is added.
    moved = bytearray(synthetic())
    sections = 0x98 + 240
    moved[sections + 40:sections + 80], moved[sections:sections + 40] = bytes(moved[sections:sections + 40]), bytes(moved[sections + 40:sections + 80])
    # (swapping the headers makes .rsrc the first header but it is still the last in the file)
    check(pr.Pe(pr.patch(bytes(moved), INFO, ICON, 'TestGame')).resource_directory()[0] != 0, 'a swapped section order still patches')

    if shutil.which('objdump'):
        with tempfile.TemporaryDirectory() as folder:
            target = Path(folder) / 'a.exe'
            target.write_bytes(patched)
            result = subprocess.run(['objdump', '-p', str(target)], capture_output=True, text=True)
            check(result.returncode == 0 and '.rsrc' in result.stdout, 'objdump reads the patched file')
    if shutil.which('llvm-rc'):
        with tempfile.TemporaryDirectory() as folder:
            rc = Path(folder) / 'v.rc'
            rc.write_text(
                '1 VERSIONINFO\nFILEVERSION 1,2,3,4\nPRODUCTVERSION 1,2,3,0\nFILEFLAGSMASK 0x3f\nFILEFLAGS 0\n'
                'FILEOS 0x40004\nFILETYPE 1\nFILESUBTYPE 0\nBEGIN\nBLOCK "StringFileInfo"\nBEGIN\nBLOCK "040904b0"\nBEGIN\n'
                + ''.join(f'VALUE "{k}", "{v}"\n' for k, v in [
                    ('CompanyName', 'Test Studio'), ('FileDescription', 'A test'), ('FileVersion', '1.2.3.4'),
                    ('InternalName', 'TestGame'), ('LegalCopyright', '(c) 2026'), ('LegalTrademarks', 'TG(tm)'),
                    ('OriginalFilename', 'TestGame.exe'), ('ProductName', 'Test Game'),
                    ('ProductVersion', '1.2.3-beta'), ('Assembly Version', '1.0.0.0')])
                + 'END\nEND\nBLOCK "VarFileInfo"\nBEGIN\nVALUE "Translation", 0x409, 1200\nEND\nEND\n',
                encoding='utf-8',
            )
            res = Path(folder) / 'v.res'
            run = subprocess.run(['llvm-rc', '/FO', str(res), str(rc)], capture_output=True, text=True)
            if run.returncode == 0:
                blob = res.read_bytes()
                # skip the empty 32-byte header resource, then DataSize, HeaderSize and the data
                at = 32
                size, header = struct.unpack_from('<II', blob, at)
                reference = blob[at + header:at + header + size]
                check(reference == version, 'VERSIONINFO is byte-identical to the llvm-rc output')
                if reference != version:
                    print(reference.hex()[:200], '\n', version.hex()[:200])
            else:
                print('skip llvm-rc comparison:', run.stderr.strip()[:100])
    sys.exit(1 if check.failed else 0)


if __name__ == '__main__':
    main()
