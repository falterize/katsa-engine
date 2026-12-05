"""Wraps a fused executable in what each platform expects, from the resolved `app` settings.

    linux:   <name>, <name>.png and <name>.desktop next to it
    macos:   <name>.app/Contents/{Info.plist, MacOS/<name>, Resources/icon.icns}
    windows: <name>.exe plus <name>.ico (the icon and version resources are written into the
             executable by peResources.py when the host carries the placeholder resources)
"""

from pathlib import Path
from xml.sax.saxutils import escape
import shutil

import icons


def linux(executable: Path, info: dict, icon_source: Path, output: Path) -> Path:
    output.mkdir(parents=True, exist_ok=True)
    name = executable.name
    built = icons.build(icon_source, output / '.icons')
    shutil.copy(built['png'], output / f'{name}.png')
    shutil.rmtree(output / '.icons')
    (output / f'{name}.desktop').write_text(
        '[Desktop Entry]\nType=Application\n'
        f"Name={info['product']}\nComment={info['description']}\n"
        f'Exec={name}\nIcon={name}\nTerminal=false\nCategories=Game;\n',
        encoding='utf-8',
    )
    return output / f'{name}.desktop'


def macos(executable: Path, info: dict, icon_source: Path, output: Path) -> Path:
    name = executable.name
    bundle = output / f'{name}.app'
    macos_dir, resources = bundle / 'Contents' / 'MacOS', bundle / 'Contents' / 'Resources'
    macos_dir.mkdir(parents=True, exist_ok=True)
    resources.mkdir(parents=True, exist_ok=True)
    shutil.copy(executable, macos_dir / name)
    (macos_dir / name).chmod(0o755)
    built = icons.build(icon_source, output / '.icons')
    shutil.copy(built['icns'], resources / 'icon.icns')
    shutil.rmtree(output / '.icons')
    values = {
        'CFBundleName': info['product'],
        'CFBundleDisplayName': info['product'],
        'CFBundleExecutable': name,
        'CFBundleIdentifier': info['packageId'],
        'CFBundleShortVersionString': info['version'],
        'CFBundleVersion': info['fileVersion'],
        'CFBundleIconFile': 'icon',
        'CFBundlePackageType': 'APPL',
        'NSHumanReadableCopyright': info['copyright'],
        'NSHighResolutionCapable': True,
    }
    rows = []
    for key, value in values.items():
        rows.append(f'    <key>{key}</key>')
        rows.append('    <true/>' if value is True else f'    <string>{escape(str(value))}</string>')
    (bundle / 'Contents' / 'Info.plist').write_text(
        '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0">\n<dict>\n' + '\n'.join(rows) + '\n</dict>\n</plist>\n',
        encoding='utf-8',
    )
    return bundle


def windows(executable: Path, info: dict, icon_source: Path, output: Path) -> Path:
    built = icons.build(icon_source, output / '.icons')
    shutil.copy(built['ico'], output / f'{executable.stem}.ico')
    shutil.rmtree(output / '.icons')
    return output / f'{executable.stem}.ico'
