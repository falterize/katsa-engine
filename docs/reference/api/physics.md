# katsa.physics

2D physics over Box2D 2.3.1. Lengths are given in pixels and divided by the meter scale.

2D physics over Box2D 2.3.1 (katsa_box2d). Lengths are given in pixels and divided by the meter scale; forces scale with the meter, torques and inertia with its square.

```lua
local world = katsa.physics.newWorld(0, 9.81 * 64, true)
local body = katsa.physics.newBody(world, 100, 50, 'dynamic')
katsa.physics.newFixture(body, katsa.physics.newCircleShape(16), 1)
world:update(1 / 60)
```

## Functions

| Function | Description |
| --- | --- |
| `katsa.physics.getDistance(a, b)` | Returns the closest distance between the shapes of two fixtures, in world units, followed by the positions of their bodies: distance, ax, ay, bx, by. |
| `katsa.physics.getMeter()` | Returns how many world units make one metre of the Box2D simulation (30 by default). |
| `katsa.physics.newBody(world, x, y, kind)` | Creates a body in a world at x, y (world units). kind is 'static' (default), 'dynamic' or 'kinematic'. |
| `katsa.physics.newChainShape(loop, ...)` | Creates a chain shape through at least two vertices x1, y1, x2, y2 ...; loop joins the last vertex to the first. |
| `katsa.physics.newCircleShape(a, b, c)` | Creates a circle shape: newCircleShape(radius) at the body origin or newCircleShape(x, y, radius) offset from it. |
| `katsa.physics.newDistanceJoint(b1, b2, x1, y1, x2, y2, collide)` | Creates a joint that keeps two anchor points at their starting distance, like a rod or a spring when frequency is set. Anchors x1, y1 and x2, y2 are world points; collide lets the bodies still collide. |
| `katsa.physics.newEdgeShape(x1, y1, x2, y2)` | Creates an edge shape: one line segment from x1, y1 to x2, y2. |
| `katsa.physics.newFixture(body, shape, density)` | Attaches a shape to a body and returns the fixture. density defaults to 1; it sets the body mass when the body is dynamic. |
| `katsa.physics.newFrictionJoint(b1, b2, x1, y1, x2, y2, collide)` | Creates a joint that slows the relative motion of two bodies at an anchor (top-down friction). Anchors are world points; collide lets the bodies still collide. |
| `katsa.physics.newGearJoint(j1, j2, ratio, collide)` | Creates a joint that couples two revolute or prismatic joints: when one turns, the other follows by ratio (default 1). |
| `katsa.physics.newMotorJoint(b1, b2, correction, collide)` | Creates a joint that drives body 2 toward a position and angle relative to body 1; correction (default 0.3) is how fast the offset closes. |
| `katsa.physics.newMouseJoint(body, x, y)` | Creates a joint that pulls a body toward the point x, y, for dragging with the mouse. The force scales with the body mass. |
| `katsa.physics.newPolygonShape(...)` | Creates a convex polygon shape from 3 to 8 vertices x1, y1, x2, y2 ... An invalid hull is an error. |
| `katsa.physics.newPrismaticJoint(b1, b2, x1, y1, x2, y2, ax, ay, collide, reference)` | Creates a joint that lets body 2 slide along an axis ax, ay relative to body 1 (a piston). Anchor points are world points; reference locks the starting angle. |
| `katsa.physics.newPulleyJoint(b1, b2, gx1, gy1, gx2, gy2, x1, y1, x2, y2, ratio, collide)` | Creates a pulley: two bodies hang from ground anchors g1 and g2 so that the lengths on both sides add up to a constant, multiplied by ratio. |
| `katsa.physics.newRectangleShape(a, b, c, d, e)` | Creates a rectangle shape: newRectangleShape(width, height) centred on the body or newRectangleShape(x, y, width, height, angle) offset and rotated. |
| `katsa.physics.newRevoluteJoint(b1, b2, x1, y1, x2, y2, collide, reference)` | Creates a joint that lets two bodies rotate around one anchor point (a hinge). Anchors are world points; reference locks the starting angle. |
| `katsa.physics.newRopeJoint(b1, b2, x1, y1, x2, y2, maxLength, collide)` | Creates a joint that limits the distance of two anchors to maxLength, like a rope: slack below it, rigid at it. |
| `katsa.physics.newWeldJoint(b1, b2, x1, y1, x2, y2, collide, reference)` | Creates a joint that glues two bodies together at an anchor, keeping their relative position and angle. |
| `katsa.physics.newWheelJoint(b1, b2, x1, y1, x2, y2, ax, ay, collide)` | Creates a wheel joint: body 2 slides on an axis ax, ay with a spring and may rotate freely, for vehicle suspensions. |
| `katsa.physics.newWorld(gx, gy, sleep)` | Creates a Box2D world with gravity gx, gy in world units per second squared and optionally whether bodies may sleep (default true). |
| `katsa.physics.setMeter(value)` | Sets how many world units make one metre of the simulation (1 to 1000). Set it before creating any world. |

## Body

