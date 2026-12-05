-- Your game's settings (see docs/book/conf.md in the engine). Keep `identity` unchanged across
-- updates: it names the save folder.
return {
    title = 'My Game',
    identity = 'katsa-my-game',
    startScene = 'game/scenes/start',
    scenes = 'game/scenes',
    -- About the program: file properties of the .exe, the .app bundle, the Android label.
    -- Every field is optional; see "Application info" in docs/book/conf.md.
    app = {
        company = 'My Studio',
        description = 'My Game',
        version = '1.0.0',
        icon = 'assets/icon.png', -- replace with your own PNG (256 x 256 or larger)
    },
}
