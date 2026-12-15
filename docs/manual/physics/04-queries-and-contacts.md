# Queries and contacts

Asking the physics world questions, and hearing what touched what.

**You will learn**

- ray casts,
- contact and trigger signals,
- finding the node from a hit.

## Ray cast

`world:raycast(from, to, filter, out)` returns the nearest hit or `nil`:

```lua
-- example
local floor = world:create('Body3D', { name = 'Floor', bodyType = 'Static', position = { 0, -0.5, 0 } })
world:create('Collider3D', { shape = 'Box', size = { 40, 1, 40 } }, floor)
local hit = world:raycast({ 0, 10, 0 }, { 0, -10, 0 })
if hit then
    print(hit.node.name, hit.position[2], hit.fraction)    -- Floor 0 0.5
end
```

| Field | Meaning |
| --- | --- |
| `hit.node` | the node that was hit |
| `hit.position`, `hit.normal` | the point and the surface direction in the world |
| `hit.fraction` | distance along the segment, 0 to 1 |

`filter(physics, collider)` receives the physics object (its `.node` is the node) and returns `false` to skip it: ignore the shooter's own body. Pass an `out` table to reuse it each frame. The same call exists on the space (`node.physics.space:raycast(...)`).

## Contacts

Bodies emit signals with the **other node**:

```lua
-- example
local ball = world:create('Body3D', { name = 'Ball', position = { 0, 5, 0 } })
world:create('Collider3D', { shape = 'Sphere', size = { 1, 1, 1 } }, ball)
ball.contactBegin:connect(function(other) print('hit', other.name) end)
ball.contactEnd:connect(function(other) print('left', other.name) end)
```

`contactBegin` and `contactEnd` report touching; `triggerEnter` and `triggerExit` report a trigger collider ([Bodies and colliders](01-bodies-and-colliders.md)). Callbacks run after the solver unlocks, so they may change bodies; adding and removing bodies is queued until the step ends. `node.physics:getContacts()` lists the current contacts of a body.

## Node and physics object

Queries and events give nodes. `node.physics` is the physics object; `node.physics.node` goes back to the node; `node.physics.space` is the physics world with the queries. There is no `node.body`. `node.physics.raw` is the library's native body: use it only when the engine API lacks something, and know it works with one backend only.

## Picking with the mouse

Turn a click into a ray with the camera and cast it:

```lua
-- fragment
local origin, direction = camera:screenRay(x, y)
local hit = world:raycast(origin, { origin[1] + direction[1] * 100, origin[2] + direction[2] * 100, origin[3] + direction[3] * 100 })
```

For clicks on objects you can also use `Button3D` ([Pointers and picking](../input/03-pointers-and-picking.md)), which does this for you.

**Next:** [Characters](05-characters.md).
