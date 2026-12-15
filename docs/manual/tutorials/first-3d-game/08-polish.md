# Your first 3D game: polish

The game is complete. This page adds atmosphere with two small changes, then lists things to try on your own.

**You will learn**

- how fog and a point light change the look,
- where to find the other settings of the environment.

## Fog and a light

Replace `level.lua` once more. The two additions are the fog lines and the `PointLight3D`, a warm light over the island with the last coin.

```lua title="game/scenes/start/scripts/level.lua"
-- The level: a sun, the sky and the platforms to walk on.
local Level = {}

-- Every platform is { name, position, size, color }. Add a line to add a platform.
local PLATFORMS = {
    { 'Ground', { 0, -1, 0 }, { 60, 2, 60 }, { 0.35, 0.6, 0.35 } },
    { 'StepOne', { 6, 1.5, 4 }, { 6, 1, 6 }, { 0.8, 0.55, 0.3 } },
    { 'StepTwo', { 13, 3.5, 4 }, { 5, 1, 5 }, { 0.5, 0.5, 0.85 } },
    { 'StepThree', { 19, 5.5, 9 }, { 4, 1, 4 }, { 0.85, 0.45, 0.55 } },
    { 'Island', { 12, 7, 18 }, { 6, 1, 6 }, { 0.9, 0.8, 0.4 } },
}

-- A box that does not move: a Body3D with a Collider3D (its shape) and a Mesh3D (what you see).
local function box(world, name, position, size, color)
    local body = world:create('Body3D', {
        name = name,
        bodyType = 'Static',
        position = position,
        size = size,
    })
    body:addCollider({ name = name .. 'Collider', shape = 'Box', size = size })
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
    world:create('DirectionalLight3D', {
        name = 'Sun',
        rotation = { 50, 35, 0 },
        brightness = 1.1,
    })
    local environment = world:find('Environment')
    environment.ambient = { 110, 120, 140 }
    environment.sky.enabled = true
    environment.shadows.enabled = true
    -- A little haze makes far platforms fade into the sky.
    environment.fog.enabled = true
    environment.fog.density = 0.006

    -- The editor view draws lights as yellow wireframes; the game does not need them.
    environment.debug.gizmos.enabled = false

    -- A warm light over the island with the last coin.
    world:create('PointLight3D', {
        name = 'IslandLight',
        position = { 12, 11, 18 },
        color = { 255, 205, 115 },
        brightness = 2,
        range = 16,
    })

    for _, platform in ipairs(PLATFORMS) do
        box(world, platform[1], platform[2], platform[3], platform[4])
    end
end

return Level
```

- `environment.fog.enabled` and `fog.density` add haze; a higher density hides the far platforms sooner.
- `environment.debug.gizmos.enabled = false` hides the yellow wireframe that is drawn for a light while you develop. It belongs to the debug settings, and the wireframe is only a helper; turn it back on to see where a light is and how far it reaches.
- `PointLight3D` lights its surroundings out to `range`. Its `color` is on a 0 to 255 scale (unlike the 0 to 1 of mesh colors); `brightness` is its strength.

Run the game and walk to the island.

![The finished game: the counter, platforms with coins, fog and the sky](../../../images/manual/first-3d-game/final.png)

!!! info "Real hardware"
    How the light and fog look depends on the screen and the quality profile. The tutorial was checked by starting the game with them; look at the result and adjust the numbers to taste. `Environment:applyQualityProfile` lowers the cost on a slow computer without removing effects.

## Things to try

Each is small and uses what you already know:

- Add more platforms to `PLATFORMS` and coins to `COINS`; the counter follows `#COINS` by itself.
- Make `jumpSpeed` 12 and build a tower.
- Give the coin a different `color` or make it bigger with `size`.
- Add a second action `sprint` to the scene `conf.lua` and raise the character's `speed` while it is held.
- Add a `SpotLight3D` above the start and compare it with the sun.

**Next:** [Share your game](09-share-your-game.md).
