-- Lua body/shape representation shared by the two adapters. This module does
-- not create or step a simulation world. It keeps the historical raw/math API,
-- debug geometry and exact sensor narrow phase compatible with v101.
local Bodies = require('./bodies')
local Colliders = require('./colliders')
local Contacts = require('./contacts')

local BodyData = {}

function BodyData:createBody(object, settings, scale)
    return Bodies.create(self.physics, object, settings, scale)
end

function BodyData:createColliderCandidate()
    return Bodies.createColliderCandidate()
end

function BodyData:addCollider(body, collider)
    return Colliders.add(body, collider)
end

function BodyData:bindContact(body, shape)
    shape:setContactCallback(Contacts.create(body))
end

function BodyData:refreshFilters(body)
    Colliders.refreshFilters(body)
end

return BodyData
