"""Write `.luarc.json` for a project so LuaLS knows the globals the engine and `className` define.

    python tools/project/writeLuarc.py <project folder>

The globals are the engine's (`source/engine/core/globals.lua`) and every `className = 'Name'` found in
`scripts/` of the project and of its scenes (the same text rule the engine scans with).
"""

from pathlib import Path
import json
import re
import sys

DECLARATION = re.compile(
    r'''^(?:    |local\s+\w+\s*=\s*\{\s*|return\s*\{\s*)className\s*=\s*['"]([A-Z][A-Za-z0-9]*)['"]''', re.MULTILINE
)
GLOBALS = Path(__file__).resolve().parents[2] / 'source/engine/core/globals.lua'
ENTRY = re.compile(r"^    (\w+) = 'source\.", re.MULTILINE)


def engineGlobals():
    """`katsa` and the names of the registry in source/engine/core/globals.lua."""
    return {'katsa', *ENTRY.findall(GLOBALS.read_text(encoding='utf-8'))}


def classNames(project: Path):
    names = set()
    for scripts in [project / 'scripts', *project.glob('**/scripts')]:
        if not scripts.is_dir():
            continue
        for path in scripts.rglob('*.lua'):
            names.update(DECLARATION.findall(path.read_text(encoding='utf-8')))
    return sorted(names)


def write(project: Path):
    config = {
        '$schema': 'https://raw.githubusercontent.com/LuaLS/vscode-lua/master/setting/schema.json',
        'runtime.version': 'LuaJIT',
        'diagnostics.globals': sorted(engineGlobals() | set(classNames(project))),
    }
    target = project / '.luarc.json'
    target.write_text(json.dumps(config, indent=4) + '\n', encoding='utf-8')
    return target


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    print('wrote', write(Path(sys.argv[1])))
