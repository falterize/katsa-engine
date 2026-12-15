"""Copy the canonical starter scene into a project; shared by createProject.py and createScene.py."""

from pathlib import Path
import re
import shutil

# The categories every scene has, even when empty (see docs/manual/core-concepts/01-scenes.md).
REQUIRED_DIRECTORIES = (
    'assets/models', 'assets/textures', 'assets/audio', 'assets/shaders', 'assets/fonts',
    'nodes', 'systems', 'scripts', 'scripts/ui',
)
SCENE_NAME = re.compile(r'[a-z][A-Za-z0-9]{0,59}')


def check_name(name: str):
    if not SCENE_NAME.fullmatch(name):
        raise ValueError('Use a lower camel case scene name: letters and digits, starting with a '
                         'lowercase letter (for example "myLevel")')


def title_of(name: str) -> str:
    """'myLevel2' -> 'My Level2': the menu title that goes with a scene folder name."""
    return re.sub(r'(?<=[a-z0-9])(?=[A-Z])', ' ', name).title()


def free_name(scenes: Path, name: str) -> str:
    """`name`, or `name2`, `name3` ... when that folder already exists: nothing is overwritten."""
    candidate, number = name, 2
    while (scenes / candidate).exists():
        candidate = f'{name}{number}'
        number += 1
    return candidate


def install(starter: Path, scenes: Path, name: str) -> Path:
    """Copy `starter` to `scenes/name`, give it its own menu id and title, create every category."""
    check_name(name)
    target = scenes / name
    if target.exists():
        raise FileExistsError(f'Scene already exists: {target}')
    shutil.copytree(starter, target)
    settings = target / 'menu-settings.lua'
    text = settings.read_text(encoding='utf-8')
    text = re.sub(r"id = '[^']*'", f"id = '{name}'", text, count=1)
    text = re.sub(r"title = '[^']*'", f"title = '{title_of(name)}'", text, count=1)
    settings.write_text(text, encoding='utf-8', newline='\n')
    for directory in REQUIRED_DIRECTORIES:
        (target / directory).mkdir(parents=True, exist_ok=True)
    return target
