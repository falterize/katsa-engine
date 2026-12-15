# Hot reload

Edit a file, save, and the running game picks it up.

**You will learn**

- how to turn it on,
- what each kind of file does,
- the limits.

## Turn it on

Start the development host with the flag, or set `KATSA_HOTRELOAD=1`:

```text
luajit tools/dev/katsa.lua . --hot-reload
```

| Changed file | What happens |
| --- | --- |
| `<scene>/assets/locales/*.lua` | the language is read again, labels update in place |
| `assets/tilesets/*.lua` | every `TileMap` reloads its tileset, cells stay |
| textures `.png`, `.jpg` | the pixels are replaced in the loaded textures (same size); another size re-creates the scene |
| scene scripts, XML animations, `.glsl` shaders, other scene assets | the scene is created again from disk: new code and data, the window stays open |
| `source/engine`, `source/katsa`, `source/plugins` | only logged: engine classes cannot be swapped under live objects, restart the program |

The watcher polls modification times and sizes (a few hundred files every half second), waits 0.3 s after the last change so editors can finish writing and applies a burst of edits together. Messages go to the log with the prefix `[hot reload]`; a failing restart is recorded in the log and the crash screen shows it. A packaged game does nothing, because archives never change.

## Try it

Open `assets/locales/en.lua` of the `localizationLab` scene, change a string and save: the open scene shows the new text a moment later. Change a scene script and the scene is created again.

## Limits

Game state is not kept across a scene restart (position, score), and a changed shader restarts the scene rather than rebuilding in place. Save what you need in `katsa.filesystem` data or restart from a known state.

**Next:** [Level editor](07-level-editor.md).
