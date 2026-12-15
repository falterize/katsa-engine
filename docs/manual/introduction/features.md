# What Katsa can do

A short, honest list of what is in the engine and what is not.

**You will learn**

- the areas Katsa covers,
- what it deliberately does not do yet.

## Inside the engine

| Area | What you get |
| --- | --- |
| Scenes and nodes | One node tree for 3D and 2D, signals, prefabs, services, saving, localization |
| 3D rendering | Meshes, imported glTF models, materials, directional, point and spot lights, shadows, sky, fog, post-processing, shaders |
| 2D | A 2D world with its own camera, sprites, atlases, tile maps |
| Physics | Box2D for 2D, Jolt or Oimo for 3D, joints, triggers, characters, vehicles, ragdolls |
| Animation | Skeletal clips and blending, flipbook animation, tweens, inverse kinematics |
| User interface | Pixel and fraction layout, scrolling, text, images, styling, UI placed in the 3D world |
| Audio | Sounds, 3D sound, effects such as reverb and echo |
| Effects | 2D and 3D particles, trails and beams |
| Input | Named actions over keyboard, mouse, touch and gamepad |
| Networking | Server and client over a fixed step, replication, voice chat |
| Tools | A runtime inspector (F2), a console (F1), statistics (F3), a debug panel (F4), a packer |

Plugins add optional features (inverse kinematics, path finding, UI styling, ads) as nodes that appear in the inspector like any other.

## What it does not do

- **There is no scene editor window.** Scenes are written in Lua. The Workspace panel shows and edits the *running* tree, which is useful for trying values, but it does not save a scene for you.
- **Platforms differ in how well they are tested.** See [Platforms](platforms.md).
- **The API is young.** Names change between versions and old names are removed, not kept as aliases. The [changelog](../../changelog.md) lists every break.

**Next:** [Platforms](platforms.md).
