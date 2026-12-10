-- Diagnostic: where multiplayerCars allocates Lua memory per frame, on foot and in the car. The
-- collector is stopped, so the growth of collectgarbage('count') is exactly what a frame allocates.
-- A call/return hook attributes the growth to the function that was running (run it with -joff).
local Previous = require('validation.tests.versions.v107.physics2D')
local Tests = setmetatable({}, { __index = Previous })
Tests.__index = Tests

local WALK_FROM, DRIVE_FROM = 100, 240
local FRAMES = tonumber(os.getenv('KATSA_ALLOC_FRAMES')) or 60

function Tests.new(manager)
    local self = setmetatable(Previous.new(manager), Tests)
    self.frame = 0
    self.phase = { walk = { update = 0, draw = 0, n = 0 }, drive = { update = 0, draw = 0, n = 0 } }
    return self
end

function Tests:update() end

-- The allocation between two hook events is charged to the Lua line that was running; C functions
-- (string.format, ffi.new, table.concat...) to the Lua line that called them.
local function attribute(sites, last)
    return function(event)
        local now = collectgarbage('count')
        -- On a call the allocation happened in the caller (level 3), on a return in the callee.
        local level = event == 'return' and 2 or 3
        local info = debug.getinfo(level, 'Sl')
        while info and info.what == 'C' do
            level = level + 1
            info = debug.getinfo(level, 'Sl')
        end
        if info then
            local key = info.short_src .. ':' .. info.currentline
            sites[key] = (sites[key] or 0) + (now - last.count)
        end
        last.count = collectgarbage('count')
    end
end

-- Wraps functions to total what each allocates (callees included) per frame; the wrapper forwards
-- its arguments and results untouched, so it adds no allocation of its own.
local function record(totals, label, before, ...)
    local entry = totals[label] or { 0, 0 }
    totals[label] = entry
    entry[1], entry[2] = entry[1] + (collectgarbage('count') - before), entry[2] + 1
    return ...
end

local function measure(owner, name, label, totals)
    local original = owner[name]
    owner[name] = function(...)
        return record(totals, label, collectgarbage('count'), original(...))
    end
end

function Tests:wrap()
    local totals = {}
    self.totals = totals
    local G = require('source.katsa.graphics')
    measure(G, 'rectangle', 'graphics.rectangle', totals)
    measure(G, 'circle', 'graphics.circle', totals)
    measure(G, 'drawInstanced', 'graphics.drawInstanced', totals)
    measure(G, 'draw', 'graphics.draw', totals)
    measure(G, 'print', 'graphics.print', totals)
    measure(G, 'line', 'graphics.line', totals)
    measure(require('source.katsa.graphics.gl.state'), 'flush', 'state.flush', totals)
    measure(require('source.engine.graphics.debug.triangles'), 'mesh', 'triangles.mesh', totals)
    local Platform = require('source.katsa.platform.sdl2')
    measure(Platform, 'getUIScale', 'platform.getUIScale', totals)
    if os.getenv('KATSA_ALLOC_WRAP') == 'all' then
        self:wrapAll(totals)
    end
end

