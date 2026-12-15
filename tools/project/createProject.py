"""Create a game project: conf.lua, one starter scene and the asset folders.

The engine is not copied: open the project with the engine checkout
(`luajit tools/dev/katsa.lua ../MyGame`). `--bundle-engine` also copies the engine, its
dependencies and the build tools into the project, for a self-contained folder.
"""

from pathlib import Path
import argparse
import re
import shutil
import sys
import tempfile

import sceneTemplate
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'build'))
import restoreEmptyDirs  # noqa: E402


def create(source: Path, target: Path, name: str, identity: str | None = None,
           bundle_engine: bool = False):
    if not re.fullmatch(r'[a-z][a-z0-9-]{0,59}', name):
        raise ValueError('Use a lowercase game name containing letters, digits and hyphens')
    identity = identity or 'katsa-' + name
    if not re.fullmatch(r'[A-Za-z0-9_-]{1,80}', identity):
        raise ValueError('Use a stable save identity with letters, digits, underscores or hyphens')
    source, target = source.resolve(), target.resolve()
    starter = source / 'tools/project/templates/scene'
    if target.exists():
        raise FileExistsError(f'Destination already exists: {target}')
    if target.is_relative_to(source):
        raise ValueError('Create the game outside the engine source folder')
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='katsa-create-', dir=target.parent) as temporary:
        stage = Path(temporary) / 'game'
        shutil.copytree(source / 'tools/project/templates/game', stage)
        sceneTemplate.install(starter, stage / 'game/scenes', 'start')
        if bundle_engine:
            for directory in (
                'source/engine', 'source/katsa', 'vendor', 'assets/shaders',
                'assets/textures/engine', 'assets/fonts/engine', 'tools/run',
                'tools/build',
            ):
                shutil.copytree(source / directory, stage / directory,
                                ignore=shutil.ignore_patterns('__pycache__', '*.pyc'))
            for name_on_disk in ('LICENSE', 'stylua.toml', '.styluaignore', '.editorconfig'):
                shutil.copy2(source / name_on_disk, stage / name_on_disk)
            (stage / 'docs').mkdir(exist_ok=True)
            shutil.copy2(source / 'docs/AGENTS.md', stage / 'docs/AGENTS.md')
            # The packager recreates the project's intentionally empty folders from this list.
            (stage / 'tools/project').mkdir(parents=True, exist_ok=True)
            for category in ('models', 'textures', 'audio', 'shaders', 'fonts'):
                (stage / 'assets' / category).mkdir(parents=True, exist_ok=True)
            restoreEmptyDirs.update(stage, stage / 'tools/project/emptyDirectories.txt')
        else:
            # A project the engine checkout opens; main.lua belongs to the bundled form only.
            (stage / 'main.lua').unlink()
        for category in ('models', 'textures', 'audio', 'shaders', 'fonts'):
            (stage / 'assets' / category).mkdir(parents=True, exist_ok=True)
        shutil.copy2(source / 'assets/branding/icon.png', stage / 'assets' / 'icon.png')
        project = stage / 'conf.lua'
        settings = project.read_text(encoding='utf-8')
        settings = settings.replace("'My Game'", repr(name.replace('-', ' ').title()))
        settings = settings.replace("'katsa-my-game'", repr(identity))
        project.write_text(settings, encoding='utf-8', newline='\n')
        stage.rename(target)
    return target


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('destination', type=Path)
    parser.add_argument('--name', required=True)
    parser.add_argument('--identity', help='Stable application save identity, reused across game updates')
    parser.add_argument('--bundle-engine', action='store_true',
                        help='Also copy the engine, dependencies and build tools into the project')
    args = parser.parse_args()
    print(create(Path(__file__).resolve().parents[2], args.destination, args.name, args.identity,
                 args.bundle_engine))


if __name__ == '__main__':
    main()
