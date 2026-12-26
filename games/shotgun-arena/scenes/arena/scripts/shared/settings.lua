-- Player settings that persist between runs (nickname, room defaults, graphics, mouse). `Settings.load`
-- fills `Settings.values` from the save folder, `Settings.save` writes it back, `Settings.apply`
-- pushes the graphics and look values into the running game.
local Settings = { className = 'Settings' }

Settings.defaults = {
    name = '',
    roomName = 'ARENA',
    port = 7777,
    maxPlayers = 8,
    density = 1, -- render density; below 1 draws fewer pixels (the sandbox crops the frame at 0.5)
    sensitivity = 0.11, -- degrees per pixel
    fov = 92,
}
Settings.values = {}
for k, v in pairs(Settings.defaults) do
    Settings.values[k] = v
end

function Settings.load(scene)
    Settings.scope = scene.data:scope('settings')
    local ok, saved = pcall(function()
        return (Settings.scope:read('settings.json', { defaults = Settings.defaults }))
    end)
    if ok and type(saved) == 'table' then
        for k, default in pairs(Settings.defaults) do
            if type(saved[k]) == type(default) then
                Settings.values[k] = saved[k]
            end
        end
    end
    if Settings.values.name == '' then
        Settings.values.name = 'PLAYER' .. math.random(10, 99)
    end
end

function Settings.save()
    if Settings.scope then
        pcall(function()
            Settings.scope:write('settings.json', Settings.values, { defaults = Settings.defaults })
        end)
    end
end

function Settings.apply(state)
    local v = Settings.values
    Config.look.mouseSensitivity = v.sensitivity
    Config.camera.baseFov = v.fov
    if state.environment and state.environment.render then
        state.environment.render.renderDensity = v.density
    end
end

return Settings
