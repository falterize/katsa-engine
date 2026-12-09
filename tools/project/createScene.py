"""Add a scene made from the starter scene to an existing project; never overwrites a scene."""

from pathlib import Path
import argparse
import re

import sceneTemplate


def scenes_folder(project: Path, override: str | None) -> Path:
    """The project's scene folder: --scenes, else `scenes = '...'` of its conf.lua, else game/scenes."""
    if override:
        return project / override
    conf = project / 'conf.lua'
    if conf.is_file():
        found = re.search(r"\bscenes\s*=\s*'([^']+)'", conf.read_text(encoding='utf-8'))
        if found:
            return project / found.group(1)
    return project / 'game/scenes'


def create(source: Path, project: Path, name: str, examples: Path | None = None,
           scenes: str | None = None):
    """Returns (path, name): `name` can differ from the requested one when it was taken."""
    sceneTemplate.check_name(name)
    project = project.resolve()
    if not project.is_dir():
        raise FileNotFoundError(f'Project folder not found: {project}')
    examples = (examples or source.resolve().parent / 'katsa-engine-examples').resolve()
    starter = examples / 'game/scenes/starterGame'
    if not starter.is_dir():
        raise FileNotFoundError(f'Starter scene not found, pass --examples <folder>: {starter}')
    folder = scenes_folder(project, scenes)
    folder.mkdir(parents=True, exist_ok=True)
    final = sceneTemplate.free_name(folder, name)
    return sceneTemplate.install(starter, folder, final), final


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('project', type=Path, help='the game project (its conf.lua names the scenes)')
    parser.add_argument('--name', required=True, help='lower camel case, for example myLevel')
    parser.add_argument('--examples', type=Path, help='the katsa-engine-examples folder')
    parser.add_argument('--scenes', help='scene folder inside the project (default: from conf.lua)')
    args = parser.parse_args()
    path, final = create(Path(__file__).resolve().parents[2], args.project, args.name,
                         args.examples, args.scenes)
    if final != args.name:
        print(f'"{args.name}" already exists, created "{final}" instead')
    print(path)
    print(f'Run it: katsa {args.project} --scene {final}')


if __name__ == '__main__':
    main()
