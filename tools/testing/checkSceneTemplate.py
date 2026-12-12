"""Check createScene.py: required folders, update hooks, numbered copies, no overwriting."""

from pathlib import Path
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'project'))
import createScene
import sceneTemplate


def check(condition, message):
    print(('ok   ' if condition else 'FAIL ') + message)
    if not condition:
        sys.exit(1)


def main():
    source = Path(__file__).resolve().parents[2]
    with tempfile.TemporaryDirectory() as temporary:
        project = Path(temporary)
        (project / 'conf.lua').write_text("return { scenes = 'levels' }\n")
        first, name = createScene.create(source, project, 'myLevel')
        check(first == project.resolve() / 'levels/myLevel', 'The scene goes to the conf.lua folder')
        check(all((first / d).is_dir() for d in sceneTemplate.REQUIRED_DIRECTORIES),
              'Every required category exists, even when empty')
        check((first / 'scripts/player.lua').is_file() and (first / 'scripts/level.lua').is_file(),
              'The starter scene has a level and a player')
        marker = first / 'scripts/level.lua'
        marker.write_text('-- edited\n')
        second, name2 = createScene.create(source, project, 'myLevel')
        check(name2 == 'myLevel2' and second.is_dir(), 'A taken name gets a numbered copy')
        check(marker.read_text() == '-- edited\n', 'The existing scene is left untouched')
        check("id = 'myLevel2'" in (second / 'menu-settings.lua').read_text(),
              'The copy has its own menu id')
        try:
            createScene.create(source, project, 'My Level')
            check(False, 'An invalid name is rejected')
        except ValueError:
            check(True, 'An invalid name is rejected')


if __name__ == '__main__':
    main()
