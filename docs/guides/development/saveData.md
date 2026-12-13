# Save data

The save folder is named after the project's **identity**: the `identity` string in its
`conf.lua`. On Windows it is `%APPDATA%/Katsa/<identity>`. Use `katsa.filesystem.getSaveDirectory()` for the
actual location on other platforms. Stats CSV files live in `stats-logs/`;
verified native libraries live in content-addressed `native-cache/` directories.
Project source, assets and vendor files stay inside the project or archive.

Keep the identity stable across updates; saves kept under another identity are not found, and two projects
with the same identity share one folder. A project made by `createProject.py` gets `katsa-<name>`.

## Example

```lua
print(katsa.filesystem.getSaveDirectory())          -- where the files live on this machine

local data = scene.data:scope('shooter')
data:write('best.txt', '120')                       -- saves/shooter/best.txt
print(data:read('best.txt'))                        -- '120', also in the next run
```
## Game progress and preferences

Use the [persistence API](persistence.md) for versioned progress slots and settings.
Identity migration and gameplay schema migration are separate operations.
A [generated game](newGame.md) receives its own identity and does not import
the example collection's saves automatically.

<!-- book:nav -->
---
**Katsa book** · chapter 2, Scenes and nodes · page 13 of 14

[← Scene data: folders and files](persistence.md) · [Contents](../../book/README.md) · [Localization →](localization.md)
<!-- /book:nav -->
