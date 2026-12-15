# Lights

The three kinds of light, how many are used at once, and what each costs.

**You will learn**

- directional, point and spot lights,
- the light budget,
- ambient light.

## Directional light

There is no built-in sun: a directional light is a node, and a scene may have several.

```lua
-- example
local key = world:create('DirectionalLight3D', {
    name = 'Sun',
    rotation = { 65, 45, 0 },
    color = { 255, 238, 210 },
    brightness = 1.2,
})
local fill = world:create('DirectionalLight3D', { name = 'Sky', rotation = { 50, -50, 0 }, color = { 150, 180, 255 }, brightness = 0.4, castShadow = false })
```

The rays go along the light's **local +Z axis**: `rotation = { 90, 0, 0 }` shines straight down. Position does not matter for a directional light, only rotation. Colours are 0 to 255. `priority` decides which directional lights are kept when there are more than the budget.

## Point and spot lights

```lua
-- example
local lamp = world:create('PointLight3D', {
    name = 'Lamp',
    position = { 0, 3, 0 },
    color = { 255, 200, 140 },
    brightness = 3,
    range = 25,        -- beyond this distance the light is zero
    radius = 5,        -- the soft part near the source
})
local torch = world:create('SpotLight3D', { name = 'Torch', position = { 0, 2, 0 }, rotation = { 20, 0, 0 }, range = 40, brightness = 4 })
```

A point light shines in every direction, a spot light in a cone along its +Z. `fogClearing` lets a light thin [volumetric fog](07-environment-and-sky.md). Lights follow their parents: put a `PointLight3D` under a lantern mesh and it travels with it.

## How many lights are used

The renderer lights each pixel with a limited number of lights: `world.environment.lightSettings.maxActiveLights` (12 by default, 32 at most). A directional light takes one place and the rest go to the nearest point and spot lights, with hysteresis so a light on the edge does not flicker. `selectionHz`, `selectionBias` and `nearDistance` tune it; `cullInvisible` drops lights nobody can see. Particles are lit by at most eight lights.

Two practical rules: a few well placed lights beat many weak ones, and a light that casts shadows costs several shadow passes ([Shadows](06-shadows.md)).

## Ambient

`world.environment.ambient = { 70, 78, 92 }` is the light every surface gets regardless of sources. It is the darkest a lit scene can be, so raise it for a bright game and lower it for horror. `lightInfluence = 0` on a mesh opts that mesh out of all of it.

**Next:** [Shadows](06-shadows.md).
