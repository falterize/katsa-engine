# Polish

The game is complete. This page adds atmosphere with two small changes, then lists things to try on your own.

**You will learn**

- how fog and a point light change the look,
- where to find the other settings of the environment.

## Fog and a light

Replace `level.lua` once more. The additions are the fog lines and the `PointLight3D`, a warm light over the island.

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
    -- Haze from 10 meters on makes the far platforms fade into the sky.
    environment.fog.offset = 10
    environment.fog.density = 0.03
    -- The editor view draws lights as yellow wireframes; the game does not need them.
    environment.debug.gizmos.enabled = false
    -- A warm light over the island with the last coin.
    world:create('PointLight3D', {
        name = 'IslandLight',
        position = { -6, 8, 18 },
        color = { 255, 205, 115 },
        brightness = 2,
        range = 14,
    })
    for _, platform in ipairs(PLATFORMS) do
        box(world, platform[1], platform[2], platform[3], platform[4])
    end
end

return Level
```

- The fog is on by default and very thin. `fog.offset` is where it starts, in meters from the camera, and `fog.density` how fast it thickens: the far platforms now fade into the sky.
- `environment.debug.gizmos.enabled = false` hides the yellow wireframe that is drawn for a light while you develop. Turn it back on to see where a light is and how far it reaches.
- `PointLight3D` lights its surroundings out to `range`. Its `color` is on a 0 to 255 scale (unlike the 0 to 1 of mesh colors); `brightness` is its strength.

Run the game and walk to the island.

![The finished game: the counter and the time, platforms with coins, haze and the sky](../../../images/manual/first-3d-game/final.png)

!!! info "Real hardware"
    How the light and fog look depends on the screen and the quality profile. The tutorial was checked by starting the game with them; look at the result and adjust the numbers to taste. `Environment:applyQualityProfile` lowers the cost on a slow computer without removing effects.

## Things to try

Each is small and uses what you already know:

- Add platforms to `PLATFORMS` and coins to `POSITIONS` in `coins.lua`; the counter follows the number of coins by itself.
- Put a coin high up and raise `JUMP_SPEED` in `player.lua` to reach it.
- Give the coins another `color`, or make them bigger with `size` (keep the trigger larger than the disc).
- Make a platform move: give it `bodyType = 'Kinematic'` and set its velocity every frame in a new system.
- Add a `SpotLight3D` above the start and compare it with the sun.

**Next:** [Share your game](09-share-your-game.md).
