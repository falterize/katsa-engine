"""Create a game project: a 3D scene with a player you walk, run and jump with (keyboard and mouse,
gamepad, touch) and a camera that follows it.

    python tools/project/createProject.py ../my-game --name my-game

The engine is not copied: open the project with the engine checkout
(`luajit tools/dev/katsa.lua ../my-game`). `--bundle-engine` also copies the engine and its build
tools into the project, for a folder that runs and packs on its own.
"""

from pathlib import Path
import argparse
import re
import shutil
import tempfile

import template
import writeLuarc

ENGINE = Path(__file__).resolve().parents[2]
# What a bundled project carries of the engine checkout: the runtime, its dependencies and the
# tools that pack it.
BUNDLE_FOLDERS = (
    'source/engine', 'source/katsa', 'source/plugins', 'vendor', 'assets/shaders',
    'assets/textures/engine', 'assets/fonts/engine', 'tools/run', 'tools/build',
)
BUNDLE_FILES = ('LICENSE', 'stylua.toml', '.styluaignore', '.editorconfig', 'docs/AGENTS.md')
NAME = re.compile(r'[a-z][a-z0-9-]{0,59}')
IDENTITY = re.compile(r'[A-Za-z0-9_-]{1,80}')


def check(target: Path, name: str, identity: str):
    if not NAME.fullmatch(name):
        raise ValueError('Use a lowercase game name of letters, digits and hyphens (my-game)')
    if not IDENTITY.fullmatch(identity):
        raise ValueError('Use a save identity of letters, digits, underscores or hyphens')
    if target.exists():
        raise FileExistsError(f'The folder already exists: {target}')
    if target.is_relative_to(ENGINE):
        raise ValueError('Create the game outside the engine folder')


def bundle(stage: Path):
    """Copies the engine into the project: `main.lua` then starts it without the checkout."""
    template.copy('bundle', stage)
    ignore = shutil.ignore_patterns('__pycache__', '*.pyc')
    for folder in BUNDLE_FOLDERS:
        shutil.copytree(ENGINE / folder, stage / folder, ignore=ignore)
    for name in BUNDLE_FILES:
        (stage / name).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ENGINE / name, stage / name)


def create(target: Path, name: str, identity: str | None = None, bundle_engine: bool = False) -> Path:
    target = target.resolve()
    identity = identity or 'katsa-' + name
    check(target, name, identity)
    target.parent.mkdir(parents=True, exist_ok=True)
    # Built in a temporary folder next to the target: a failure leaves nothing half made.
    with tempfile.TemporaryDirectory(prefix='katsa-create-', dir=target.parent) as temporary:
        stage = Path(temporary) / 'game'
        title = name.replace('-', ' ').title()
        # How the README says to start the game: with the engine checkout, or from its own folder.
        how, run = 'Open it with the engine checkout:', 'luajit tools/dev/katsa.lua ../' + target.name
        if bundle_engine:
            how = 'It carries the engine: pack it into one `.katsa` file from this folder:'
            run = 'python tools/build/packageProject.py --output dist'
        values = {'title': title, 'identity': identity, 'name': name, 'how': how, 'run': run}
        template.copy('project', stage, values)
        template.copy('scene', stage / 'scenes/start')
        (stage / 'assets').mkdir()
        shutil.copy2(ENGINE / 'assets/branding/icon.png', stage / 'assets/icon.png')
        if bundle_engine:
            bundle(stage)
        writeLuarc.write(stage)
        stage.rename(target)
    return target


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('destination', type=Path, help='the new project folder (outside the engine)')
    parser.add_argument('--name', required=True, help='lowercase letters, digits and hyphens')
    parser.add_argument('--identity', help='save folder name, kept across game updates (default katsa-<name>)')
    parser.add_argument('--bundle-engine', action='store_true',
                        help='also copy the engine and its build tools into the project')
    args = parser.parse_args()
    print(create(args.destination, args.name, args.identity, args.bundle_engine))


if __name__ == '__main__':
    main()