| Function | Description |
| --- | --- |
| `body:applyAngularImpulse(i)` | Applies an instant angular impulse to the body. |
| `body:applyForce(fx, fy, px, py)` | Applies a force to the body, at its centre or at a given point. |
| `body:applyLinearImpulse(ix, iy, px, py)` | Applies an instant linear impulse to the body. |
| `body:applyTorque(t)` | Applies a torque to the body. |
| `body:destroy()` | Destroys it and releases its resources. |
| `body:getAngle()` | Returns the angle. |
| `body:getAngularDamping()` | Returns the angular damping. |
| `body:getAngularVelocity()` | Returns the angular velocity. |
| `body:getContacts()` | Returns the contacts. |
| `body:getFixtureCount()` | Returns the fixture count. |
| `body:getFixtures()` | Returns the fixtures. |
| `body:getGravityScale()` | Returns the gravity scale. |
| `body:getInertia()` | Returns the inertia. |
| `body:getJoints()` | Returns the joints. |
| `body:getLinearDamping()` | Returns the linear damping. |
| `body:getLinearVelocity()` | Returns the linear velocity. |
| `body:getLinearVelocityFromLocalPoint(x, y)` | Returns the linear velocity from local point. |
| `body:getLinearVelocityFromWorldPoint(x, y)` | Returns the linear velocity from world point. |
| `body:getLocalCenter()` | Returns the local center. |
| `body:getLocalPoint(x, y)` | Returns the local point. |
| `body:getLocalPoints(...)` | Returns the local points. |
| `body:getLocalVector(x, y)` | Returns the local vector. |
| `body:getMass()` | Returns the mass. |
| `body:getMassData()` | Returns the mass data. |
| `body:getPosition()` | Returns the position. |
| `body:getTransform()` | Returns the transform. |
| `body:getType()` | Returns the type. |
| `body:getUserData()` | Returns the user data. |
| `body:getWorld()` | Returns the world. |
| `body:getWorldCenter()` | Returns the world center. |
| `body:getWorldPoint(x, y)` | Returns the world point. |
| `body:getWorldPoints(...)` | Returns the world points. |
| `body:getWorldVector(x, y)` | Returns the world vector. |
| `body:getX()` | Returns the x. |
| `body:getY()` | Returns the y. |
| `body:isActive()` | Returns a boolean: active. |
| `body:isAwake()` | Returns a boolean: awake. |
| `body:isBullet()` | Returns a boolean: bullet. |
| `body:isDestroyed()` | Returns a boolean: destroyed. |
| `body:isFixedRotation()` | Returns a boolean: fixed rotation. |
| `body:isSleepingAllowed()` | Returns a boolean: sleeping allowed. |
| `body:isTouching(other)` | Returns a boolean: touching. |
| `body:resetMassData()` | Recomputes the mass of the body from its fixtures. |
| `body:setActive(v)` | Sets the active. |
| `body:setAngle(a)` | Sets the angle. |
| `body:setAngularDamping(v)` | Sets the angular damping. |
| `body:setAngularVelocity(v)` | Sets the angular velocity. |
| `body:setAwake(v)` | Sets the awake. |
| `body:setBullet(v)` | Sets the bullet. |
| `body:setFixedRotation(v)` | Sets the fixed rotation. |
| `body:setGravityScale(v)` | Sets the gravity scale. |
| `body:setInertia(inertia)` | Sets the inertia. |
| `body:setLinearDamping(v)` | Sets the linear damping. |
| `body:setLinearVelocity(x, y)` | Sets the linear velocity. |
| `body:setMass(mass)` | Sets the mass. |
| `body:setMassData(x, y, mass, inertia)` | Sets the mass data. |
| `body:setPosition(x, y)` | Sets the position. |
| `body:setSleepingAllowed(v)` | Sets the sleeping allowed. |
| `body:setTransform(x, y, a)` | Sets the transform. |
| `body:setType(kind)` | Sets the type. |
| `body:setUserData(data)` | Sets the user data. |
| `body:setX(x)` | Sets the x. |
| `body:setY(y)` | Sets the y. |

## Contact

| Function | Description |
| --- | --- |
| `contact:getChildren()` | Returns the children. |
| `contact:getFixtures()` | Returns the fixtures. |
| `contact:getFriction()` | Returns the friction. |
| `contact:getNormal()` | Returns the normal. |
| `contact:getPositions()` | Returns the positions. |
| `contact:getRestitution()` | Returns the restitution. |
| `contact:getTangentSpeed()` | Returns the tangent speed. |
| `contact:isDestroyed()` | Returns a boolean: destroyed. |
| `contact:isEnabled()` | Returns a boolean: enabled. |
| `contact:isTouching()` | Returns a boolean: touching. |
| `contact:resetFriction()` | Resets the friction to the mix of the two fixtures. |
| `contact:resetRestitution()` | Resets the restitution to the mix of the two fixtures. |
| `contact:setEnabled(v)` | Sets the enabled. |
| `contact:setFriction(v)` | Sets the friction. |
| `contact:setRestitution(v)` | Sets the restitution. |
| `contact:setTangentSpeed(v)` | Sets the tangent speed. |

## Fixture

