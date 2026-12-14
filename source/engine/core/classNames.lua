-- Globals declared by the modules themselves: a module under `scripts/` that returns a table with
-- `className = 'Inventory'` becomes the global `Inventory`, loaded on first use (no `require`).
--
-- Two scopes use the same index: the project's `scripts/` (every scene sees it, installed on `_G`)
-- and a scene's own `scripts/` (visible to that scene's modules only, see scenes/package). The
-- files are scanned as text once, never executed; a module loads when its global is first read.
local Globals = require('./globals')

local ClassNames = {}

local FOLDER = 'scripts'

-- The two ways a module declares its name, in a line that is not a comment: a field on its own
-- line, one indent deep, or a one-line table at the start of a line (`local module = { className =
-- 'Inventory' }`, `return { className = ... }`). A call such as `find({ className = 'Mesh3D' })` is
-- not a declaration.
local FIELD = '^    className%s*=%s*([\'"])(.-)%1'
local INLINE_LOCAL = '^local%s+[%w_]+%s*=%s*{%s*className%s*=%s*([\'"])(.-)%1'
local INLINE_RETURN = '^return%s*{%s*className%s*=%s*([\'"])(.-)%1'

local previousMeta
local installed

-- The name a source text declares, or nil.
function ClassNames.parse(text)
    for line in text:gmatch('[^\n]+') do
        if not line:match('^%s*%-%-') then
            local _, name = line:match(FIELD)
            if not name then
                _, name = line:match(INLINE_LOCAL)
            end
            if not name then
                _, name = line:match(INLINE_RETURN)
            end
            if name then
                return name
            end
        end
    end
end

local function modulePath(path)
    return (path:gsub('%.lua$', ''):gsub('/init$', ''):gsub('/', '.'))
end

local function collect(directory, base, files)
    local FS = katsa.filesystem
    for _, name in ipairs(FS.getDirectoryItems(base .. directory)) do
        local relative = directory .. '/' .. name
        if FS.getInfo(base .. relative, 'directory') then
            collect(relative, base, files)
        elseif name:match('%.lua$') then
            files[#files + 1] = relative
        end
    end
end

local function declare(index, name, relative, base, taken)
    local where = base .. relative
    if not name:match('^[A-Z][%w]*$') then
        error(('className %q in %s must be PascalCase (letters and digits)'):format(name, where), 0)
    end
    local reserved = Globals.list()[name] ~= nil or rawget(_G, name) ~= nil
    if reserved then
        error(('className %q in %s is already a global'):format(name, where), 0)
    end
    local other = index[name] or taken and taken[name]
    if other then
        error(('className %q is declared twice: %s and %s'):format(name, other.path, where), 0)
    end
    -- `module` is relative to the scope's folder (a scene's package:require), `rooted` from the
    -- virtual root (`require`).
    index[name] = {
        name = name,
        path = where,
        module = modulePath(relative:sub(2)),
        rooted = modulePath(where),
    }
end

-- Scans `<base>/scripts` (`base` is a folder with no trailing slash, '' for the virtual root) and
-- returns { [className] = entry } where entry = { name, path, module }. `taken` is the index of
-- an outer scope whose names this one must not reuse.
function ClassNames.scan(base, taken)
    base = base and base ~= '' and (base .. '/') or ''
    local FS = katsa.filesystem
    local index = {}
    if not FS.getInfo(base .. FOLDER, 'directory') then
        return index
    end
    local files = {}
    collect(FOLDER, base, files)
    for _, relative in ipairs(files) do
        local text = FS.read(base .. relative)
        local name = text and ClassNames.parse(text)
        if name then
            declare(index, name, '/' .. relative, base, taken)
        end
    end
    return index
end

-- The module of an entry, loaded once by `load(entry)` (a `require` of its scope with entry.module
-- or entry.rooted). The module must return a table whose `className` is the name it was found
-- under.
function ClassNames.resolve(entry, load)
    if entry.value ~= nil then
        return entry.value
    end
    if entry.loading then
        error('Circular className dependency on ' .. entry.name .. ' (' .. entry.path .. ')', 0)
    end
    entry.loading = true
    local ok, value = pcall(load, entry)
    entry.loading = nil
    if not ok then
        error(value, 0)
    end
    if type(value) ~= 'table' or value.className ~= entry.name then
        error(('%s must return a table with className = %q'):format(entry.path, entry.name), 0)
    end
    entry.value = value
    return value
end

-- Loads every module of an index so errors hidden by lazy loading show up (tests, `--check`).
-- `load` is the same function `resolve` takes.
function ClassNames.loadAll(index, load)
    local names = {}
    for name in pairs(index) do
        names[#names + 1] = name
    end
    table.sort(names)
    for _, name in ipairs(names) do
        ClassNames.resolve(index[name], load)
    end
    return #names
end

-- The loader of the project scope.
function ClassNames.requireRooted(entry)
    return require(entry.rooted)
end

-- Makes the project's classes globals: a missing global that names one loads its module. Reads of
-- existing globals never reach the metamethod, so nothing slows down. `base` is the project folder
-- (the virtual root by default).
function ClassNames.installProject(base)
    if installed then
        ClassNames.uninstall()
    end
    local index = ClassNames.scan(base or '')
    previousMeta = getmetatable(_G)
    local fallback = previousMeta and previousMeta.__index
    local meta = {}
    for field, value in pairs(previousMeta or {}) do
        meta[field] = value
    end
    meta.__index = function(env, key)
        local entry = index[key]
        if entry then
            -- A service answers for itself: it may be off, or not created yet (scenes/runtime/services).
            if entry.access then
                return entry.access(entry)
            end
            local value = ClassNames.resolve(entry, ClassNames.requireRooted)
            rawset(env, key, value)
            return value
        end
        if type(fallback) == 'function' then
            return fallback(env, key)
        end
        return fallback and fallback[key]
    end
    setmetatable(_G, meta)
    installed = { index = index, meta = meta }
    return index
end

-- The index of the installed project scope (empty before `installProject`).
function ClassNames.project()
    return installed and installed.index or {}
end

-- Removes the project scope and the globals it created (tests, project reloads).
function ClassNames.uninstall()
    if not installed then
        return
    end
    for name in pairs(installed.index) do
        rawset(_G, name, nil)
    end
    if getmetatable(_G) == installed.meta then
        setmetatable(_G, previousMeta)
    end
    installed, previousMeta = nil, nil
end

return ClassNames
