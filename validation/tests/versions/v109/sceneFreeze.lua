-- SceneManager: freeze / thaw / drop keep a scene alive while another one runs.
local Manager = require('source.engine.core.loop.sceneManager')
local Module = {}

local function scene(log, name)
    local self = { name = name, updates = 0, draws = 0 }
    function self:update(dt)
        self.updates = self.updates + 1
    end
    function self:draw()
        self.draws = self.draws + 1
    end
    function self:suspend()
        log[#log + 1] = name .. ' suspend'
    end
    function self:resume()
        log[#log + 1] = name .. ' resume'
    end
    function self:release()
        log[#log + 1] = name .. ' release'
    end
    return self
end

function Module.run(self)
    local manager = Manager.new({})
    local log = {}
    local function factory(name)
        return function()
            return scene(log, name)
        end
    end
    local hub = manager:switch(factory('hub'))
    manager:update(1 / 60)
    manager:freeze('hub', factory('mini'))
    local mini = manager.stack[1]
    self:check(#manager.stack == 1 and mini.name == 'mini', 'freeze shows the new scene alone')
    self:check(
        manager:isFrozen('hub') and manager:getFrozen('hub') == hub,
        'the old scene is kept under its key'
    )
    manager:update(1 / 60)
    manager:draw()
    self:check(hub.updates == 1 and hub.draws == 0, 'a frozen scene is neither updated nor drawn')
    self:check(log[1] == 'hub suspend' and not log[2], 'a frozen scene is suspended, not released')

    manager:thaw('hub')
    self:check(
        manager.stack[1] == hub and not manager:isFrozen('hub'),
        'thaw brings the frozen scene back'
    )
    self:check(
        log[2] == 'mini release' and log[3] == 'hub resume',
        'thaw releases the scene shown and resumes the old one'
    )
    manager:update(1 / 60)
    self:check(hub.updates == 2, 'the thawed scene runs again from where it was')

    -- Two scenes take turns without a reload.
    manager:freeze('hub', factory('menu'))
    local menu = manager.stack[1]
    manager:thaw('hub', { freeze = 'menu' })
    self:check(
        manager.stack[1] == hub and manager:getFrozen('menu') == menu,
        'thaw can freeze the scene it replaces'
    )
    manager:thaw('menu')
    self:check(manager.stack[1] == menu, 'the frozen menu comes back')

    -- A scene asking from its own update is served after the update.
    function menu:update()
        manager:freeze('menu', factory('late'))
    end
    manager:update(1 / 60)
    self:check(
        manager:isFrozen('menu') and manager.stack[1].name == 'late',
        'a transition requested during update runs after it'
    )

    -- A thaw that would freeze under a key in use changes nothing (it released the scenes).
    manager:freeze('spare', factory('spare'))
    local spare = manager.stack[1]
    manager:thaw('menu', { freeze = 'spare' })
    self:check(
        manager.stack[1] == spare
            and manager:isFrozen('menu')
            and manager:getFrozen('spare').name == 'late',
        'thaw with a freeze key in use reports it and keeps every scene'
    )
    manager:thaw('spare')

    -- drop and release dispose what is frozen.
    for index in pairs(log) do
        log[index] = nil
    end
    self:check(manager:drop('menu') and log[1] == 'menu release', 'drop releases a frozen scene')
    manager:freeze('again', factory('other'))
    manager:release()
    local released = {}
    for _, line in ipairs(log) do
        released[line] = true
    end
    self:check(
        released['late release'] and released['other release'],
        'releasing the manager releases frozen scenes too'
    )
end

return Module
