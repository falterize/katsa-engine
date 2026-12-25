# Vehicles

A car built from a body and four rays.

**You will learn**

- the raycast suspension idea,
- the forces that make a car drive,
- where to look for a complete one.

## The idea

A simple car is one `Body3D` with a box collider and a mesh. Each wheel is not a body but a **ray** cast down from its mount: the ray tells how compressed the spring is, and the forces are applied to the car body at the wheel.

```lua
-- fragment
local wheels = {
    { offset = { -0.9, 0, 1.4 } }, { offset = { 0.9, 0, 1.4 } },     -- front
    { offset = { -0.9, 0, -1.4 } }, { offset = { 0.9, 0, -1.4 } },   -- rear
}
local rest, stiffness, damper = 0.6, 90, 8

local function step(car, throttle, steer)
    local position = car.position
    for _, wheel in ipairs(wheels) do
        local from = car:localToWorld(wheel.offset)                 -- the mount in the world
        local to = { from[1], from[2] - rest - 0.4, from[3] }
        local hit = world.physics:raycast(from, to, function(physics) return physics.node ~= car end)
        if hit then
            local compression = rest - hit.fraction * (rest + 0.4)
            local up = compression * stiffness - car.velocity[2] * damper
            car.physics:applyForceAt({ 0, up, 0 }, hit.position)     -- the spring
            car.physics:applyForceAt({ forward[1] * throttle, 0, forward[3] * throttle }, hit.position)
        end
    end
end
```

This is a fragment, not a finished car: `localToWorld`, `forward` and the unit choice stand for your own helpers. The ingredients are always the same.

## Ingredients

| Part | How |
| --- | --- |
| spring and damper | the force from the ray's compression and the body's vertical velocity at the wheel |
| driving | a force along the car's forward axis at the wheel, only when the ray hits ground |
| steering | turn the front wheels' force direction by the steer angle |
| grip | cancel the sideways velocity at each wheel with a force opposite to it, limited by friction: a larger limit grips, a smaller one drifts |
| mass | the body `mass` and `linearDamping` set how heavy it feels; a low centre of mass stops rolling over (put the collider low) |
| handbrake and drift | lower the grip of the rear wheels |

Run the controller in the physics step (`scene.physics3D.beforeStep`) like a character, so it behaves the same at any frame rate. Move the wheel meshes toward the hit position for a visible suspension.

## A complete car

The `multiplayerCars` example scene of the examples project contains a full vehicle with suspension, deformation, seats for four, a nitro boost, bots that drive along a path, and the network replication that makes it work for several players (networking is described in a later section).

**Next:** [Audio: sounds](../audio/01-sounds.md).
