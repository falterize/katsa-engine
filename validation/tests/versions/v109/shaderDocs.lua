-- The shader section of the manual stays true to the engine:
--   * every ```glsl block that is a whole shader (starts with shader_type, includes nothing)
--     compiles into its engine template;
--   * the Russian pages carry exactly the code blocks of the English ones;
--   * every built-in variable and render mode of composer/builtins.lua is documented in
--     03-built-ins.md (both languages) and 02-language.md.
local Programs = require('source.engine.graphics.shaders.programs')
local Builtins = require('source.engine.graphics.shaders.composer.builtins')

local Module = {}

local EN, RU = 'docs/manual/shaders/', 'docs/translations/ru/manual/shaders/'
local templates = {
    spatial = { 'assets/shaders/engine/world.glsl' },
    canvas_item = { 'assets/shaders/engine/canvas/item.glsl' },
    sky = { 'assets/shaders/engine/skyShader.glsl', { fragment = true } },
    fog = { 'assets/shaders/engine/post/volumetricFog.glsl', { fragment = true } },
}

local function pages(root)
    local list = {}
    local handle = io.popen('ls ' .. root .. '*.md')
    for path in handle:lines() do
        list[#list + 1] = path
    end
    handle:close()
    return list
end

local function read(path)
    local file = assert(io.open(path, 'rb'))
    local text = file:read('*a')
    file:close()
    return text
end

-- { { line, language, code }, ... } of the fenced code blocks of a page.
local function blocks(path)
    local list, current = {}, nil
    local number = 0
    for line in io.lines(path) do
        number = number + 1
        local language = line:match('^```(%w*)%s*$')
        if not current and language and language ~= '' then
            current = { line = number, language = language, lines = {} }
        elseif current and line:match('^```%s*$') then
            current.code = table.concat(current.lines, '\n')
            list[#list + 1] = current
            current = nil
        elseif current then
            current.lines[#current.lines + 1] = line
        end
    end
    return list
end

-- Compiles one documented shader; returns nil or the error.
local function compile(code, label)
    local kind = code:match('^%s*shader_type%s+([%w_]+)')
    local template = templates[kind]
    if not template then
        return label .. ': unknown shader_type ' .. tostring(kind)
    end
    local ok, message = pcall(function()
        local parsed = Programs.parseText(code, label, kind)
        local shader = Programs.compile(
            template[1],
            { kind = kind, shaders = { parsed }, entries = template[2] }
        )
        shader:release()
    end)
    return not ok and tostring(message) or nil
end

local function examples(self)
    local failures, total = {}, 0
    for _, path in ipairs(pages(EN)) do
        for _, block in ipairs(blocks(path)) do
            if
                block.language == 'glsl'
                and block.code:match('^%s*shader_type')
                and not block.code:find('#include', 1, true)
            then
                total = total + 1
                local failure = compile(block.code, path .. ':' .. block.line)
                if failure then
                    failures[#failures + 1] = failure
                end
            end
        end
    end
    self:check(
        #failures == 0 and total >= 20,
        ('Every whole shader of the shader manual compiles (%d): %s'):format(
            total,
            table.concat(failures, '; ')
        )
    )
end

local function translation(self)
    local differences = {}
    for _, path in ipairs(pages(EN)) do
        local name = path:match('[^/]+$')
        local english, russian = blocks(path), blocks(RU .. name)
        if #english ~= #russian then
            differences[#differences + 1] = ('%s: %d code blocks, Russian %d'):format(
                name,
                #english,
                #russian
            )
        else
            for i, block in ipairs(english) do
                if block.code ~= russian[i].code then
                    differences[#differences + 1] = ('%s: block at line %d differs from the Russian line %d'):format(
                        name,
                        block.line,
                        russian[i].line
                    )
                end
            end
        end
    end
    self:check(
        #differences == 0,
        'The Russian shader pages carry the code of the English ones: '
            .. table.concat(differences, '; ')
    )
end

local function builtins(self)
    local missing = {}
    local pagesToCheck = { EN .. '03-built-ins.md', RU .. '03-built-ins.md' }
    for _, path in ipairs(pagesToCheck) do
        local text = read(path)
        for kind, stages in pairs(Builtins.types) do
            for stage, params in pairs(stages) do
                for _, param in ipairs(params) do
                    if not text:find('| `' .. param.name .. '` |', 1, true) then
                        missing[#missing + 1] = ('%s: %s %s() %s'):format(
                            path,
                            kind,
                            stage,
                            param.name
                        )
                    end
                end
            end
        end
    end
    for _, path in ipairs({ EN .. '02-language.md', RU .. '02-language.md' }) do
        local text = read(path)
        for _, modes in pairs(Builtins.modes) do
            for mode in pairs(modes) do
                if not text:find('| `' .. mode .. '` |', 1, true) then
                    missing[#missing + 1] = path .. ': render_mode ' .. mode
                end
            end
        end
    end
    self:check(
        #missing == 0,
        'Every built-in and render mode is documented: ' .. table.concat(missing, '; ')
    )
end

function Module.run(self)
    examples(self)
    translation(self)
    builtins(self)
end

return Module
