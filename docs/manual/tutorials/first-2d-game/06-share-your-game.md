# Your first 2D game: share your game

Packing a 2D game is exactly the same as packing a 3D one, because both are a project.

1. Create a bundled project: `python tools/project/createProject.py ../star-hop-bundle --name star-hop --bundle-engine`.
2. Copy your files (`conf.lua` and `scripts/` of `game/scenes/start`) into it.
3. Inside it: `python tools/build/packageProject.py --output dist`.
4. Run the result: `luajit tools/dev/katsa.lua dist/Katsa-<version>.katsa`.

The steps in full, with fusing a host program and the platform notes, are on [Share your game](../first-3d-game/09-share-your-game.md).

## Things to try

- Add platforms to `PLATFORMS` and stars to `STARS`.
- Add a second jump: remember in the player whether the double jump was used and reset it when `onGround()` is true.
- Make the player a picture: an `ImageRect` with an `image` replaces the colored `Frame`.
- Add a moving platform: a `Body2D` with `bodyType = 'Kinematic'` whose velocity you set.

## Where to go next

- **Core concepts** continue the manual: scenes, nodes, signals, services.
- The class reference has every 2D class: start with [Body2D](../../classes/nodes/Body2D.md), [Collider2D](../../classes/nodes/Collider2D.md) and [Camera2D](../../classes/nodes/Camera2D.md).

Congratulations: you made a second game.
