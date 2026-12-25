"""Check createProject.py and createScene.py: what a new project holds, the filled placeholders,
the refused names and folders, the bundled engine, and scenes added without overwriting."""

from pathlib import Path
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'project'))
import createProject
import createScene

STARTER = (
    'conf.lua', 'README.md', '.gitignore', '.luarc.json', 'assets/icon.png',
    'scenes/start/conf.lua', 'scenes/start/main.lua', 'scenes/start/systems/simulation.lua',
    'scenes/start/scripts/content.lua', 'scenes/start/scripts/level.lua',
    'scenes/start/scripts/player/player.lua', 'scenes/start/scripts/player/playerCamera.lua',
    'scenes/start/scripts/player/playerControls.lua', 'scenes/start/scripts/ui/interface.lua',
    'scenes/start/scripts/ui/touchControls.lua',
)
failures = 0


def check(condition, message):
    global failures
    print(('ok   ' if condition else 'FAIL ') + message)
    failures += 0 if condition else 1


def refused(call, error):
    try:
        call()
    except error:
        return True
    return False


def main():
    with tempfile.TemporaryDirectory() as temporary:
        root = Path(temporary)
        game = createProject.create(root / 'my-game', 'my-game')
        check(all((game / name).is_file() for name in STARTER), 'The project holds the starter scene')
        texts = [p.read_text(encoding='utf-8') for p in game.rglob('*') if p.suffix in ('.lua', '.md')]
        check(not any('{{' in text for text in texts), 'Every placeholder is filled')
        conf = (game / 'conf.lua').read_text(encoding='utf-8')
        check("title = 'My Game'" in conf and "identity = 'katsa-my-game'" in conf,
              'conf.lua has the title and the save identity')
        check("startScene = 'scenes/start'" in conf, 'The project starts in its starter scene')
        check(not (game / 'source').exists() and not (game / 'main.lua').exists(),
              'Without --bundle-engine the engine is not copied')
        luarc = (game / '.luarc.json').read_text(encoding='utf-8')
        check('"Cleanup"' in luarc and '"Geometry"' in luarc, '.luarc.json lists every engine global')

        check(refused(lambda: createProject.create(game, 'my-game'), FileExistsError),
              'An existing folder is refused')
        check(refused(lambda: createProject.create(root / 'x', 'My Game'), ValueError),
              'An invalid name is refused')
        check(refused(lambda: createProject.create(createProject.ENGINE / 'tmpGame', 'tmp-game'),
                      ValueError), 'A folder inside the engine is refused')
        check(not (createProject.ENGINE / 'tmpGame').exists(), 'A refused project leaves nothing behind')

        bundled = createProject.create(root / 'bundled', 'bundled', bundle_engine=True)
        check((bundled / 'main.lua').is_file() and (bundled / 'source/engine').is_dir()
              and (bundled / 'source/plugins').is_dir() and (bundled / 'tools/build').is_dir(),
              '--bundle-engine copies the engine, its plugins and the build tools')

        first, name = createScene.create(game, 'myLevel')
        check(first == game / 'scenes/myLevel' and (first / 'scripts/player/player.lua').is_file(),
              'A new scene is the starter scene in scenes/')
        marker = first / 'scripts/level.lua'
        marker.write_text('-- edited\n')
        second, name2 = createScene.create(game, 'myLevel')
        check(name2 == 'myLevel2' and second.is_dir(), 'A taken name gets a numbered copy')
        check(marker.read_text() == '-- edited\n', 'The existing scene is left untouched')
        (game / 'conf.lua').write_text("return { scenes = 'levels' }\n")
        third, _ = createScene.create(game, 'cave')
        check(third == game / 'levels/cave', 'The scene goes to the folder conf.lua names')
        check(refused(lambda: createScene.create(game, 'My Level'), ValueError),
              'An invalid scene name is refused')
    sys.exit(1 if failures else 0)


if __name__ == '__main__':
    main()