-- KATSA_ALLOC_WRAP=all also wraps every function of the graphics modules and of the shader and
-- mesh classes. Totals include callees, so read them from the leaves up.
function Tests:wrapAll(totals)
    local function every(owner, prefix)
        local names = {}
        for name, value in pairs(owner) do
            -- batch.push runs about 10000 times a frame; its wrapper would allocate more than it measures.
            if type(value) == 'function' and name ~= 'push' and not totals[prefix .. name] then
                names[#names + 1] = name
            end
        end
        for _, name in ipairs(names) do
            measure(owner, name, prefix .. name, totals)
        end
    end
    every(require('source.katsa.graphics'), 'G.')
    every(require('source.katsa.graphics.draw.batch'), 'batch.')
    every(require('source.katsa.graphics.gl.state'), 'state.')
    local shader =
        katsa.graphics.newShader('vec4 effect(vec4 c, Image t, vec2 u, vec2 s) { return c; }')
    local methods = getmetatable(shader).__index
    every(methods, 'shader:')
    -- Uniforms by name: shader:send is wrapped above, so wrap what it was replaced with.
    local labels, send = {}, methods.send
    methods.send = function(self, name, ...)
        local label = labels[name]
        if not label then
            label = 'uniform ' .. tostring(name)
            labels[name] = label
        end
        return record(totals, label, collectgarbage('count'), send(self, name, ...))
    end
    local mesh = katsa.graphics.newMesh(
        { { 'VertexPosition', 'float', 2 } },
        { { 0, 0 } },
        'points'
    )
    every(getmetatable(mesh).__index, 'mesh:')
end

function Tests:draw()
    self.frame = self.frame + 1
    local frame = self.frame
    if frame == 1 then
        self.host = require('game.runtime.application').new(self.manager, 'multiplayerCars')
        self.host:load()
        self.session = self.host.state
        self.session:host('Tester', 47980 + math.floor(os.clock() * 100) % 9, { separate = false })
        if os.getenv('KATSA_ALLOC_WRAP') then
            self:wrap()
        end
        collectgarbage('collect')
        collectgarbage('stop')
    end
    local host = self.host
    if not host then
        return
    end
    local phase = (frame >= WALK_FROM and frame < WALK_FROM + FRAMES and 'walk')
        or (frame >= DRIVE_FROM and frame < DRIVE_FROM + FRAMES and 'drive')
    local sites = phase and (self['sites' .. phase] or {})
    if phase then
        self['sites' .. phase] = sites
    end
    local bucket = phase and self.phase[phase]
    if self.totals and frame == DRIVE_FROM then
        for _, entry in pairs(self.totals) do
            entry[1], entry[2] = 0, 0
        end
    end
    local before = collectgarbage('count')
    local last = { count = before }
    if phase and os.getenv('KATSA_ALLOC_SITES') then
        debug.sethook(attribute(sites, last), 'cr')
    end
    host:update(1 / 60, 1 / 60)
    local middle = collectgarbage('count')
    host:draw()
    local after = collectgarbage('count')
    debug.sethook()
    if bucket then
        bucket.update, bucket.draw, bucket.n =
            bucket.update + (middle - before), bucket.draw + (after - middle), bucket.n + 1
    end
    if frame == 201 then
        self.session.server.game.bot.sightRadius = 0
        self.session:changeCar()
    end
    if frame == DRIVE_FROM + FRAMES then
        for name, bucket_ in pairs(self.phase) do
            print(
                ('ALLOC %-6s update %7.1f KB/frame  draw %7.1f KB/frame'):format(
                    name,
                    bucket_.update / bucket_.n,
                    bucket_.draw / bucket_.n
                )
            )
        end
        for _, name in ipairs({ 'walk', 'drive' }) do
            local list = {}
            for site, bytes in pairs(self['sites' .. name] or {}) do
                list[#list + 1] = { site, bytes }
            end
            table.sort(list, function(a, b)
                return a[2] > b[2]
            end)
            for index = 1, math.min(25, #list) do
                print(
                    ('SITE %-6s %8.1f KB/frame  %s'):format(
                        name,
                        list[index][2] / FRAMES,
                        list[index][1]
                    )
                )
            end
        end
        local rows = {}
        for label, entry in pairs(self.totals or {}) do
            rows[#rows + 1] = { label, entry[1] / FRAMES, entry[2] / FRAMES }
        end
        table.sort(rows, function(a, b)
            return a[2] > b[2]
        end)
        for _, row in ipairs(rows) do
            print(('WRAP %-26s %8.1f KB/frame  %7.1f calls/frame'):format(row[1], row[2], row[3]))
        end
        print('PASSED alloc probe')
        katsa.event.quit()
    end
end

return Tests
