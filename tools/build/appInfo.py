"""Reads the `app` block of a project's conf.lua with the same rules the running game uses.

    python tools/build/appInfo.py [project folder]      (prints the resolved settings as JSON)

LuaJIT evaluates conf.lua and the shared resolver source/katsa/core/system/appInfo.lua, so the defaults
live in one place. `luajit` must be on PATH (or passed to read()).
"""

from pathlib import Path
import json
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]

# argv: conf.lua path (empty: no conf), repository root. Prints `key<TAB>value` lines.
LUA = """
package.path = arg[2] .. '/?.lua;' .. package.path
local conf = arg[1] ~= '' and assert(loadfile(arg[1]))() or {}
local info, problems = require('source.katsa.core.system.appInfo').resolve(conf)
for key, value in pairs(info) do io.write(key, '\\t', value, '\\n') end
for _, problem in ipairs(problems) do io.stderr:write(problem, '\\n') end
"""


def read(project: Path, luajit: str | None = None) -> dict:
    """The resolved settings of `project`/conf.lua (defaults only when there is no conf.lua)."""
    exe = luajit or shutil.which('luajit')
    if exe is None:
        raise RuntimeError('luajit is required to read conf.lua (pass --luajit or add it to PATH)')
    conf = project / 'conf.lua'
    conf_path = str(conf) if conf.is_file() else ''
    command = [exe, '-e', f'arg = {{ [1] = {conf_path!r}, [2] = {str(ROOT)!r} }}\n' + LUA]
    result = subprocess.run(command, capture_output=True, text=True)
    if result.returncode != 0:
        raise RuntimeError(f'Cannot read {project / "conf.lua"}: {result.stderr.strip()}')
    if result.stderr:
        print(result.stderr.strip(), file=sys.stderr)
    info = {}
    for line in result.stdout.split('\n'):
        key, _, value = line.partition('\t')
        if key:
            info[key] = value
    info['icon'] = info.get('icon') or None
    return info


def numeric_version(text: str) -> list[int]:
    """'1.2.3' -> [1, 2, 3, 0] (four numbers, as a Windows version resource wants)."""
    numbers = [min(int(n), 65535) for n in re.findall(r'\d+', text)][:4]
    return numbers + [0] * (4 - len(numbers))


def file_name(info: dict) -> str:
    """File name stem of the packaged program: `assemblyName`, never with path characters."""
    return re.sub(r'[\\/:*?"<>|]+', '_', info['assemblyName']).strip() or 'katsa-game'


if __name__ == '__main__':
    print(json.dumps(read(Path(sys.argv[1]) if len(sys.argv) > 1 else Path('.')), indent=2))
