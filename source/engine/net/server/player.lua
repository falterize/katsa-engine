-- A connected client as the server sees it (created by receive.lua when a hello is accepted).
local Player = {}
Player.__index = Player


-- Round trip time in milliseconds, measured through the game link (so simulated conditions
-- count); the transport's own estimate until the first answer.
function Player:getPing()
    return self.ping:get() or self.peer:getPing()
end

function Player:kick(reason)
    self.server:kick(self, reason)
end

return Player
