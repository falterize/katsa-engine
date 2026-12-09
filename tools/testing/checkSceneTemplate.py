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


def main(examples: Path):
    source = Path(__file__).resolve().parents[2]
    with tempfile.TemporaryDirectory() as temporary:
        project = Path(temporary)
        (project / 'conf.lua').write_text("return { scenes = 'levels' }\n")
        first, name = createScene.create(source, project, 'myLevel', examples)
        check(first == project.resolve() / 'levels/myLevel', 'The scene goes to the conf.lua folder')
        check(all((first / d).is_dir() for d in sceneTemplate.REQUIRED_DIRECTORIES),
              'Every required category exists, even when empty')
        simulation = (first / 'systems/simulation.lua').read_text()
        check('update3D' in simulation and 'update2D' in simulation,
              'simulation.lua has update3D and update2D')
        marker = first / 'scripts/content.lua'
        marker.write_text('-- edited\n')
        second, name2 = createScene.create(source, project, 'myLevel', examples)
        check(name2 == 'myLevel2' and second.is_dir(), 'A taken name gets a numbered copy')
        check(marker.read_text() == '-- edited\n', 'The existing scene is left untouched')
        check("id = 'myLevel2'" in (second / 'menu-settings.lua').read_text(),
              'The copy has its own menu id')
        try:
            createScene.create(source, project, 'My Level', examples)
            check(False, 'An invalid name is rejected')
        except ValueError:
            check(True, 'An invalid name is rejected')


if __name__ == '__main__':
    main(Path(sys.argv[1]) if len(sys.argv) > 1
         else Path(__file__).resolve().parents[3] / 'katsa-engine-examples')
