# Share your game

Packing a 2D game is exactly the same as packing a 3D one, because both are a project.

1. Create a bundled project: `python tools/project/createProject.py ../star-hop-bundle --name star-hop --bundle-engine`.
2. Copy the folder `scenes/start` of `star-hop` over the same folder of the bundle.
3. Inside it: `python tools/build/packageProject.py --output dist`.
4. Run the result: `luajit tools/dev/katsa.lua dist/Katsa-<version>.katsa`.

The steps in full, with fusing a host program and the platform notes, are on [Share your game](../first-3d-game/09-share-your-game.md).

## Things to try

- Add platforms to `PLATFORMS` and stars to `POSITIONS` in `stars.lua`.
- Add a second jump: remember in the player whether the double jump was used and reset it when `onGround()` is true.
- Make the player a picture: an `ImageRect` with an `image` replaces the colored `Frame`.
- Add a moving platform: a `Body2D` with `bodyType = 'Kinematic'` whose velocity you set.
- Play on a phone: the touch controls of the 3D starter (`touchControls.lua`) press the same `moveLeft`, `moveRight` and `jump` actions; copy the stick and the button from it.

## Where to go next

- **Core concepts** continue the manual: [scenes](../../core-concepts/01-scenes.md), nodes, signals, services.
- The class reference has every 2D class: start with [Body2D](../../classes/nodes/Body2D.md), [Collider2D](../../classes/nodes/Collider2D.md) and [Camera2D](../../classes/nodes/Camera2D.md).

Congratulations: you made a second game.
