# Saving data

How to keep a table or a file between runs.

**You will learn**

- where saves live,
- how to read and write a table,
- how to handle a save that does not exist yet.

## Where

The save folder is named after the project's `identity` (on Windows `%APPDATA%/Katsa/<identity>`; `katsa.filesystem.getSaveDirectory()` tells the real path). It is outside the game folder, so replacing the game does not delete the saves.

!!! warning
    Keep `identity` unchanged between releases. A save under another identity is not found, and two projects with the same identity share one folder.

## Scopes

`scene.data:scope('name')` is a named folder inside the save directory. Put one game system in one scope.

```lua
-- fragment
local save = scene.data:scope('progress')

-- A table is stored as JSON. The second value of `read` is the metadata (or an error).
local progress, meta = save:read('progress.json', { defaults = { level = 1, coins = 0 } })
progress.coins = progress.coins + 1
assert(save:write('progress.json', progress, { defaults = { level = 1, coins = 0 } }))

-- A text file.
save:write('best.txt', '12.5')
local text = save:read('best.txt')       -- '12.5', or nothing when it does not exist
```

- `read` returns **two** values, the value and its metadata; if you pass it straight to `tonumber`, take the first one: `local text = save:read(...)`.
- A missing JSON file returns the `defaults` with `meta.status == 'new'`. A missing text or binary file returns nothing and an error.
- Tables must hold only JSON values: numbers, strings, booleans and tables. Not functions, nodes or cycles.
- Writing keeps a verified backup of the previous version. Do not write every frame: save at checkpoints.

## Versions

When the shape of your save changes, give it a `version` and `migrations`: `migrations[1]` turns version 1 into 2, and so on. A newer save cannot be read by an older game. The details are in the [save data guide](../../guides/development/saveData.md) and the [persistence guide](../../guides/development/persistence.md).

**Next:** [Localization](12-localization.md).
