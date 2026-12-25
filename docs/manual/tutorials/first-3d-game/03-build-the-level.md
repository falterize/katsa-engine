# Build the level

The level is made of static boxes. You will learn what a physical object is made of and then describe the platforms as a table.

**You will learn**

- the three nodes of a solid object: `Body3D`, `Collider3D`, `Mesh3D`,
- how to add lights and switch on the sky and shadows,
- how to keep level data in a table.

## A solid box has three parts

| Node | Job |
| --- | --- |
| `Body3D` | the physical object: where it is, whether it moves (`bodyType`) |
| `Collider3D` | its shape for collisions; a child of the body |
| `Mesh3D` | what you see; a child of the body, so it follows it |

A mesh alone is only a picture: the player falls through it. A collider alone is solid but invisible. You keep the collider and the mesh the same size yourself, which is why the `box` function below builds all three. The third argument of `world:create` is the parent node.

`bodyType = 'Static'` means the body never moves, which is right for ground and platforms. [Body3D](../../classes/nodes/Body3D.md), [Collider3D](../../classes/nodes/Collider3D.md) and [Mesh3D](../../classes/nodes/Mesh3D.md) list every property.

## Replace level.lua

The platform list is a table of `{ name, position, size, color }`. Positions are in meters, Y is up; colors are red, green, blue from 0 to 1. The course climbs from the start to a golden island over a bridge.

```lua title="scenes/start/scripts/level.lua"
-- The level: a sun, the sky and a course of platforms that climbs to an island.
local Level = { className = 'Level' }

-- Every platform is { name, position, size, color }: meters, Y up, colors from 0 to 1. Add a line
-- to add a platform.
local PLATFORMS = {
    { 'Ground', { 0, -1, 0 }, { 60, 2, 60 }, { 0.35, 0.6, 0.35 } },
    { 'StepOne', { 6, 0.5, 6 }, { 5, 1, 5 }, { 0.8, 0.55, 0.3 } },
    { 'StepTwo', { 12, 1.5, 9 }, { 4, 1, 4 }, { 0.5, 0.5, 0.85 } },
    { 'StepThree', { 12, 2.5, 16 }, { 4, 1, 4 }, { 0.85, 0.45, 0.55 } },
    { 'Bridge', { 4, 3.5, 18 }, { 9, 1, 2 }, { 0.6, 0.6, 0.6 } },
    { 'Island', { -6, 4.5, 18 }, { 7, 1, 7 }, { 0.9, 0.8, 0.4 } },
}

-- A box that does not move: a Body3D (the physical object) with a Collider3D (its shape) and a
-- Mesh3D (what you see). The collider and the mesh are children of the body, so they follow it.
local function box(world, name, position, size, color)
    local body = world:create('Body3D', { name = name, bodyType = 'Static', position = position })
    world:create('Collider3D', { name = name .. 'Collider', shape = 'Box', size = size }, body)
    world:create('Mesh3D', {
        name = name .. 'Mesh',
        shape = 'Box',
        size = size,
        color = color,
        castShadow = true,
        receiveShadow = true,
    }, body)
    return body
end

function Level.build(world)
    world:create('DirectionalLight3D', { name = 'Sun', rotation = { 50, 35, 0 }, brightness = 1.1 })
    local environment = world:find('Environment')
    environment.ambient = { 110, 120, 140 }
    environment.sky.enabled = true
    environment.shadows.enabled = true
    for _, platform in ipairs(PLATFORMS) do
        box(world, platform[1], platform[2], platform[3], platform[4])
    end
end

return Level
```

Run the game. The platforms climb away from the start like stairs, turn left over the grey bridge and end on the island. The player jumps about 3 meters up, so every step is an easy jump; run (Shift) to cross wider gaps.

![The start of Coin Run: the capsule on the ground, platforms ahead](../../../images/manual/first-3d-game/level.png)

## What the rest of the file does

- `DirectionalLight3D` is the sun. `rotation = { 50, 35, 0 }` tilts it down and turns it; `brightness` is its strength.
- `world:find('Environment')` returns the `Environment` node every world owns. `ambient` is the light that reaches the shadows, `sky.enabled` draws the sky and `shadows.enabled` turns shadows on. The meshes opt in: `castShadow` and `receiveShadow`.

!!! tip
    To change the level, edit only `PLATFORMS`. Move a platform, make it bigger, add a line. Keep every jump lower than about 3 meters and shorter than about 6 meters across until you have tried it.

**Next:** [The player and the camera](04-the-player.md).
