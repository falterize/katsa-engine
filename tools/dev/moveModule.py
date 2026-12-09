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
    """The dotted module a relative require names (see source/katsa/core/native/relativeRequire.lua)."""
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
        if not rel.endswith('.lua'):
            names[rel] = new_rel
    return names


def rewrite_text(text, rel, world, repo_name, name_map, is_lua):
    pattern_names = sorted(name_map, key=len, reverse=True)
    alt = '|'.join(re.escape(n) for n in pattern_names)
    names = r'(?<![\w./])(?P<name>' + alt + r')(?![\w])' if alt else None
    req = r"(?P<req>(?<![:\w.])require\(\s*(?P<q>['\"])(?P<spec>[^'\"]+)(?P=q)\s*\))"
    # Outside Lua a require() is just text: only the names are replaced.
    combined = re.compile(req + ('|' + names if names else '') if is_lua else names or r'(?!)')
    new_rel = world.new_location(repo_name, rel)[1]

    def replace(match):
        if match.groupdict().get('req') and is_lua:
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
        name = match.group('name')
        return name_map[name]

    return combined.sub(replace, text)


def names_from_plan(moves):
    """old -> new dotted names and slash paths, from the plan alone (no files needed)."""
    names = {}
    for (_, src), (_, dst) in moves:
        if src.endswith('/'):
            names[src.rstrip('/').replace('/', '.')] = dst.rstrip('/').replace('/', '.')
            names[src.rstrip('/')] = dst.rstrip('/')
        elif src.endswith('.lua'):
            names[module_of(src)] = module_of(dst)
            names[src] = dst
    return names


def patch_zips(root, name_map):
    """Scene archives (test fixtures) carry module names too: rewrite their Lua entries."""
    import zipfile
    alt = '|'.join(re.escape(n) for n in sorted(name_map, key=len, reverse=True))
    pattern = re.compile(r'(?<![\w./])(' + alt + r')(?![\w])')
    for base, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in files:
            if not name.endswith('.zip'):
                continue
            path = Path(base) / name
            with zipfile.ZipFile(path) as source:
                entries = [(info, source.read(info.filename)) for info in source.infolist()]
            changed = False
            for index, (info, data) in enumerate(entries):
                if info.filename.endswith('.lua'):
                    text = data.decode('utf-8')
                    new = pattern.sub(lambda m: name_map[m.group(1)], text)
                    if new != text:
                        entries[index] = (info, new.encode('utf-8'))
                        changed = True
            if changed:
                with zipfile.ZipFile(path, 'w', zipfile.ZIP_DEFLATED) as out:
                    for info, data in entries:
                        out.writestr(info, data)
                print('patched archive', path.relative_to(root))


def patch_tars(root, name_map):
    """The same for TAR, TAR.GZ and TGZ archives."""
    import io
    import tarfile
    alt = '|'.join(re.escape(n) for n in sorted(name_map, key=len, reverse=True))
    pattern = re.compile(r'(?<![\w./])(' + alt + r')(?![\w])')
    for base, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in files:
            if not name.endswith(('.tar', '.tar.gz', '.tgz')):
                continue
            path = Path(base) / name
            try:
                with tarfile.open(path) as source:
                    members = [(m, source.extractfile(m).read() if m.isfile() else None)
                               for m in source.getmembers()]
            except tarfile.TarError:
                continue  # a deliberately corrupt fixture
            changed = False
            for index, (member, data) in enumerate(members):
                if data is not None and member.name.endswith('.lua'):
                    new = pattern.sub(lambda m: name_map[m.group(1)], data.decode('utf-8'))
                    if new.encode('utf-8') != data:
                        members[index] = (member, new.encode('utf-8'))
                        changed = True
            if changed:
                with tarfile.open(path, 'w:gz' if name.endswith(('.gz', '.tgz')) else 'w',
                                  format=tarfile.USTAR_FORMAT) as out:
                    for member, data in members:
                        if data is None:
                            out.addfile(member)
                        else:
                            member.size = len(data)
                            out.addfile(member, io.BytesIO(data))
                print('patched archive', path.relative_to(root))


def refresh_sevenzip(root):
    """The 7z fixtures cannot be patched in place: rebuild them from their source folder."""
    folder = root / 'validation/tests/fixtures/lifecycle'
    maker = root / 'tools/testing/makeSevenZip.py'
    if not (folder / 'basic').is_dir() or not maker.exists():
        return
    for name, method in (('basic', 'copy'), ('compressed', 'lzma'), ('compressedLzma2', 'lzma2')):
        subprocess.run([sys.executable, str(maker), str(folder / 'basic'),
                        str(folder / (name + '.7z')), method], check=True, stdout=subprocess.DEVNULL)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    parser.add_argument('plan', type=Path)
    parser.add_argument('--engine', type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument('--examples', type=Path)
    parser.add_argument('--dry-run', action='store_true')
    parser.add_argument('--only-zips', action='store_true',
                        help='after a move was already done: only patch the scene archives')
    args = parser.parse_args()
    engine = Repo('engine', args.engine)
    examples = Repo('examples', args.examples or engine.root.parent / 'katsa-engine-examples')
    moves = parse_plan(args.plan.read_text(encoding='utf-8'), engine, examples)
    if args.only_zips:
        patch_zips(engine.root, names_from_plan(moves))
        patch_tars(engine.root, names_from_plan(moves))
        refresh_sevenzip(engine.root)
        return
    world = World(engine, examples, moves)
    name_map = build_names(world)
    for (src_repo, src), (dst_repo, dst) in moves:
        if src.endswith('/'):  # a whole folder: its dotted and slash prefixes follow
            old, new = src.rstrip('/'), dst.rstrip('/')
            name_map[old.replace('/', '.')] = new.replace('/', '.')
            name_map[old] = new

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
    patch_zips(engine.root, names_from_plan(moves))
    patch_tars(engine.root, names_from_plan(moves))
    refresh_sevenzip(engine.root)
    for repo in (engine, examples):
        subprocess.run(['git', 'add', '-A'], cwd=repo.root, check=True)


if __name__ == '__main__':
    main()
