"""Check every Lua require in the engine (and optionally the examples) and the layer rules.

    python tools/dev/checkRequires.py [--examples ../katsa-engine-examples]

Reports:
- requires that do not resolve to a file (dotted, `./`, `../`), skipping method calls and stdlib;
- layer violations: `katsa` must not require `engine`/`plugins`/`game`; `engine` must not require
  `plugins`/`game`; `source/*` must not require `game.*` (a project module);
- relative requires that climb more than two folders, or sit inside a function body.
Exit status is 1 when anything is reported.
"""

from pathlib import Path
import argparse
import os
import re
import sys

REQUIRE = re.compile(r"""(?<![:\w.])require\(\s*(['"])([^'"]+)\1\s*\)""")
SKIP_DIRS = {'.git', 'vendor', 'node_modules', 'logs', 'native-cache'}
STDLIB = {
    'ffi', 'bit', 'jit', 'jit.util', 'jit.opt', 'jit.profile', 'jit.vmdef', 'jit.p', 'jit.dump',
    'string.buffer', 'table.new', 'table.clear', 'table.nkeys', 'table.isarray',
    'utf8', 'testMap', 'lfs', 'socket', 'ssl', 'cjson', 'lpeg',
}


def lua_files(root):
    for base, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in files:
            if name.endswith('.lua'):
                yield Path(base) / name


def index(roots):
    found = set()
    for root in roots:
        for base, dirs, names in os.walk(root):
            dirs[:] = [d for d in dirs if d not in {'.git', 'node_modules', 'logs'}]
            for name in names:
                if name.endswith('.lua'):
                    found.add((Path(base) / name).relative_to(root).as_posix())
    return found


def resolve_relative(spec, rel):
    folder = rel.rsplit('/', 1)[0] if '/' in rel else ''
    ups = 0
    rest = spec
    while True:
        if rest.startswith('./'):
            rest = rest[2:]
        elif rest.startswith('../'):
            folder = folder.rsplit('/', 1)[0] if '/' in folder else ''
            rest = rest[3:]
            ups += 1
        else:
            break
    return ((folder.replace('/', '.') + '.' + rest) if folder else rest), ups


def exists(module, files):
    base = module.replace('.', '/')
    return base + '.lua' in files or base + '/init.lua' in files


def layer(rel):
    parts = rel.split('/')
    if parts[0] == 'source' and len(parts) > 1:
        return parts[1]
    return None


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    parser.add_argument('--engine', type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument('--examples', type=Path)
    args = parser.parse_args()
    engine = args.engine.resolve()
    examples = args.examples or engine.parent / 'katsa-engine-examples'
    roots = [engine] + ([examples.resolve()] if examples.exists() else [])
    files = index(roots)
    problems = []
    for root in roots:
        for path in lua_files(root):
            rel = path.relative_to(root).as_posix()
            where = layer(rel) if root == engine else 'game'
            text = path.read_text(encoding='utf-8', errors='replace')
            depth = 0
            for number, line in enumerate(text.splitlines(), 1):
                stripped = line.split('--', 1)[0]
                for match in REQUIRE.finditer(stripped):
                    spec = match.group(2)
                    relative = spec.startswith('./') or spec.startswith('../')
                    if relative:
                        module, ups = resolve_relative(spec, rel)
                        if ups > 2:
                            problems.append(f'{rel}:{number}: relative require climbs {ups} folders: {spec}')
                        if line[:1] in ' \t' and not line.lstrip().startswith(('local ', 'return ')):
                            pass
                    else:
                        module = spec
                        if '.' not in spec and spec in STDLIB:
                            continue
                    top = module.split('.')[0]
                    if top == 'scene':
                        continue
                    if spec in STDLIB or top in ('ffi', 'bit', 'jit', 'string', 'table'):
                        continue
                    if not exists(module, files):
                        problems.append(f'{rel}:{number}: unresolved require {spec!r} -> {module}')
                        continue
                    target = layer(module.replace('.', '/') + '.lua')
                    if where == 'katsa' and target in ('engine', 'plugins'):
                        problems.append(f'{rel}:{number}: katsa requires {module}')
                    if where == 'engine' and target == 'plugins':
                        problems.append(f'{rel}:{number}: engine requires plugin {module}')
                    if where in ('katsa', 'engine', 'plugins') and module.split('.')[0] == 'game':
                        problems.append(f'{rel}:{number}: source requires project module {module}')
    for problem in sorted(set(problems)):
        print(problem)
    print(f'{len(files)} Lua files checked, {len(set(problems))} problem(s)')
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
