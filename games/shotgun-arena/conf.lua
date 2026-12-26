-- The project's settings (docs/manual/core-concepts/10-conf-lua.md). Keep `identity` unchanged once
-- you share the game: it names the folder the saves are in.
return {
    title = 'Shotgun Arena',
    identity = 'katsa-shotgun-arena',
    startScene = 'scenes/arena',
    app = {
        company = 'Katsa',
        description = 'Fast-paced first-person shotgun prototype',
        version = '0.1.0',
        icon = 'assets/icon.png',
    },
}
