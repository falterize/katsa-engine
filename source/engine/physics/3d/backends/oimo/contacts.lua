local O = require('./types')
local Signals = require('source.engine.nodes.core.signals')

local Contacts = {}

-- One event policy for initial shapes and replacement colliders on both backends.
function Contacts.create(body)
    local self = body
    local callback = O.ContactCallback.new()

    local function notify(phase, contact)
        if self.destroyed or self.node.destroyed or self.node._destroying then
            return
        end
        local first, second = contact:getShape1().userData, contact:getShape2().userData
        local other = first == self and second or first
        self:_recordContact(other, contact, phase == 'begin')
        Signals.emit(
            self.node,
            phase == 'begin' and 'contactBegin' or 'contactEnd',
            other.node,
            contact
        )
        if not self.destroyed and not self.node.destroyed and self.settings.onContact then
            self.settings.onContact(self, phase, contact)
        end
    end
    callback.beginContact = function(_, contact)
        notify('begin', contact)
    end
    callback.endContact = function(_, contact)
        notify('end', contact)
    end
    return callback
end

return Contacts
