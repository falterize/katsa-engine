# katsa.physics

*API module*

The global physics meter and the physics entry points.

<!-- generated:begin -->
Low-level API `katsa.physics`.

## `getDistance`

Source: source/katsa/physics/shape.lua:159

    function M.getDistance(a, b)

Returns the closest distance between the shapes of two fixtures, in world units, followed by the
positions of their bodies: distance, ax, ay, bx, by.

## `getMeter`

Source: source/katsa/physics/scale.lua:15

    function Scale.getMeter()

Returns how many world units make one metre of the Box2D simulation (30 by default).

## `newBody`

Source: source/katsa/physics/body.lua:23

    function M.newBody(world, x, y, kind)

Creates a body in a world at x, y (world units). kind is 'static' (default), 'dynamic' or
'kinematic'.

## `newChainShape`

Source: source/katsa/physics/shape.lua:71

    function M.newChainShape(loop, ...)

Creates a chain shape through at least two vertices x1, y1, x2, y2 ...; loop joins the last
vertex to the first.

## `newCircleShape`

Source: source/katsa/physics/shape.lua:35

    function M.newCircleShape(a, b, c)

Creates a circle shape: newCircleShape(radius) at the body origin or newCircleShape(x, y, radius)
offset from it.

## `newDistanceJoint`

Source: source/katsa/physics/joint.lua:103

    function M.newDistanceJoint(b1, b2, x1, y1, x2, y2, collide)

Creates a joint that keeps two anchor points at their starting distance, like a rod or a spring
when frequency is set. Anchors x1, y1 and x2, y2 are world points; collide lets the bodies still
collide.

## `newEdgeShape`

Source: source/katsa/physics/shape.lua:65

    function M.newEdgeShape(x1, y1, x2, y2)

Creates an edge shape: one line segment from x1, y1 to x2, y2.

## `newFixture`

Source: source/katsa/physics/fixture.lua:21

    function M.newFixture(body, shape, density)

Attaches a shape to a body and returns the fixture. density defaults to 1; it sets the body mass
when the body is dynamic.

## `newFrictionJoint`

Source: source/katsa/physics/joint.lua:120

    function M.newFrictionJoint(b1, b2, x1, y1, x2, y2, collide)

Creates a joint that slows the relative motion of two bodies at an anchor (top-down friction).
Anchors are world points; collide lets the bodies still collide.

## `newGearJoint`

Source: source/katsa/physics/joint.lua:156

    function M.newGearJoint(j1, j2, ratio, collide)

Creates a joint that couples two revolute or prismatic joints: when one turns, the other follows
by ratio (default 1).

## `newMotorJoint`

Source: source/katsa/physics/joint.lua:130

    function M.newMotorJoint(b1, b2, correction, collide)

Creates a joint that drives body 2 toward a position and angle relative to body 1; correction
(default 0.3) is how fast the offset closes.

## `newMouseJoint`

Source: source/katsa/physics/joint.lua:166

    function M.newMouseJoint(body, x, y)

Creates a joint that pulls a body toward the point x, y, for dragging with the mouse. The force
scales with the body mass.

## `newPolygonShape`

Source: source/katsa/physics/shape.lua:55

    function M.newPolygonShape(...)

Creates a convex polygon shape from 3 to 8 vertices x1, y1, x2, y2 ... An invalid hull is an
error.

## `newPrismaticJoint`

Source: source/katsa/physics/joint.lua:71

    function M.newPrismaticJoint(b1, b2, x1, y1, x2, y2, ax, ay, collide, reference)

Creates a joint that lets body 2 slide along an axis ax, ay relative to body 1 (a piston). Anchor
points are world points; reference locks the starting angle.

## `newPulleyJoint`

Source: source/katsa/physics/joint.lua:136

    function M.newPulleyJoint(b1, b2, gx1, gy1, gx2, gy2, x1, y1, x2, y2, ratio, collide)

Creates a pulley: two bodies hang from ground anchors g1 and g2 so that the lengths on both sides
add up to a constant, multiplied by ratio.

## `newRectangleShape`

Source: source/katsa/physics/shape.lua:45

    function M.newRectangleShape(a, b, c, d, e)

Creates a rectangle shape: newRectangleShape(width, height) centred on the body or
newRectangleShape(x, y, width, height, angle) offset and rotated.

## `newRevoluteJoint`

Source: source/katsa/physics/joint.lua:60

    function M.newRevoluteJoint(b1, b2, x1, y1, x2, y2, collide, reference)

Creates a joint that lets two bodies rotate around one anchor point (a hinge). Anchors are world
points; reference locks the starting angle.

## `newRopeJoint`

Source: source/katsa/physics/joint.lua:95

    function M.newRopeJoint(b1, b2, x1, y1, x2, y2, maxLength, collide)

Creates a joint that limits the distance of two anchors to maxLength, like a rope: slack below
it, rigid at it.

## `newWeldJoint`

Source: source/katsa/physics/joint.lua:84

    function M.newWeldJoint(b1, b2, x1, y1, x2, y2, collide, reference)

Creates a joint that glues two bodies together at an anchor, keeping their relative position and
angle.

## `newWheelJoint`

Source: source/katsa/physics/joint.lua:109

    function M.newWheelJoint(b1, b2, x1, y1, x2, y2, ax, ay, collide)

Creates a wheel joint: body 2 slides on an axis ax, ay with a spring and may rotate freely, for
vehicle suspensions.

## `newWorld`

Source: source/katsa/physics/world.lua:69

    function M.newWorld(gx, gy, sleep)

Creates a Box2D world with gravity gx, gy in world units per second squared and optionally
whether bodies may sleep (default true).

## `setMeter`

Source: source/katsa/physics/scale.lua:9

    function Scale.setMeter(value)

Sets how many world units make one metre of the simulation (1 to 1000). Set it before creating
any world.
<!-- generated:end -->
