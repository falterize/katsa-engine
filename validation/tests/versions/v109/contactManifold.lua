-- A 2D contact without points (the boxes overlap, the shapes do not touch) reports a zero normal:
-- Box2D leaves that manifold uninitialized, and the garbage floats read from Lua were NaNs that
-- LuaJIT took for object references, which corrupted the heap.
local Module = {}

function Module.run(self)
    local world = katsa.physics.newWorld(0, 0, true)
    local function circle(x)
        local body = katsa.physics.newBody(world, x, 0, 'static')
        katsa.physics.newFixture(body, katsa.physics.newCircleShape(1))
        return body
    end
    local a = circle(0)
    circle(2.05)
    a:setType('dynamic') -- a static pair has no contact
    world:update(1 / 60)
    local contacts = world:getContacts()
    local contact = contacts[1]
    self:check(
        #contacts == 1 and not contact:isTouching(),
        'Two circles whose boxes overlap have a contact that is not touching'
    )
    if contact then
        local nx, ny = contact:getNormal()
        self:check(
            nx == 0 and ny == 0 and select('#', contact:getPositions()) == 0,
            'A contact without points has a zero normal and no positions: ' .. tostring(nx)
        )
    end
    world:destroy()
end

return Module
