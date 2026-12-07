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

return ReferenceApi
