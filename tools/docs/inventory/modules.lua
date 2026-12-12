-- Writes docs/inventory/api/<module>.md: every public function of the modules a game author
-- uses (`katsa.*` and the engine services), with the signature line, the source position and the
-- comment block written above it. Functions with no comment are the ones to read in the code.
local Modules = {}

local OUT = 'docs/inventory/api'

-- Engine modules (require names) a game or tool script may use.
local ENGINE = {
    'source.engine.core.util.cleanup',
    'source.engine.core.util.stateMachine',
    'source.engine.core.version',
    'source.engine.core.resources',
    'source.engine.math.array',
    'source.engine.math.affine',
    'source.engine.math.cframe',
    'source.engine.import.models',
    'source.engine.ui.widgets.collapsible',
    'source.engine.ui.widgets.textFocus',
    'source.engine.ui.style.theme',
    'source.engine.graphics.geometry.primitives',
    'source.engine.nodes.core.clone',
    'source.engine.input.inputMap',
    'source.engine.world.simulation.picking',
    'source.engine.animation.values.tween',
    'source.engine.animation.values.stepValue',
    'source.engine.animation.clips.sequence',
    'source.engine.animation.clips.formats.flipbookXml',
    'source.engine.localization',
    'source.engine.net',
    'source.engine.plugins',
    'source.engine.scenes.runtime.systems',
    'source.engine.scenes.runtime.stateSystem',
    'source.engine.scenes.runtime.rootNode',
    'source.engine.scenes.runtime.host',
    'source.engine.cameras.controller',
    'source.engine.audio.muLaw',
    'source.engine.graphics.quality.profiles',
    'source.engine.world.world',
}

local cache = {}

local function fileLines(path)
    if not cache[path] then
        local lines = {}
        local file = io.open(path, 'r')
        if file then
            for line in file:lines() do
                lines[#lines + 1] = line
            end
            file:close()
        end
        cache[path] = lines
    end
    return cache[path]
end

-- The signature line and the comment block above `value`.
local function describe(value)
    local info = debug.getinfo(value, 'S')
    if info.what ~= 'Lua' then
        return nil, nil, info.short_src .. ' (native)'
    end
    local lines = fileLines(info.short_src)
    local signature = (lines[info.linedefined] or ''):gsub('^%s+', '')
    local comment, index = {}, info.linedefined - 1
    while index >= 1 and (lines[index] or ''):match('^%s*%-%-') do
        table.insert(comment, 1, (lines[index]:gsub('^%s*%-%-%s?', '')))
        index = index - 1
    end
    return signature, table.concat(comment, '\n'), ('%s:%d'):format(info.short_src, info.linedefined)
end

local function functionsOf(table_)
    local list = {}
    local seen = {}
    local function collect(source, depth)
        if type(source) ~= 'table' or depth > 2 or seen[source] then
            return
        end
        seen[source] = true
        for key, value in pairs(source) do
            if type(key) == 'string' and key:sub(1, 1) ~= '_' and type(value) == 'function' then
                list[key] = list[key] or value
            end
        end
        local meta = getmetatable(source)
        if meta and type(meta.__index) == 'table' then
            collect(meta.__index, depth + 1)
        end
    end
    collect(table_, 0)
    return list
end

local function write(name, header, functions)
    local keys = {}
    for key in pairs(functions) do
        keys[#keys + 1] = key
    end
    table.sort(keys)
    local out = { '# ' .. name, '', header, '' }
    for _, key in ipairs(keys) do
        local signature, comment, where = describe(functions[key])
        out[#out + 1] = '## `' .. key .. '`'
        out[#out + 1] = ''
        out[#out + 1] = 'Source: ' .. where
        if signature then
            out[#out + 1] = ''
            out[#out + 1] = '    ' .. signature
        end
        out[#out + 1] = ''
        out[#out + 1] = (comment and comment ~= '') and comment or 'NO COMMENT'
        out[#out + 1] = ''
    end
    local file = assert(io.open(OUT .. '/' .. name .. '.md', 'w'))
    file:write(table.concat(out, '\n'))
    file:close()
    return #keys
end

function Modules.run()
    os.execute('mkdir -p ' .. OUT)
    local total = 0
    for _, name in ipairs(ENGINE) do
        local ok, module = pcall(require, name)
        if ok and type(module) == 'table' then
            total = total + write(name:gsub('^source%.', ''), 'Engine module `' .. name .. '`.', functionsOf(module))
        else
            print('Skipped ' .. name .. ': ' .. tostring(module):sub(1, 80))
        end
    end
    local names = {}
    for key, value in pairs(katsa) do
        if type(value) == 'table' and key:sub(1, 1) ~= '_' then
            names[#names + 1] = key
        end
    end
    table.sort(names)
    total = total + write('katsa', 'The `katsa` table itself.', functionsOf(katsa))
    for _, key in ipairs(names) do
        total = total + write('katsa.' .. key, 'Low-level API `katsa.' .. key .. '`.', functionsOf(katsa[key]))
    end
    print('API inventory: ' .. total .. ' functions')
end

return Modules
