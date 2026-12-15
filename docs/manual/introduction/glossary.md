# Words used in this manual

The terms you meet on every page, in the order you meet them.

| Word | Meaning |
| --- | --- |
| **Project** | A folder with a `conf.lua` and scenes. It is what you ship. |
| **Scene** | A folder with a `main.lua` (and scripts, assets). It builds nodes and updates them each frame. |
| **Node** | One object in the tree: a mesh, a light, a body, a label. Created with `world:create(className, properties, parent)`. |
| **Class** | The kind of a node (`Mesh3D`, `Body3D`, `Label`). Every class has a page in the class reference. |
| **Property** | A named setting of a node (`position`, `color`). Properties are camelCase; option values are PascalCase strings (`'Static'`). |
| **Signal** | A field of a node holding callbacks: `body.triggerEnter:connect(fn)`. |
| **World** | A node that owns a space: `World3D` for 3D, `World2D` for the screen inside it. |
| **Environment** | The node every world owns: ambient light, sky, fog, shadows, debug settings. |
| **Body, collider** | `Body3D` is a physical object; `Collider3D` gives it a shape. A *trigger* collider reports overlaps but never blocks. |
| **Mesh** | `Mesh3D`: what you see of a 3D object. |
| **Camera** | `Camera3D` or `Camera2D`: the eye of a world, chosen with `currentCamera`. |
| **Action** | A named input such as `jump`, bound to keys, buttons or sticks in the scene `conf.lua`. |
| **Fixed step** | The constant time slice of the physics. Physics runs in whole steps; drawing runs once per frame. |
| **Scope** | A named folder in the save directory: `scene.data:scope('coinrun')`. |
| **Identity** | The `identity` string of the project; names the save folder. Keep it unchanged. |
| **Host** | The small program (`katsa`, `katsa.exe`) that starts LuaJIT and your archive. |
| **`.katsa`** | A packed project: a ZIP archive. |
| **`shared://`, `scene://`** | Asset paths: the shared `assets` folder, and the assets of the current scene. |

**Next:** [Install and run](../getting-started/install.md).
