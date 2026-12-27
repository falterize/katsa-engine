-- docs/reference/nodes describes every node class: its properties with their ranges. The pages
-- are read back and compared with the registered classes, plugin classes included. The class
-- declarations (nodes/core/properties.lua) are the source of each row's type, range and options;
-- the plugins' propertyHints of its description. The default column is written by hand.
local Properties = require('source.engine.nodes.core.properties')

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
            local level = class
            while level do
                local page = parsed[level.name]
                for key in pairs(page and page.properties or {}) do
                    inherited[key] = true
                end
                level = level.base
            end
            for _, key in ipairs(Properties.list(class)) do
                code[key] = true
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

local function number(value)
    return ('%.10g'):format(value)
end

-- The Range / options cell of a descriptor; nil when the class gives none it can print (a list
-- made at run time keeps the page's text).
local function rangeText(descriptor)
    local options = descriptor.options
    if type(options) == 'table' then
        local names = {}
        for index, name in ipairs(options) do
            names[index] = '`' .. tostring(name) .. '`'
        end
        return table.concat(names, ', ')
    elseif type(options) == 'function' then
        return nil
    elseif descriptor.min or descriptor.max then
        return (descriptor.min and number(descriptor.min) or '')
            .. '…'
            .. (descriptor.max and number(descriptor.max) or '')
    end
    return '—'
end

-- The Type, Range / options and Description columns come from the class declarations and the
-- plugins' hints. Returns the rows that differ; with `write` the pages are rewritten instead.
function ReferenceNodes.syncDescriptions(lookup, write)
    local Hints = require('source.engine.editor.inspectors.hints')
    local problems = {}
    local listing = io.popen('ls ' .. DOCS)
    for page in listing:lines() do
        if page:match('%.md$') and page ~= 'README.md' then
            local path, lines, current, changed = DOCS .. '/' .. page, {}, nil, false
            for line in io.lines(path) do
                local name = line:match('^### (%w+)$')
                current = name and lookup(name) or (name == nil and current or nil)
                local key, kind, default, range, text =
                    line:match('^| `([%w_]+)` | ([^|]+) | (.-) | ([^|]*) | (.*) |$')
                local descriptor = key and current and Properties.descriptor(current, key)
                if descriptor then
                    local hint = Hints.get({ _class = current }, key, descriptor.hint)
                    local body, suffix = text:match('^(.-)( %*Shown when.*%*)$')
                    body, suffix = body or text, suffix or ''
                    local wanted = ('| `%s` | %s | %s | %s | %s%s |'):format(
                        key,
                        descriptor.type or kind,
                        default,
                        rangeText(descriptor) or range,
                        hint or body,
                        suffix
                    )
                    if wanted ~= line then
                        problems[#problems + 1] = current.name .. '.' .. key
                        line, changed = wanted, true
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
