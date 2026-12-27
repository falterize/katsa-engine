-- The reference pages (docs/reference/api and docs/reference/nodes) match the live runtime.
local Node = require('source.engine.nodes')
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Plugins = require('source.engine.plugins')
local Api = require('validation.tests.versions.v109.referenceApi')
local Nodes = require('validation.tests.versions.v109.referenceNodes')

local Module = {}

-- Callbacks the game assigns itself are documented but are not functions of the runtime.
local ASSIGNED = { ['katsa.lowmemory'] = true }

local function listing(path)
    local names = {}
    local handle = io.popen('ls ' .. path)
    for name in handle:lines() do
        names[#names + 1] = name
    end
    handle:close()
    return names
end

-- Names on the signals page that are not signals of one class: methods that return a signal, and
-- names the page builds from two parts (`'collision' .. 'Enter'`).
local COMPUTED = {
    getAttributeSignal = true,
    getPropertySignal = true,
    getMarkerSignal = true,
    collisionEnter = true,
    collisionExit = true,
    triggerEnter2D = true,
}

-- Every signal of docs/reference/nodes/signals.md is emitted (or connected) by the engine source.
local function signalProblems()
    local problems = {}
    local column
    for line in io.lines('docs/reference/nodes/signals.md') do
        if line:match('^|') then
            local cells = {}
            for cell in (line:sub(2) .. '|'):gmatch('([^|]*)|') do
                cells[#cells + 1] = cell
            end
            if cells[1] and cells[1]:match('^%s*Signal%s*$') then
                column = 1
            elseif cells[2] and cells[2]:match('^%s*Signal%s*$') then
                column = 2
            elseif column and cells[column] and not cells[column]:match('^%s*%-%-%-') then
                for name in cells[column]:gmatch('`([%a]+)') do
                    if not COMPUTED[name] then
                        local grep = io.popen(
                            'grep -rlE "\'' .. name .. "'|'" .. name .. ':" source 2>/dev/null'
                        )
                        local found = grep:read('*l')
                        grep:close()
                        if not found then
                            problems[#problems + 1] = name
                        end
                    end
                end
            end
        else
            column = nil
        end
    end
    return problems
end

function Module.run(self)
    require('validation.tests.versions.v109.docsCode').run(self)
    require('validation.tests.versions.v109.tutorialDocs').run(self)
    local missingSignals = signalProblems()
    self:check(
        #missingSignals == 0,
        'Every signal of the signals page is emitted by the engine: '
            .. table.concat(missingSignals, ', ')
    )
    local problems = {}
    for _, page in ipairs(listing('docs/reference/api')) do
        local name = page:match('^(.*)%.md$')
        if name and name ~= 'README' then
            local stale, missing =
                Api.compare(page, name == 'katsa' and 'katsa' or 'katsa.' .. name)
            for _, function_ in ipairs(stale) do
                if not ASSIGNED[function_] then
                    problems[#problems + 1] = function_ .. ': documented, not in code'
                end
            end
            for _, function_ in ipairs(missing) do
                problems[#problems + 1] = function_ .. ': in code, not documented'
            end
        end
    end
    self:check(
        #problems == 0,
        'The API reference lists the functions of every module ' .. table.concat(problems, '; ')
    )
    if not Module.write then
        -- The Russian pages are generated from the English ones and a dictionary.
        local ok = os.execute('python3 tools/docs/translateReference.py --check >/dev/null 2>&1')
        self:check(
            ok == true or ok == 0,
            'The Russian reference is up to date (python3 tools/docs/translateReference.py)'
        )
    end
    local stale = Api.syncDescriptions(Module.write)
    if Module.write then
        print('API functions without a source comment: ' .. table.concat(stale, ', '))
    end
    self:check(
        #stale == 0 or Module.write,
        'Every API description is the comment above the function (run --test-docs.reference): '
            .. table.concat(stale, ', ', 1, math.min(#stale, 12))
            .. (#stale > 12 and ' ... ' .. #stale .. ' in all' or '')
    )
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local world =
        World3D.new(resources, require('source.engine.graphics.lighting.defaults').create())
    Plugins.activate(
        world,
        { 'pathfinding', 'ik', 'lod', 'ragdoll', 'uiStyler', 'imgui', 'devTools' }
    )
    local problems = Nodes.compare(function(name)
        return world.nodeTypes[name] or Node.classes[name]
    end)
    self:check(
        #problems == 0,
        'The node reference matches the classes'
            .. (#problems > 0 and ': ' .. table.concat(problems, '; ') or '')
    )
    local lookup = function(name)
        return world.nodeTypes[name] or Node.classes[name]
    end
    stale = Nodes.syncDescriptions(lookup, Module.write)
    self:check(
        #stale == 0 or Module.write,
        'Every property row has its class type, range and plugin hint (run --test-docs.reference '
            .. 'to rewrite): '
            .. table.concat(stale, ', ', 1, math.min(#stale, 12))
    )
    local methods = Nodes.syncMethods(lookup, Module.write)
    if Module.write then
        print('Node methods without a source comment: ' .. table.concat(methods, ', '))
    end
    self:check(
        #methods == 0 or Module.write,
        'Every node method description is the comment above the method (run --test-docs.reference): '
            .. table.concat(methods, ', ', 1, math.min(#methods, 12))
            .. (#methods > 12 and ' ... ' .. #methods .. ' in all' or '')
    )
end

return Module
