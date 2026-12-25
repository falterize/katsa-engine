-- The project's settings (docs/manual/core-concepts/10-conf-lua.md). Keep `identity` unchanged once
-- you share the game: it names the folder the saves are in.
return {
    title = '{{title}}',
    identity = '{{identity}}',
    startScene = 'scenes/start',
    -- About the program: file properties of the .exe, the .app bundle, the Android label. Every
    -- field is optional; see "Application info" in docs/manual/core-concepts/10-conf-lua.md.
    app = {
        company = 'My Studio',
        description = '{{title}}',
        version = '1.0.0',
        icon = 'assets/icon.png', -- replace with your own PNG (256 x 256 or larger)
    },
}
