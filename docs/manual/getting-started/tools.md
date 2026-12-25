# The tools while you work

Keys and options that help you see what the game is doing.

**You will learn**

- the developer keys,
- the command-line options you will use.

## Keys

| Key | Opens |
| --- | --- |
| **F1** | The console: log output and commands |
| **F2** | The Workspace editor: the running node tree and the properties of the selected node |
| **F3** | The statistics panel: frame times and counts |
| **F4** | The debug panel: shadow view, normal view, physics debug and more |
| **F6** | Export |
| **F10** | The menu |

F1, F3 and F6 are part of the engine and work in every scene. F2 and F4 come with the `devTools` plugin and F10 with the `imgui` plugin (`plugins = { devTools = true }` in `conf.lua` brings both, as in the example project). They are input actions named `tool.<id>`, so a game can rebind them.

## Command-line options

```text
luajit tools/dev/katsa.lua <project or scene> [options]
```

| Option | Does |
| --- | --- |
| `--scene <id or path>` | Starts that scene of the project directly |
| `--shared <folder>` | Adds a `shared://` folder (repeatable) |
| `--physics-jolt`, `--physics-oimo` | Chooses the 3D physics backend |
| `--smoke-test` | Starts, runs ten frames and exits: handy to check that a project still loads. `KATSA_SMOKE_FRAMES=300` runs more frames, `KATSA_SMOKE_SHOT=shot.png` saves the last frame as an image in the save folder |

## When something goes wrong

A runtime error opens a red error screen with the message, the node and the stack, and saves it to `last-error.txt` in the save folder. Read the first lines: they name the file and line of your code.

**Next:** [Your first 3D game](../tutorials/first-3d-game/01-create-the-project.md).
