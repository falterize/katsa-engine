-- docs/reference/api lists every public function of `katsa.*`. Each row is looked up in the live
-- runtime, and every public function of a documented module must have a row.
local ReferenceApi = {}

local DOCS = 'docs/reference/api'

local function lines(path)
    local list = {}
    local file = io.open(path, 'r')
    if not file then
        return list
    end
    for line in file:lines() do
        list[#list + 1] = line
    end
    file:close()
    return list
end

-- Resolves 'katsa.graphics.draw' to the function value, or nil.
local function lookup(path)
    local value = katsa
    for part in path:gsub('^katsa%.?', ''):gmatch('[^.]+') do
        if type(value) ~= 'table' then
            return nil
        end
        value = value[part]
    end
    return value
end

-- Every `katsa.module.name(` row of a page: { 'katsa.module.name', ... } in file order.
function ReferenceApi.rows(page)
    local rows = {}
    for _, line in ipairs(lines(DOCS .. '/' .. page)) do
        local name = line:match('^| `(katsa[%w_.]*)[%(`]')
        if name then
            rows[#rows + 1] = name
        end
    end
    return rows
end

-- The names a page documents that the runtime does not have, and the public functions of the
-- module that the page does not list. `module` is the dotted table name ('katsa.window').
function ReferenceApi.compare(page, module)
    local documented, missing, stale = {}, {}, {}
    for _, name in ipairs(ReferenceApi.rows(page)) do
        documented[name] = true
        if type(lookup(name)) ~= 'function' then
            stale[#stale + 1] = name
        end
    end
    local table_ = lookup(module)
    if type(table_) == 'table' then
        for key, value in pairs(table_) do
            local full = module .. '.' .. key
            if type(value) == 'function' and key:sub(1, 1) ~= '_' and not documented[full] then
                missing[#missing + 1] = full
            end
        end
    end
    table.sort(missing)
    table.sort(stale)
    return stale, missing
end

-- Every row of a page reads `| `katsa.module.name(args)` | description |`; the description is the
-- comment above the function in the source. Returns the functions whose row differs (or that have
-- no comment); with `write` the pages are rewritten from the comments instead.
-- Callbacks the game defines itself (katsa.update, katsa.keypressed ...) are closures of the host
-- with no comment of their own; their rows are written by hand.
local HAND_WRITTEN = {
    'draw',
    'load',
    'update',
    'run',
    'resize',
    'visible',
    'focus',
    'errorhandler',
    'filedropped',
    'keypressed',
    'keyreleased',
    'textinput',
    'mousemoved',
    'mousepressed',
    'mousereleased',
    'wheelmoved',
    'touchmoved',
    'touchpressed',
    'touchreleased',
    'gamepadadded',
    'gamepadaxis',
    'gamepadpressed',
    'gamepadreleased',
    'gamepadremoved',
}
local handWritten = {}
for _, name in ipairs(HAND_WRITTEN) do
    handWritten['katsa.' .. name] = true
end

function ReferenceApi.syncDescriptions(write)
    local SourceComment = require('tools.docs.sourceComment')
    local problems = {}
    local listing = io.popen('ls ' .. DOCS)
    for page in listing:lines() do
        if page:match('%.md$') and page ~= 'README.md' then
            local path, out, changed = DOCS .. '/' .. page, {}, false
            for _, line in ipairs(lines(path)) do
                local head, name, text = line:match('^(| `(katsa[%w_.]*)[^`]*` | )(.*) |$')
                local value = name and lookup(name)
                if type(value) == 'function' then
                    local _, comment = SourceComment.describe(value)
                    comment = comment and comment:gsub('%s*\n%s*', ' '):gsub('|', '/') or ''
                    if comment == '' then
                        if not handWritten[name] then
                            problems[#problems + 1] = name .. ' (no comment)'
                        end
                    elseif comment ~= text then
                        problems[#problems + 1] = name
                        line, changed = head .. comment .. ' |', true
                    end
                end
                out[#out + 1] = line
            end
            if write and changed then
                local file = assert(io.open(path, 'w'))
                file:write(table.concat(out, '\n'), '\n')
                file:close()
            end
        end
    end
    listing:close()
    return problems
end

return ReferenceApi
