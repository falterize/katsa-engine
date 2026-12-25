-- Writes docs/inventory/nodes/<Class>.md for every node class (plugin classes included): the
-- facts the runtime knows about it (base chain, source file, every inspector property with type,
-- default, range, options, visibility rule and hint, own methods). The files are the raw material
-- of the documentation rewrite; `--docs.inventory` regenerates them.
local Node = require('source.engine.nodes')
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Plugins = require('source.engine.plugins')
local Schema = require('source.engine.editor.inspectors.schema')

local Inventory = {}

local OUT = 'docs/inventory/nodes'

local function sorted(set)
    local list = {}
    for key in pairs(set) do
        list[#list + 1] = key
    end
    table.sort(list, function(a, b)
        return tostring(a) < tostring(b)
    end)
    return list
end

local function show(value)
    local kind = type(value)
    if kind == 'string' then
        return ("'%s'"):format(value)
    elseif kind == 'table' then
        local parts = {}
        for index = 1, math.min(#value, 6) do
            parts[#parts + 1] = show(value[index])
        end
        if #value == 0 and getmetatable(value) == nil then
            return '{…}'
        end
        return '{' .. table.concat(parts, ', ') .. '}'
    elseif kind == 'nil' then
        return '—'
    elseif kind == 'userdata' then
        local text = tostring(value)
        if text:find('^userdata') then
            -- A managed UDim2/colour vector: show its numbers.
            local parts = {}
            for index = 1, 4 do
                local ok, item = pcall(function()
                    return value[index]
                end)
                if ok and type(item) == 'number' then
                    parts[#parts + 1] = tostring(item)
                end
            end
            return '{' .. table.concat(parts, ', ') .. '}'
        end
        return text
    elseif kind == 'function' then
        -- A method shadowing a property: its address changes every run.
        return 'function'
    end
    return tostring(value)
end

local function visibility(descriptor)
    local rule = descriptor.visibleWhen
    if type(rule) == 'function' then
        return 'function'
    elseif type(rule) == 'table' then
        if rule.key then
            local what = rule.equals ~= nil and ('= ' .. show(rule.equals))
                or rule.oneOf and ('in ' .. table.concat(rule.oneOf, '/'))
                or 'present'
            return rule.key .. ' ' .. what
        end
        return 'all of ' .. #rule .. ' rules'
    end
    return ''
end

local function ownMethods(class)
    local methods = {}
    for key, value in pairs(class) do
        if type(value) == 'function' and type(key) == 'string' and key:sub(1, 1) ~= '_' then
            local info = debug.getinfo(value, 'S')
            methods[key] = ('%s:%d'):format(info.short_src, info.linedefined)
        end
    end
    return methods
end

function Inventory.run(self)
    os.execute('mkdir -p ' .. OUT)
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local world =
        World3D.new(resources, require('source.engine.graphics.lighting.defaults').create())
    -- Parents a class may need: a World2D (2D and UI nodes), a Mesh3D (appearances, decals) and a
    -- physics world (constraints).
    pcall(world.createPhysics, world, {})
    local ui = world:create('World2D', { name = 'ProbeUI' })
    pcall(function()
        ui:createPhysics({})
    end)
    local mesh = world:create('Mesh3D', { name = 'ProbeMesh' })
    local body = world:create('Body3D', { name = 'ProbeBody' })
    pcall(function()
        world.audio = self.manager.audio:scope(self.manager.resources:scope())
    end)
    local body2D = select(2, pcall(world.create, world, 'Body2D', { name = 'ProbeBody2D' }, ui))
    local sound = select(2, pcall(world.create, world, 'Sound', { name = 'ProbeSound' }))
    local names = Plugins.names()
    local ok = pcall(Plugins.activate, world, names)
    local classes = {}
    for name, class in pairs(Node.classes) do
        classes[name] = class
    end
    for name, class in pairs(world.nodeTypes or {}) do
        classes[name] = class
    end
    local count, failed, unhinted = 0, {}, {}
    for _, name in ipairs(sorted(classes)) do
        local class = classes[name]
        local created, node
        for _, parent in ipairs({
            false,
            ui.content,
            ui,
            mesh,
            body,
            sound or false,
            body2D or false,
        }) do
            created, node = pcall(world.create, world, name, { name = 'Probe' }, parent or nil)
            if created then
                break
            end
        end
        if not created then
            failed[#failed + 1] = name .. ': ' .. tostring(node):sub(1, 80)
            node = nil
        end
        if not created and (name == 'Environment' or name == 'World3D') then
            created, node = true, world._node:find({ className = name }) or world._node
            if name == 'World3D' then
                node = world._node
            end
        end
        local chain, level = {}, class.base
        while level do
            chain[#chain + 1] = level.name
            level = level.base
        end
        local out = { '# ' .. name, '' }
        out[#out + 1] = 'Base chain: ' .. (#chain > 0 and table.concat(chain, ' → ') or '—')
        out[#out + 1] = ''
        if node then
            local keys = Schema.keys(node, {})
            out[#out + 1] = '## Properties (' .. #keys .. ')'
            out[#out + 1] = ''
            out[#out + 1] = '| key | type | default | min | max | options | visible when | hint |'
            out[#out + 1] = '| --- | --- | --- | --- | --- | --- | --- | --- |'
            for _, key in ipairs(keys) do
                local descriptor = Schema.descriptor(node, key)
                local value = node[key]
                local options = Schema.options(node, key)
                if type(options) == 'function' then
                    options = nil
                end
                if not Schema.hint(node, key) then
                    unhinted[#unhinted + 1] = name .. '.' .. key
                end
                out[#out + 1] = ('| %s | %s | %s | %s | %s | %s | %s | %s |'):format(
                    key,
                    type(value),
                    show(value):gsub('|', '/'),
                    show(descriptor.min),
                    show(descriptor.max),
                    options and table.concat(options, ', ') or '',
                    visibility(descriptor),
                    tostring(Schema.hint(node, key) or 'NO HINT'):gsub('|', '/')
                )
            end
            out[#out + 1] = ''
            if name ~= 'Environment' and name ~= 'World3D' then
                node:destroy()
            end
        else
            out[#out + 1] = '(could not be created without arguments)'
            out[#out + 1] = ''
        end
        out[#out + 1] = '## Own methods'
        out[#out + 1] = ''
        local methods = ownMethods(class)
        for _, method in ipairs(sorted(methods)) do
            out[#out + 1] = ('- `%s` — %s'):format(method, methods[method])
        end
        out[#out + 1] = ''
        local file = assert(io.open(('%s/%s.md'):format(OUT, name), 'w'))
        file:write(table.concat(out, '\n'))
        file:close()
        count = count + 1
    end
    print(('Inventory: %d classes, plugins ok=%s'):format(count, tostring(ok)))
    for _, line in ipairs(failed) do
        print('Not created: ' .. line)
    end
    -- Every inspector property needs a hint: the reference pages are written from them.
    for index = 1, math.min(#unhinted, 20) do
        print('No hint: ' .. unhinted[index])
    end
    if self.check then
        self:check(
            #unhinted == 0,
            'Every inspector property has a hint (' .. #unhinted .. ' missing)'
        )
    end
end

return Inventory
