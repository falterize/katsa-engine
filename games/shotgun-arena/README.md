# Starter

A game made with Katsa. Open it with the engine checkout:

```text
luajit tools/dev/katsa.lua ../starter
```

You walk a capsule over a few platforms with the keyboard and mouse, a gamepad or a touch screen.
Press F3 for the statistics, F2 for the editor.

| Path | What it is |
| --- | --- |
| `conf.lua` | Title, save `identity`, the first scene, program info |
| `assets/` | Files every scene shares, reached as `shared://...` |
| `scenes/start/conf.lua` | The input actions of the scene |
| `scenes/start/main.lua` | The lifecycle: build the scene, run its systems |
| `scenes/start/scripts/content.lua` | What the scene is made of |
| `scenes/start/scripts/level.lua` | The platforms, the sun and the sky |
| `scenes/start/scripts/player/` | The player, its camera and its controls |
| `scenes/start/scripts/ui/` | The screen and the touch controls |
| `scenes/start/systems/simulation.lua` | What runs every frame, in order |

The manual starts from this project: see "Your first 3D game" in the engine's `docs/manual`.
