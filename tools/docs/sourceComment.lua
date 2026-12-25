-- The signature line and the comment block written directly above a Lua function. The comment is
-- the single source of the function's documentation (inventory and reference pages read it).
local SourceComment = {}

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

-- Returns signature, comment (lines joined with '\n', '' when none), 'file:line'. A native
-- function returns nil, nil and its description.
function SourceComment.describe(value)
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
    return signature,
        table.concat(comment, '\n'),
        ('%s:%d'):format(info.short_src, info.linedefined)
end

return SourceComment
