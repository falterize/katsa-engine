-- Services: modules of `scripts/` (see core/classNames) that live on their own, switched on in
-- conf.lua like plugins:
--
--   project conf.lua: services = { Audio = { volume = 0.8 }, Saves = true }
--   scene conf.lua:   services = { Hud = true, Audio = { volume = 0.3 }, Saves = false }
--
-- A service is a `className` module with optional hooks, called with the module as `self`:
-- `create(context)`, `update(dt)` (real frame time), `destroy()`, `pause()` + `resume()` and
-- `configure(options)`. A project service lives from the start of the program; a service of a
-- scene's own `scripts/` lives with that scene. A scene can switch a project service off for as
-- long as it runs (`false`) or give it other settings: the service is paused when it has
-- `pause` and `resume`, otherwise destroyed and created again afterwards; new settings go through
-- `configure` or, without it, the same destroy and create.
--
-- One controller per scene manager. Reading the global of a service that is not created yet
-- creates it first, so services start in the order they need each other.
local Options = require('../../core.options')
local ClassNames = require('../../core.classNames')
local Traceback = require('../../core.util.traceback')

local Services = {}
Services.__index = Services

local LABEL = '{ Audio = { volume = 0.8 }, Saves = true, Hud = false }'

function Services.new(manager)
    return setmetatable({
        manager = manager,
        projectIndex = {},
        projectConf = {},
        instances = {}, -- by scope key
        order = {}, -- creation order
        scenes = {}, -- entered scenes: { host, suspended, conf }
        desired = {},
    }, Services)
end

