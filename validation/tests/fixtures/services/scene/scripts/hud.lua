local Hud = { className = 'Hud' }

function Hud:create(context)
    ServicesLog[#ServicesLog + 1] = 'Hud:create ' .. tostring(context.scene.tag)
end

function Hud:update()
    ServicesLog[#ServicesLog + 1] = 'Hud:update'
end

function Hud:destroy()
    ServicesLog[#ServicesLog + 1] = 'Hud:destroy'
end

return Hud