| Function | Description |
| --- | --- |
| `fixture:destroy()` | Destroys it and releases its resources. |
| `fixture:getBody()` | Returns the body. |
| `fixture:getBoundingBox(child)` | Returns the bounding box. |
| `fixture:getCategory()` | Returns the category. |
| `fixture:getDensity()` | Returns the density. |
| `fixture:getFilterData()` | Returns the filter data. |
| `fixture:getFriction()` | Returns the friction. |
| `fixture:getGroupIndex()` | Returns the group index. |
| `fixture:getMassData()` | Returns the mass data. |
| `fixture:getRestitution()` | Returns the restitution. |
| `fixture:getShape()` | Returns the shape. |
| `fixture:getType()` | Returns the type. |
| `fixture:getUserData()` | Returns the user data. |
| `fixture:isDestroyed()` | Returns a boolean: destroyed. |
| `fixture:isSensor()` | Returns a boolean: sensor. |
| `fixture:rayCast(x1, y1, x2, y2, maxFraction, child)` | Casts a ray and reports the fixtures it hits through a callback. |
| `fixture:setDensity(v)` | Sets the density. |
| `fixture:setFilterData(category, mask, group)` | Sets the filter data. |
| `fixture:setFriction(v)` | Sets the friction. |
| `fixture:setGroupIndex(g)` | Sets the group index. |
| `fixture:setRestitution(v)` | Sets the restitution. |
| `fixture:setSensor(v)` | Sets the sensor. |
| `fixture:setUserData(data)` | Sets the user data. |
| `fixture:testPoint(x, y)` | Returns `true` when the point lies inside the shape or fixture. |

## Joint

| Function | Description |
| --- | --- |
| `joint:destroy()` | Destroys it and releases its resources. |
| `joint:getAnchors()` | Returns the anchors. |
| `joint:getBodies()` | Returns the bodies. |
| `joint:getCollideConnected()` | Returns the collide connected. |
| `joint:getJoints()` | Returns the joints. |
| `joint:getReactionForce(dt)` | Returns the reaction force. |
| `joint:getReactionTorque(dt)` | Returns the reaction torque. |
| `joint:getType()` | Returns the type. |
| `joint:getUserData()` | Returns the user data. |
| `joint:isDestroyed()` | Returns a boolean: destroyed. |
| `joint:setUserData(data)` | Sets the user data. |

## Shape

| Function | Description |
| --- | --- |
| `shape:computeAABB(x, y, angle, child)` | Returns the bounding box of the shape for the given position and angle. |
| `shape:computeMass(density)` | Returns the mass, centre and inertia of the shape for a density. |
| `shape:getChildCount()` | Returns the child count. |
| `shape:getPoint()` | Returns the point. |
| `shape:getPoints()` | Returns the points. |
| `shape:getPoints2()` | Returns the points2. |
| `shape:getRadius()` | Returns the radius. |
| `shape:getType()` | Returns the type. |
| `shape:getVertexCount()` | Returns the vertex count. |
| `shape:rayCast(x1, y1, x2, y2, maxFraction, tx, ty, angle, child)` | Casts a ray and reports the fixtures it hits through a callback. |
| `shape:setRadius(r)` | Sets the radius. |
| `shape:testPoint(x, y, angle, px, py)` | Returns `true` when the point lies inside the shape or fixture. |
| `shape:validate()` | Polygons are validated when created, so an existing shape is always valid. |

## World

| Function | Description |
| --- | --- |
| `world:destroy()` | Destroys it and releases its resources. |
| `world:getBodies()` | Returns the bodies. |
| `world:getBodyCount()` | Returns the body count. |
| `world:getCallbacks()` | Returns the callbacks. |
| `world:getContactCount()` | Returns the contact count. |
| `world:getContactFilter()` | Returns the contact filter. |
| `world:getContacts()` | Returns the contacts. |
| `world:getGravity()` | Returns the gravity. |
| `world:getJointCount()` | Returns the joint count. |
| `world:getJoints()` | Returns the joints. |
| `world:isDestroyed()` | Returns a boolean: destroyed. |
| `world:isLocked()` | Returns a boolean: locked. |
| `world:isSleepingAllowed()` | Returns a boolean: sleeping allowed. |
| `world:queryBoundingBox(x1, y1, x2, y2, callback)` | Calls a function for every fixture whose bounding box overlaps the rectangle. |
| `world:rayCast(x1, y1, x2, y2, callback)` | Casts a ray and reports the fixtures it hits through a callback. |
| `world:setCallbacks(begin, finish, pre, post)` | Sets the callbacks. |
| `world:setContactFilter(fn)` | Sets the contact filter. |
| `world:setGravity(x, y)` | Sets the gravity. |
| `world:setSleepingAllowed(v)` | Sets the sleeping allowed. |
| `world:translateOrigin(x, y)` | Shifts the origin of the world. |
| `world:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |
| `world:update(dt, velocityIterations, positionIterations)` | Advances it by one step. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 19 of 25

[← katsa.notification](notification.md) · [Contents](../../book/README.md) · [katsa.process →](process.md)
<!-- /book:nav -->
