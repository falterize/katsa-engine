-- A service without pause: a scene that switches it off destroys it, and it is created again after.
local Saves = { className = 'Saves' }

function Saves:create()
    self.data = {}
    ServicesLog[#ServicesLog + 1] = 'Saves:create'
end

function Saves:destroy()
    ServicesLog[#ServicesLog + 1] = 'Saves:destroy'
end

return Saves
