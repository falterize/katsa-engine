"""Builds the icon files every platform wants from one PNG (needs Pillow).

    python tools/build/icons.py icon.png outputFolder

Writes icon.ico (Windows, 16..256), icon.icns (macOS), icon.png (Linux, 256) and the Android
mipmap-*/ic_launcher.png set.
"""

from pathlib import Path
import struct
import sys
from io import BytesIO

from PIL import Image

DEFAULT_ICON = Path(__file__).resolve().parents[2] / 'assets' / 'branding' / 'icon.png'
ICO_SIZES = [16, 24, 32, 48, 64, 128, 256]
ANDROID = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
# type code -> pixel size of the PNG stored in the .icns
ICNS = [(b'icp4', 16), (b'icp5', 32), (b'icp6', 64), (b'ic07', 128), (b'ic08', 256), (b'ic09', 512), (b'ic10', 1024)]


def choose(project: Path, info: dict, override: Path | None = None) -> Path:
    """The icon to package: the command-line override, `app.icon` of the project, the engine icon."""
    if override:
        return override
    if info['icon'] and (project / info['icon']).is_file():
        return project / info['icon']
    if info['icon']:
        print(f"note: icon {project / info['icon']} not found, using the engine icon")
    return DEFAULT_ICON


def load(path: Path) -> Image.Image:
    image = Image.open(path).convert('RGBA')
    if image.width != image.height:
        side = max(image.size)
        square = Image.new('RGBA', (side, side), (0, 0, 0, 0))
        square.paste(image, ((side - image.width) // 2, (side - image.height) // 2))
        image = square
    return image


def png_bytes(image: Image.Image, size: int) -> bytes:
    buffer = BytesIO()
    image.resize((size, size), Image.LANCZOS).save(buffer, 'PNG')
    return buffer.getvalue()


def write_ico(image: Image.Image, target: Path):
    """PNG-compressed entries (Windows Vista and later), 256 stored as size 0."""
    entries = [(size, png_bytes(image, size)) for size in ICO_SIZES]
    out = struct.pack('<HHH', 0, 1, len(entries))
    offset = 6 + 16 * len(entries)
    for size, data in entries:
        out += struct.pack('<BBBBHHII', size % 256, size % 256, 0, 0, 1, 32, len(data), offset)
        offset += len(data)
    target.write_bytes(out + b''.join(data for _, data in entries))


def write_icns(image: Image.Image, target: Path):
    body = b''
    for code, size in ICNS:
        data = png_bytes(image, size)
        body += code + struct.pack('>I', len(data) + 8) + data
    target.write_bytes(b'icns' + struct.pack('>I', len(body) + 8) + body)


def build(source: Path, output: Path) -> dict:
    image = load(source)
    output.mkdir(parents=True, exist_ok=True)
    result = {'ico': output / 'icon.ico', 'icns': output / 'icon.icns', 'png': output / 'icon.png'}
    write_ico(image, result['ico'])
    write_icns(image, result['icns'])
    result['png'].write_bytes(png_bytes(image, 256))
    for density, size in ANDROID.items():
        folder = output / f'mipmap-{density}'
        folder.mkdir(exist_ok=True)
        (folder / 'ic_launcher.png').write_bytes(png_bytes(image, size))
    result['android'] = output
    return result


if __name__ == '__main__':
    build(Path(sys.argv[1]), Path(sys.argv[2]))
