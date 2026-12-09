"""Move Lua modules and rewrite every reference to them.

    python tools/dev/moveModule.py plan.txt [--dry-run] [--examples ../katsa-engine-examples]

A plan is a text file with one move per line, `old -> new`, paths relative to the engine repository.
A path starting with `@examples:` is relative to the examples repository. A trailing `/` moves a
whole folder. Blank lines and `# comments` are ignored.

What it rewrites (in both repositories):
- `require('...')` in Lua files: dotted, `./` and `../` forms. A relative require of a moved module
  (or in a moved file) is regenerated in the shortest allowed form (`./`, `../`, `../../`) and falls
  back to the absolute dotted name when the target is farther away.
- Everything else that names a moved module as text (module-name strings, `source/x/y.lua` paths,
  docs): one pass over all text files, longest name first.
No alias is left behind. Run `tools/dev/checkRequires.py` before and after.
"""

from pathlib import Path
import argparse
import os
import re
import shutil
import subprocess
import sys

TEXT = {'.lua', '.md', '.py', '.json', '.yml', '.yaml', '.txt', '.sh', '.toml', '.c', '.h', '.glsl'}
SKIP_DIRS = {'.git', 'vendor', 'node_modules', '__pycache__', 'native-cache', 'logs'}
REQUIRE = re.compile(r"""(?<![:\w.])require\(\s*(['"])([^'"]+)\1\s*\)""")


class Repo:
    def __init__(self, name, root):
        self.name, self.root = name, Path(root).resolve()


def parse_plan(text, engine, examples):
    moves = []
    for line in text.splitlines():
        line = line.split('#', 1)[0].strip()
        if not line:
            continue
        old, new = [part.strip() for part in line.split('->')]
        moves.append((locate(old, engine, examples), locate(new, engine, examples)))
    return moves


def locate(spec, engine, examples):
    if spec.startswith('@examples:'):
        return examples, spec[len('@examples:'):]
    return engine, spec


def all_files(repo):
    for base, dirs, files in os.walk(repo.root):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in files:
            yield Path(base) / name


def module_of(rel):
    """'source/engine/core/x.lua' -> 'source.engine.core.x'; init.lua names its folder."""
    parts = rel[:-4].split('/')
    if parts[-1] == 'init' and len(parts) > 1:
        parts = parts[:-1]
    return '.'.join(parts)


class World:
    """The files of both repositories (old layout) and where each one is going."""

    def __init__(self, engine, examples, moves):
        self.repos = [engine, examples]
        self.files = {}  # (repo name, rel) -> Path
        for repo in self.repos:
            for path in all_files(repo):
                self.files[(repo.name, path.relative_to(repo.root).as_posix())] = path
        self.moved = {}  # (repo name, old rel) -> (repo name, new rel)
        for (src_repo, src), (dst_repo, dst) in moves:
            if src.endswith('/'):
                prefix = src
                found = [r for (n, r) in self.files if n == src_repo.name and r.startswith(prefix)]
                if not found:
                    sys.exit(f'Nothing to move under {src_repo.name}:{src}')
                for rel in found:
                    self.moved[(src_repo.name, rel)] = (dst_repo.name, dst + rel[len(prefix):])
            else:
                if (src_repo.name, src) not in self.files:
                    sys.exit(f'Missing file: {src_repo.name}:{src}')
                self.moved[(src_repo.name, src)] = (dst_repo.name, dst)

    def new_location(self, repo, rel):
        return self.moved.get((repo, rel), (repo, rel))

    def find(self, module):
        """The file a dotted module name resolves to in the old layout, or None."""
        base = module.replace('.', '/')
        for repo in self.repos:
            for candidate in (base + '.lua', base + '/init.lua'):
                if (repo.name, candidate) in self.files:
                    return repo.name, candidate
        return None


def resolve_relative(spec, rel):
    """The dotted module a relative require names (see source/katsa/core/relativeRequire.lua)."""
    folder = rel.rsplit('/', 1)[0] if '/' in rel else ''
    rest = spec
    while True:
        if rest.startswith('./'):
            rest = rest[2:]
        elif rest.startswith('../'):
            folder = folder.rsplit('/', 1)[0] if '/' in folder else ''
            rest = rest[3:]
        else:
            break
    return (folder.replace('/', '.') + '.' + rest) if folder else rest


def relative_spec(requirer_rel, target_module):
    """Shortest of './', '../', '../../' that reaches the module; None when it is farther away."""
    folder = requirer_rel.rsplit('/', 1)[0].split('/') if '/' in requirer_rel else []
    parts = target_module.split('.')
    for ups in range(0, 3):
        keep = folder[: len(folder) - ups] if ups <= len(folder) else None
        if keep is None:
            break
        if parts[: len(keep)] == keep and len(parts) > len(keep):
            rest = '.'.join(parts[len(keep):])
            return ('./' if ups == 0 else '../' * ups) + rest
    return None


