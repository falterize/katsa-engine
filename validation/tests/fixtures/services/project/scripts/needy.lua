-- Reads another service while it is created: that service is created first.
local Needy = { className = 'Needy' }

function Needy:create()
    local ready = Saves.data ~= nil -- reading Saves creates it first
    ServicesLog[#ServicesLog + 1] = 'Needy:create ' .. tostring(ready)
end

return Needy
