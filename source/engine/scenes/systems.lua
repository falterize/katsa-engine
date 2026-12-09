local Systems = {}
Systems.__index = Systems

function Systems.new(scene)
    return setmetatable({ scene = scene, ordered = {}, named = {}, updating = false }, Systems)
end

function Systems:add(name, system, enabled)
    assert(not self.released and not self.updating, 'Register systems outside update callbacks')
    assert(type(name) == 'string' and not self.named[name], 'Duplicate system: ' .. tostring(name))
    assert(type(system) == 'table', 'A system must be a module instance')
    local entry = { name = name, system = system, enabled = enabled ~= false }
    self.named[name] = entry
    self.ordered[#self.ordered + 1] = entry
    if entry.enabled and system.start then
        system:start(self.scene)
        entry.started = true
    end
    return system
end

-- Registers every module in `<scene root>/systems` once, at creation: `settings` maps a system name to
-- { order, enabled } (default order 100, enabled), the rest is alphabetical. A system module exports
-- create(state, scene, context, settings) returning the system.
function Systems.discover(scene, context, state, settings)
    settings = settings or {}
    local entries = {}
    local folder = context.root .. '/systems'
    for _, filename in ipairs(katsa.filesystem.getDirectoryItems(folder)) do
        if
            filename:match('%.lua$')
            and katsa.filesystem.getInfo(folder .. '/' .. filename, 'file')
        then
            local name =
                assert(filename:match('^([%w_]+)%.lua$'), 'Invalid system module: ' .. filename)
            local own = settings[name] or { order = 100, enabled = true }
            entries[#entries + 1] = { name = name, settings = own, order = own.order or 100 }
        end
    end
    table.sort(entries, function(a, b)
        if a.order == b.order then
            return a.name < b.name
        end
        return a.order < b.order
    end)
    for _, entry in ipairs(entries) do
        local Module = context:require('systems.' .. entry.name)
        assert(
            type(Module.create) == 'function',
            'System must export create(state, scene, context)'
        )
        scene.systems:add(
            entry.name,
            Module.create(state, scene, context, entry.settings),
            entry.settings.enabled
        )
    end
end

function Systems:setEnabled(name, enabled)
    local entry = assert(self.named[name], 'Unknown system: ' .. tostring(name))
    assert(type(enabled) == 'boolean', 'System enabled must be a boolean')
    entry.enabled = enabled
    if enabled and not entry.started and entry.system.start then
        entry.system:start(self.scene)
        entry.started = true
    end
end

function Systems:isEnabled(name)
    return assert(self.named[name], 'Unknown system: ' .. tostring(name)).enabled
end

-- `systems:update(dt)` runs every enabled system; `systems:update('name', dt)` runs one of them
-- whatever the focus. While the window is unfocused (`scene.focused == false`) the plain form skips
-- every system except those that set `unfocused = true` (a hosted server, a network client): such a
-- system is called in every phase and checks `scene.focused` itself.
local function run(self, phase, first, second)
    if type(first) == 'string' then
        local entry = assert(self.named[first], 'Unknown system: ' .. first)
        if entry.enabled and entry.system[phase] then
            entry.system[phase](entry.system, second)
        end
        return
    end
    local focused = self.scene.focused ~= false
    self.updating = true
    for i = 1, #self.ordered do
        local entry = self.ordered[i]
        local system = entry.system
        if entry.enabled and system[phase] and (focused or system.unfocused == true) then
            system[phase](system, first)
        end
    end
    self.updating = false
end

function Systems:update(first, second)
    run(self, 'update', first, second)
end

function Systems:update3D(first, second)
    run(self, 'update3D', first, second)
end

function Systems:update2D(first, second)
    run(self, 'update2D', first, second)
end

function Systems:release()
    if self.released then
        return
    end
    self.released = true
    local failure
    for i = #self.ordered, 1, -1 do
        local system = self.ordered[i].system
        if system.release then
            local ok, message = pcall(system.release, system)
            failure = failure or not ok and message
        end
    end
    self.ordered, self.named = {}, {}
    if failure then
        error(failure, 0)
    end
end

return Systems
