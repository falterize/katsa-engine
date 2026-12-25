# Your own code

How to split a game into files, and how to share a class between them without writing `require` paths.

**You will learn**

- the module pattern the tutorials use,
- classes by `className`, available everywhere as globals,
- the globals the engine gives you.

## Modules

A file in `scripts/` returns a table. Another file loads it with `require('scene.…')`, where `scene.` stands for the scene's folder:

```lua
-- fragment
-- scripts/coins.lua
local Coins = {}
Coins.__index = Coins

function Coins.new(world, positions) ... end
function Coins:update(dt) ... end

return Coins
```

```lua
-- fragment
-- scripts/content.lua
local coins = require('scene.scripts.coins').new(world, POSITIONS)
```

Group scripts by responsibility (`builders`, `behaviors`, `ui`, `data`), one file for one idea. The scene's `main.lua` stays a list of three hooks.

## Classes by name

A class used by many files is annoying to `require` everywhere. Give it a `className`:

```lua
-- fragment
-- scripts/inventory.lua
local Inventory = { className = 'Inventory' }
Inventory.__index = Inventory

function Inventory.new() return setmetatable({ items = {} }, Inventory) end
function Inventory:add(name) self.items[#self.items + 1] = name end

return Inventory
```

Any script of the project or the scene can now write `Inventory.new()` with no `require`: the module is loaded the first time the name is used.

- A class of the **project** (in the project's `scripts/`) is a global everywhere. A class of a **scene** exists only inside that scene.
- A class name is PascalCase, unique, and never one of the engine's globals.
- `--smoke-test` loads every class once, so a class with an error fails at start.
- `python tools/project/writeLuarc.py` writes a `.luarc.json` so the Lua language server knows the names.

## Engine globals

These are available in every script of a project without `require`:

`CFrame`, `Color`, `UDim2`, `Vector2`, `Vector3`, `Signal`, `Cleanup`, `Geometry`.

For everything else a scene goes through its objects: `world:loadModel(path)`, `scene.resources`, `scene.input.map`, `scene.data`, and nodes created with `world:create`. A game file that needs `require('source.engine...')` is a sign that the engine lacks a public way; tell the maintainers.

**Next:** [Services](08-services.md).