def build_names(world):
    """old name -> new name for dotted modules and slash paths, from the moved files."""
    names = {}
    for (repo, rel), (new_repo, new_rel) in world.moved.items():
        if not rel.endswith('.lua'):
            continue
        names[module_of(rel)] = module_of(new_rel)
        names[rel] = new_rel
    for (repo, rel), (new_repo, new_rel) in world.moved.items():
        if not rel.endswith('.lua') and True:
            names[rel] = new_rel
    return names


def folder_names(world):
    """Folder moves also rename every dotted/slash prefix below them."""
    folders = {}
    seen = set()
    for (repo, rel), (new_repo, new_rel) in world.moved.items():
        old_parts, new_parts = rel.split('/'), new_rel.split('/')
        # longest common suffix of the file name; the rest is the folder that moved
        i = 1
        while i < min(len(old_parts), len(new_parts)) and old_parts[-i - 1] == new_parts[-i - 1]:
            i += 1
        old_folder, new_folder = '/'.join(old_parts[:-i]), '/'.join(new_parts[:-i])
        if old_folder and old_folder != new_folder and (old_folder, new_folder) not in seen:
            seen.add((old_folder, new_folder))
            folders[old_folder] = new_folder
    return folders


def rewrite_text(text, rel, world, repo_name, name_map, is_lua):
    pattern_names = sorted(name_map, key=len, reverse=True)
    alt = '|'.join(re.escape(n) for n in pattern_names)
    combined = re.compile(
        r"(?P<req>(?<![:\w.])require\(\s*(?P<q>['\"])(?P<spec>[^'\"]+)(?P=q)\s*\))"
        + (r'|(?<![\w./])(?P<name>' + alt + r')(?![\w])' if alt else '')
    )
    new_rel = world.new_location(repo_name, rel)[1]

    def replace(match):
        if match.group('req') and is_lua:
            spec = match.group('spec')
            relative = spec.startswith('./') or spec.startswith('../')
            module = resolve_relative(spec, rel) if relative else spec
            target = world.find(module)
            if not target:
                return match.group(0)
            target_new = world.new_location(*target)
            changed = target_new != target or new_rel != rel
            if not changed:
                return match.group(0)
            new_module = module_of(target_new[1])
            if relative:
                spec_new = relative_spec(new_rel, new_module) or new_module
            else:
                if target_new == target:
                    return match.group(0)
                spec_new = new_module
            q = match.group('q')
            return f'require({q}{spec_new}{q})'
        if match.group('req'):
            return match.group(0)
        name = match.group('name')
        return name_map[name]

    return combined.sub(replace, text)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    parser.add_argument('plan', type=Path)
    parser.add_argument('--engine', type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument('--examples', type=Path)
    parser.add_argument('--dry-run', action='store_true')
    args = parser.parse_args()
    engine = Repo('engine', args.engine)
    examples = Repo('examples', args.examples or engine.root.parent / 'katsa-engine-examples')
    moves = parse_plan(args.plan.read_text(encoding='utf-8'), engine, examples)
    world = World(engine, examples, moves)
    name_map = build_names(world)
    for old_folder, new_folder in folder_names(world).items():
        # dotted prefixes of whole folders (only for folders whose files are all Lua modules)
        name_map.setdefault(old_folder.replace('/', '.'), new_folder.replace('/', '.'))
        name_map.setdefault(old_folder + '/', new_folder + '/')
        name_map.setdefault(old_folder, new_folder)

    changed = 0
    results = []
    for (repo_name, rel), path in world.files.items():
        if path.suffix not in TEXT:
            continue
        try:
            text = path.read_text(encoding='utf-8', newline='')
        except UnicodeDecodeError:
            continue
        new_text = rewrite_text(text, rel, world, repo_name, name_map, path.suffix == '.lua')
        if new_text != text:
            changed += 1
        results.append(((repo_name, rel), path, new_text, text))
    print(f'{len(world.moved)} files move, {changed} files change text')
    if args.dry_run:
        return
    by_name = {engine.name: engine, examples.name: examples}
    # write the new text first (old paths), then move the files
    for _, path, new_text, text in results:
        if new_text != text:
            path.write_text(new_text, encoding='utf-8', newline='')
    for (repo_name, rel), (new_repo, new_rel) in sorted(world.moved.items()):
        source = by_name[repo_name].root / rel
        target = by_name[new_repo].root / new_rel
        target.parent.mkdir(parents=True, exist_ok=True)
        if repo_name == new_repo:
            subprocess.run(['git', 'mv', '-k', str(source), str(target)], cwd=by_name[repo_name].root,
                           check=True)
        else:
            shutil.move(str(source), str(target))
    for repo in (engine, examples):
        subprocess.run(['git', 'add', '-A'], cwd=repo.root, check=True)


if __name__ == '__main__':
    main()
