"""Reads the `app` block of a project's conf.lua with the same defaults as `katsa.app`.

    python tools/build/appInfo.py [project folder]      (prints the resolved settings as JSON)

The conf file is evaluated by LuaJIT (the same interpreter the engine runs), so any valid conf.lua
works. Defaults mirror source/katsa/core/app.lua.
"""

from pathlib import Path
import json
import re
import shutil
import subprocess
import sys

LUA = r"""
local chunk = assert(loadfile(arg[1]))
local conf = chunk()
local app = conf.app or {}
local out = { identity = conf.identity, title = conf.title, version = conf.version }
for key, value in pairs(app) do out['app_' .. key] = value end
local parts = {}
for key, value in pairs(out) do parts[#parts + 1] = key .. '\t' .. tostring(value) end
io.write(table.concat(parts, '\n'))
"""


def numeric_version(text: str) -> str:
    numbers = [str(min(int(n), 65535)) for n in re.findall(r'\d+', text)][:4]
    return '.'.join(numbers + ['0'] * (4 - len(numbers)))


def read(project: Path, luajit: str | None = None) -> dict:
    conf = project / 'conf.lua'
    raw = {}
    if conf.is_file():
        exe = luajit or shutil.which('luajit')
        if exe is None:
            raise RuntimeError('luajit is required to read conf.lua (pass --luajit or add it to PATH)')
        result = subprocess.run([exe, '-e', LUA.replace('arg[1]', repr(str(conf)))], capture_output=True, text=True)
        if result.returncode != 0:
            raise RuntimeError(f'Cannot read {conf}: {result.stderr.strip()}')
        for line in result.stdout.split('\n'):
            key, _, value = line.partition('\t')
            if key:
                raw[key] = value
    identity = raw.get('identity') or 'katsa-game'
    version = raw.get('app_version') or raw.get('version') or '1.0.0'
    get = lambda key, default='': raw.get('app_' + key, default)
    return {
        'product': get('product', raw.get('title') or 'Katsa Game'),
        'assemblyName': get('assemblyName', identity),
        'company': get('company'),
        'description': get('description'),
        'copyright': get('copyright'),
        'trademark': get('trademark'),
        'version': version,
        'informationalVersion': get('informationalVersion', version),
        'fileVersion': get('fileVersion', numeric_version(version)),
        'assemblyVersion': get('assemblyVersion', numeric_version(version)),
        'packageId': get('packageId', 'com.katsa.' + re.sub(r'[^a-z0-9]+', '', identity.lower())),
        'icon': get('icon', None) or None,
    }


def file_name(info: dict) -> str:
    """File name stem of the packaged program: `assemblyName`, never with path characters."""
    return re.sub(r'[\\/:*?"<>|]+', '_', info['assemblyName']).strip() or 'katsa-game'


if __name__ == '__main__':
    folder = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('.')
    print(json.dumps(read(folder), indent=2))