local function sorted(map)
    local names = {}
    for name in pairs(map) do
        names[#names + 1] = name
    end
    table.sort(names)
    return names
end

local function known(self, host)
    local names = {}
    for name in pairs(self.projectIndex) do
        names[name] = true
    end
    for name in pairs(host and host.package.classes or {}) do
        names[name] = true
    end
    return table.concat(sorted(names), ', ')
end

-- Runs a hook of the service; a failure names the service and keeps the stack.
local function call(instance, hook, ...)
    local fn = instance.module[hook]
    if type(fn) ~= 'function' then
        return false
    end
    local ok, message = xpcall(fn, Traceback.handler, instance.module, ...)
    if not ok then
        error(('Service %s: %s failed: %s'):format(instance.name, hook, tostring(message)), 0)
    end
    return true
end

local function load(self, entry, host)
    if host then
        return host.package:loadClass(entry)
    end
    return ClassNames.resolve(entry, ClassNames.requireRooted)
end

-- Where the global of an instance lives: `_G` for a project service, the scene's environment for a
-- scene service. Unset while the service is off, so a read reaches `entry.access`.
local function publish(instance, on)
    local env = instance.host and instance.host.package.environment or _G
    if env then
        rawset(env, instance.name, on and instance.module or nil)
    end
end

local function key(name, host)
    return host and (tostring(host) .. ':' .. name) or name
end

-- Creation -----------------------------------------------------------------------------------

function Services:create(entry, values, host)
    local module = load(self, entry, host)
    local label = 'Service "' .. entry.name .. '"'
    local instance = {
        name = entry.name,
        entry = entry,
        module = module,
        host = host,
        options = Options.resolve(module.options, values, label),
        state = 'creating',
    }
    self.instances[key(entry.name, host)] = instance
    local ok, message = pcall(call, instance, 'create', {
        name = entry.name,
        options = Options.copy(instance.options),
        scene = host,
        kind = host and 'scene' or 'project',
    })
    if not ok then
        self.instances[key(entry.name, host)] = nil
        error(message, 0)
    end
    instance.state = 'running'
    self.order[#self.order + 1] = instance
    publish(instance, true)
    return instance
end

local function forget(self, instance)
    self.instances[key(instance.name, instance.host)] = nil
    for index, other in ipairs(self.order) do
        if other == instance then
            table.remove(self.order, index)
            break
        end
    end
    publish(instance, false)
end

function Services:destroy(instance)
    forget(self, instance)
    instance.state = 'destroyed'
    call(instance, 'destroy')
end

-- Switches a running service off for now: paused when it can resume, destroyed otherwise.
function Services:pause(instance)
    local module = instance.module
    if type(module.pause) == 'function' and type(module.resume) == 'function' then
        publish(instance, false)
        instance.state = 'paused'
        call(instance, 'pause')
    else
        self:destroy(instance)
    end
end

function Services:resume(instance, values)
    local label = 'Service "' .. instance.name .. '"'
    local options = Options.resolve(instance.module.options, values, label)
    if not Options.equal(options, instance.options) then
        instance.options = options
        if not call(instance, 'configure', Options.copy(options)) then
            self:destroy(instance)
            return self:create(instance.entry, values, instance.host)
        end
    end
    instance.state = 'running'
    publish(instance, true)
    call(instance, 'resume')
    return instance
end

-- The service for a project name is running with `values` (created, resumed or reconfigured).
function Services:ensure(entry, values, host)
    local instance = self.instances[key(entry.name, host)]
    if instance and instance.state == 'creating' then
        error('Circular service dependency on ' .. entry.name .. ' (' .. entry.path .. ')', 0)
    end
    if not instance then
        return self:create(entry, values, host)
    end
    if instance.state == 'paused' then
        return self:resume(instance, values)
    end
    local options =
        Options.resolve(instance.module.options, values, 'Service "' .. entry.name .. '"')
    if not Options.equal(options, instance.options) then
        instance.options = options
        if not call(instance, 'configure', Options.copy(options)) then
            self:destroy(instance)
            return self:create(entry, values, host)
        end
    end
    return instance
end

-- Access ---------------------------------------------------------------------------------------

-- A service is claimed once its name is in a conf: its global then answers through this function
-- until the service runs.
local function claim(self, entry, host)
    entry.access = function()
        return self:access(entry, host)
    end
end

function Services:access(entry, host)
    local wanted
    if host then
        wanted = self.hostConf[host] and self.hostConf[host][entry.name]
    else
        wanted = self.desired[entry.name]
    end
    local instance = self.instances[key(entry.name, host)]
    if instance and (instance.state == 'running' or instance.state == 'paused') then
        return instance.module
    end
    if wanted then
        return self:ensure(entry, wanted.values, host).module
    end
    error(
        ('%s is a service that is not on here: add it to `services` in conf.lua'):format(
            entry.name
        ),
        0
    )
end

-- Project and scenes ---------------------------------------------------------------------------

local function layered(self)
    local conf = Options.layer(self.projectConf, nil)
    for _, entered in ipairs(self.scenes) do
        if not entered.suspended then
            conf = Options.layer(Options.toConf(conf), entered.projectConf)
        end
    end
    return conf
end

-- Brings the project services in line with the project's conf and the scenes that are running.
function Services:reconcile()
    if self.closing then
        return
    end
    self.desired = layered(self)
    self.hostConf = self.hostConf or {}
    for index = #self.order, 1, -1 do
        local instance = self.order[index]
        local off = not instance.host and not self.desired[instance.name]
        if off and instance.state == 'running' then
            self:pause(instance)
        end
    end
    -- Every wanted service answers for its global before the first one is created, so a `create`
    -- that reads another service creates it first.
    local names = sorted(self.desired)
    for _, name in ipairs(names) do
        claim(self, self.projectIndex[name], nil)
    end
    for _, name in ipairs(names) do
        self:ensure(self.projectIndex[name], self.desired[name].values, nil)
    end
end

-- The project's `services` conf; creates them before the first scene loads.
function Services:startProject(conf)
    self.projectIndex = ClassNames.project()
    self.projectConf = Options.checked(conf, 'Project services', LABEL)
    self.hostConf = {}
    for name in pairs(self.projectConf) do
        assert(
            self.projectIndex[name],
            ('Project services names "%s", which is no className in scripts/ (known: %s)'):format(
                name,
                known(self)
            )
        )
    end
    self:reconcile()
end

-- A scene that is loading: its services are created (they exist before its `create` runs) and its
-- settings for project services take effect.
function Services:enter(host)
    local conf = Options.checked(host.settings.services, 'Scene services', LABEL)
    local classes = host.package.classes
    local entered = { host = host, projectConf = {}, sceneConf = {} }
    for name, value in pairs(conf) do
        if classes[name] then
            entered.sceneConf[name] = value
        elseif self.projectIndex[name] then
            entered.projectConf[name] = value
        else
            error(
                ('Scene services names "%s", which is no className in scripts/ (known: %s)'):format(
                    name,
                    known(self, host)
                ),
                0
            )
        end
    end
    self.scenes[#self.scenes + 1] = entered
    local layer = Options.layer(entered.sceneConf, nil)
    self.hostConf = self.hostConf or {}
    self.hostConf[host] = layer
    for _, name in ipairs(sorted(layer)) do
        claim(self, classes[name], host)
    end
    self:reconcile()
    for _, name in ipairs(sorted(layer)) do
        self:ensure(classes[name], layer[name].values, host)
    end
end

local function find(self, host)
    for index, entered in ipairs(self.scenes) do
        if entered.host == host then
            return entered, index
        end
    end
end

-- The scene is gone: its services are destroyed and its overrides lifted.
function Services:leave(host)
    local entered, index = find(self, host)
    if not entered then
        return
    end
    for position = #self.order, 1, -1 do
        local instance = self.order[position]
        if instance.host == host then
            self:destroy(instance)
        end
    end
    table.remove(self.scenes, index)
    self.hostConf[host] = nil
    self:reconcile()
end

-- A frozen scene: its services pause and its overrides lift until it is shown again.
function Services:suspend(host)
    local entered = find(self, host)
    if not entered or entered.suspended then
        return
    end
    entered.suspended = true
    for position = #self.order, 1, -1 do
        local instance = self.order[position]
        if instance.host == host and instance.state == 'running' then
            self:pause(instance)
        end
    end
    self:reconcile()
end

function Services:resumeScene(host)
    local entered = find(self, host)
    if not entered or not entered.suspended then
        return
    end
    entered.suspended = nil
    self:reconcile()
    for _, name in ipairs(sorted(self.hostConf[host])) do
        self:ensure(host.package.classes[name], self.hostConf[host][name].values, host)
    end
end

-- A scene under another one (a pause menu on a game) stops updating its services.
local function covered(self, host)
    local stack = self.manager.stack or {}
    for index, scene in ipairs(stack) do
        if scene == host then
            return index ~= #stack
        end
    end
    return false
end

function Services:update(dt)
    for _, instance in ipairs({ unpack(self.order) }) do
        if
            instance.state == 'running'
            and type(instance.module.update) == 'function'
            and (not instance.host or not covered(self, instance.host))
        then
            call(instance, 'update', dt)
        end
    end
end

-- The program ends: everything is destroyed, newest first. Every service gets its turn; the first
-- failure is raised afterwards.
function Services:release()
    local first
    for index = #self.order, 1, -1 do
        local instance = self.order[index]
        local ok, message = pcall(self.destroy, self, instance)
        first = first or (not ok and message or nil)
    end
    self.instances, self.order, self.scenes = {}, {}, {}
    if first then
        error(first, 0)
    end
end

return Services
