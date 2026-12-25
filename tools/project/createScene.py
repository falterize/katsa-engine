"""Add a scene made from the starter scene to a project; an existing scene is never overwritten.

    python tools/project/createScene.py ../my-game --name myLevel
"""

from pathlib import Path
import argparse
import re

import template

SCENE_NAME = re.compile(r'[a-z][A-Za-z0-9]{0,59}')


def scenes_folder(project: Path, override: str | None) -> Path:
    """The project's scene folder: --scenes, else `scenes = '...'` of its conf.lua, else scenes/."""
    if override:
        return project / override
    conf = project / 'conf.lua'
    if conf.is_file():
        found = re.search(r"\bscenes\s*=\s*'([^']+)'", conf.read_text(encoding='utf-8'))
        if found:
            return project / found.group(1)
    return project / 'scenes'


def free_name(scenes: Path, name: str) -> str:
    """`name`, or `name2`, `name3` ... when that folder exists."""
    candidate, number = name, 2
    while (scenes / candidate).exists():
        candidate = f'{name}{number}'
        number += 1
    return candidate


def create(project: Path, name: str, scenes: str | None = None) -> tuple[Path, str]:
    """Returns (path, name): the name differs from the requested one when that was taken."""
    if not SCENE_NAME.fullmatch(name):
        raise ValueError('Use a lower camel case scene name: letters and digits, starting with a '
                         'lowercase letter (for example "myLevel")')
    project = project.resolve()
    if not project.is_dir():
        raise FileNotFoundError(f'Project folder not found: {project}')
    folder = scenes_folder(project, scenes)
    final = free_name(folder, name)
    return template.copy('scene', folder / final), final


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('project', type=Path, help='the game project (its conf.lua names the scenes)')
    parser.add_argument('--name', required=True, help='lower camel case, for example myLevel')
    parser.add_argument('--scenes', help='scene folder inside the project (default: from conf.lua)')
    args = parser.parse_args()
    path, final = create(args.project, args.name, args.scenes)
    if final != args.name:
        print(f'"{args.name}" already exists, created "{final}" instead')
    print(path)
    print(f'Run it: luajit tools/dev/katsa.lua {args.project} --scene {final}')


if __name__ == '__main__':
    main()
