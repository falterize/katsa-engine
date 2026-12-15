-- Every ```lua block of the guides and the reference must at least compile. A block that is a
-- fragment on purpose starts with a `-- fragment` line and is skipped. A block that starts with
-- `-- example` is also run: `world` is a World3D and `ui` a World2D inside it, both empty, with
-- physics, and the block must finish without an error. It leaves the world to the next block only
-- through `world`, so every example starts from scratch.
local Module = {}

local ROOTS = { 'docs/guides', 'docs/reference', 'docs/manual' }

local function files()
    local list = {}
    for _, root in ipairs(ROOTS) do
        local handle = io.popen('find ' .. root .. " -name '*.md' | sort")
        for path in handle:lines() do
            list[#list + 1] = path
        end
        handle:close()
    end
    return list
end

-- { { path, line, code }, ... } of the lua blocks of a file.
function Module.blocks(path)
    local blocks, current, start = {}, nil, nil
    local number = 0
    for line in io.lines(path) do
        number = number + 1
        if not current and line:match('^```lua%s*$') then
            current, start = {}, number
        elseif current and line:match('^```%s*$') then
            blocks[#blocks + 1] = { path = path, line = start, code = table.concat(current, '\n') }
            current = nil
        elseif current then
            current[#current + 1] = line
        end
    end
    return blocks
end

local function newWorld()
    local Resources = require('source.engine.core.resources')
    local World3D = require('source.engine.world.world')
    local world = World3D.new(
        Resources.new(require('validation.tests.fixtures.manifest')),
        require('source.engine.graphics.lighting.defaults').create()
    )
    world:createPhysics({})
    local ui = world:create('World2D', { name = 'UI' })
    ui:createPhysics({})
    return world, ui
end

-- Runs one example block; returns nil or the error text.
local function runExample(block)
    local world, ui = newWorld()
    local env = setmetatable({ world = world, ui = ui }, { __index = _G })
    local chunk = loadstring(block.code, '=' .. block.path .. ':' .. block.line)
    setfenv(chunk, env)
    local ok, message = pcall(chunk)
    return not ok and tostring(message) or nil
end

local function exists(path)
    local handle = io.open(path, 'rb')
    if handle then
        handle:close()
        return true
    end
    return false
end

-- Resolves 'folder/a/../b.md' to a path without dot segments.
local function normalise(path)
    local parts = {}
    for part in path:gmatch('[^/]+') do
        if part == '..' then
            parts[#parts] = nil
        elseif part ~= '.' then
            parts[#parts + 1] = part
        end
    end
    return table.concat(parts, '/')
end

-- Relative links of the English pages to a Markdown page that does not exist, as
-- 'page -> target' strings. Anchors, web links and links to other file kinds are not checked.
function Module.brokenLinks()
    local broken = {}
    local handle = io.popen("find docs -name '*.md' -not -path 'docs/translations/*' | sort")
    for path in handle:lines() do
        local folder = path:match('^(.*)/[^/]+$')
        local text = io.open(path, 'rb'):read('*a')
        for target in text:gmatch('%]%(([^)#%s]+%.md)[^)]*%)') do
            if not target:match('^%a+:') and target:sub(1, 1) ~= '/' then
                if not exists(normalise(folder .. '/' .. target)) then
                    broken[#broken + 1] = path .. ' -> ' .. target
                end
            end
        end
    end
    handle:close()
    return broken
end

function Module.run(self)
    local broken = Module.brokenLinks()
    self:check(
        #broken == 0,
        'Every relative link of the English docs resolves: '
            .. table.concat(broken, '; ', 1, math.min(#broken, 10))
    )
    local failures, total, ran = {}, 0, 0
    for _, path in ipairs(files()) do
        for _, block in ipairs(Module.blocks(path)) do
            if not block.code:match('^%s*%-%- fragment') then
                total = total + 1
                local name = '=' .. path .. ':' .. block.line
                local chunk, message = loadstring(block.code, name)
                -- A bare table is a valid example of a value.
                chunk = chunk or loadstring('return ' .. block.code, name)
                if not chunk then
                    failures[#failures + 1] = message
                elseif block.code:match('^%s*%-%- example') then
                    local failure = runExample(block)
                    ran = ran + 1
                    if failure then
                        failures[#failures + 1] = failure
                    end
                end
            end
        end
    end
    self:check(
        #failures == 0,
        ('Every Lua block of the docs compiles and every example runs (%d blocks, %d run): %s'):format(
            total,
            ran,
            table.concat(failures, '; ', 1, math.min(#failures, 60))
        )
    )
end

return Module
