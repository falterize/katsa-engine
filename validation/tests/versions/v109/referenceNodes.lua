-- docs/reference/nodes describes every node class: its properties with their ranges. The pages
-- are read back and compared with the registered classes, plugin classes included.
local Fields = require('source.engine.editor.inspectors.schemaFields')
local Policy = require('source.engine.nodes.core.classPolicy')

local ReferenceNodes = {}

local DOCS = 'docs/reference/nodes'

local function sortedKeys(set)
    local list = {}
    for key in pairs(set) do
        list[#list + 1] = key
    end
    table.sort(list)
    return list
end

-- { Class = { properties = { name = true }, ranges = { name = 'a…b' } } } of every page.
function ReferenceNodes.parse()
    local classes = {}
    local listing = io.popen('ls ' .. DOCS)
    for page in listing:lines() do
        if page:match('%.md$') and page ~= 'README.md' then
            local current
            for line in io.lines(DOCS .. '/' .. page) do
                local name = line:match('^### (%w+)$')
                if name then
                    current = { properties = {}, ranges = {} }
                    classes[name] = current
                elseif current then
                    local key, range = line:match('^| `([%w_]+)` | [^|]+ | .- | ([^|]*) | ')
                    if key then
                        current.properties[key] = true
                        current.ranges[key] = range
                    end
                end
            end
        end
    end
    listing:close()
    return classes
end

local function descriptorOf(class, key)
    while class do
        local descriptor = (rawget(class, 'propertySchema') or {})[key]
        if descriptor then
            return descriptor
        end
        class = class.base
    end
end

-- Problems as text lines. `lookup(name)` returns the class table of a registered class.
function ReferenceNodes.compare(lookup)
    local problems = {}
    local parsed = ReferenceNodes.parse()
    for _, name in ipairs(sortedKeys(parsed)) do
        local documented = parsed[name]
        local class = lookup(name)
        if not class then
            problems[#problems + 1] = name .. ': documented, not registered'
        else
            -- A class lists its own properties; the inherited ones are on its base class pages.
            local inherited, code = {}, {}
            local level, own = class, true
            while level do
                local page = parsed[level.name]
                for key in pairs(page and page.properties or {}) do
                    inherited[key] = true
                end
                for _, key in ipairs(Fields.groups[level.name] or {}) do
                    code[key] = true
                end
                for key in pairs(rawget(level, 'propertySchema') or {}) do
                    code[key] = true
                end
                level, own = level.base, false
            end
            for key in pairs(Policy.omitted(class)) do
                code[key] = nil
            end
            for _, key in ipairs(sortedKeys(code)) do
                if not inherited[key] then
                    problems[#problems + 1] = name .. '.' .. key .. ': in code, not documented'
                end
            end
            for _, key in ipairs(sortedKeys(documented.properties)) do
                if not code[key] then
                    problems[#problems + 1] = name .. '.' .. key .. ': documented, not in code'
                end
                local low, high = documented.ranges[key]:match('^(%-?[%d%.]+)…(%-?[%d%.]+)$')
                local descriptor = low and descriptorOf(class, key)
                if
                    descriptor
                    and (descriptor.min ~= tonumber(low) or descriptor.max ~= tonumber(high))
                then
                    problems[#problems + 1] = name .. '.' .. key .. ': range differs from the code'
                end
            end
        end
    end
    return problems
end

-- Method bullets read `- `Class:method(args)` — description`; the description is the comment above
-- the method in the source. Returns the methods whose bullet differs or that have no comment.
function ReferenceNodes.syncMethods(lookup, write)
    local SourceComment = require('tools.docs.sourceComment')
    local problems = {}
    local listing = io.popen('ls ' .. DOCS)
    for page in listing:lines() do
        if page:match('%.md$') and page ~= 'README.md' then
            local path, lines, changed = DOCS .. '/' .. page, {}, false
            for line in io.lines(path) do
                local class, method, call, text = line:match('^%- `(%w+)[:.](%w+)([^`]*)`(.*)$')
                local owner = class and lookup(class)
                local value = owner and owner[method]
                if type(value) == 'function' then
                    local _, comment = SourceComment.describe(value)
                    comment = comment and comment:gsub('%s*\n%s*', ' ') or ''
                    if comment == '' then
                        problems[#problems + 1] = class .. ':' .. method .. ' (no comment)'
                    elseif text ~= ' — ' .. comment then
                        problems[#problems + 1] = class .. ':' .. method
                        line = ('- `%s:%s%s` — %s'):format(class, method, call, comment)
                        changed = true
                    end
                end
                lines[#lines + 1] = line
            end
            if write and changed then
                local file = assert(io.open(path, 'w'))
                file:write(table.concat(lines, '\n'), '\n')
                file:close()
            end
        end
    end
    listing:close()
    return problems
end

-- The Description column comes from the editor hints, the single source of property text. Returns
-- the rows whose text differs; with `write` the pages are rewritten from the hints instead.
function ReferenceNodes.syncDescriptions(lookup, write)
    local Hints = require('source.engine.editor.hints')
    local problems = {}
    local listing = io.popen('ls ' .. DOCS)
    for page in listing:lines() do
        if page:match('%.md$') and page ~= 'README.md' then
            local path, lines, current, changed = DOCS .. '/' .. page, {}, nil, false
            for line in io.lines(path) do
                local name = line:match('^### (%w+)$')
                current = name and lookup(name) or (name == nil and current or nil)
                local head, key, text = line:match('^(| `([%w_]+)` | [^|]+ | .- | [^|]* | )(.*) |$')
                if key and current then
                    local descriptor = descriptorOf(current, key) or {}
                    local hint = Hints.get({ _class = current }, key, descriptor.hint)
                    local body, suffix = text:match('^(.-)( %*Shown when.*%*)$')
                    body, suffix = body or text, suffix or ''
                    if hint and body ~= hint then
                        problems[#problems + 1] = current.name .. '.' .. key
                        line, changed = head .. hint .. suffix .. ' |', true
                    end
                end
                lines[#lines + 1] = line
            end
            if write and changed then
                local file = assert(io.open(path, 'w'))
                file:write(table.concat(lines, '\n'), '\n')
                file:close()
            end
        end
    end
    listing:close()
    return problems
end

return ReferenceNodes
