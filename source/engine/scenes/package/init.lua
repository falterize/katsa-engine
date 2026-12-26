local Paths = require('source.engine.scenes.package.paths')
local Archive = require('source.engine.scenes.package.archive')
local Layout = require('source.engine.scenes.package.layout')
local ClassNames = require('source.engine.core.classNames')
local Describe = require('../../core.util.describe')

local Relative = require('source.katsa.core.native.relativeRequire')

local Package = {}
Package.__index = Package
local mounts = {}

local function rootAt(path)
    return katsa.filesystem.getInfo(path .. '/main.lua', 'file')
end

local function sceneRoot(mount)
    if rootAt(mount) then
        return mount
    end
    local found
    for _, name in ipairs(katsa.filesystem.getDirectoryItems(mount)) do
        local path = mount .. '/' .. name
        if katsa.filesystem.getInfo(path, 'directory') and rootAt(path) then
            assert(not found, 'Archive contains multiple scene roots; choose one package per scene')
            found = path
        end
    end
    return assert(found, 'Scene requires main.lua at its root or one enclosing folder')
end

local function mountArchive(source)
    local data = Archive.read(source)
    assert(
        data and data.typeOf and data:typeOf('FileData'),
        'Scene source must be a directory, archive path or FileData'
    )
    local hash = katsa.data.encode('hex', katsa.data.hash('sha256', data))
    local entry = mounts[hash]
    if not entry then
        local mount = '_scenePackages/' .. hash
        -- PhysicsFS keys memory mounts by archive name, not by mountpoint. Two
        -- external files named scene.zip must remain independent during a switch.
        local extension = data:getFilename():match('%.([%w]+)$') or 'zip'
        local archiveName = 'katsa-scene-' .. hash .. '.' .. extension
        local ok, message = katsa.filesystem.mount(data, archiveName, mount, true)
        if not ok then
            error(
                'Cannot mount scene archive; use ZIP/.katsa or a format supported by this katsa build: '
                    .. tostring(message)
            )
        end
        local valid, root = pcall(sceneRoot, mount)
        if not valid then
            katsa.filesystem.unmount(data)
            error(root, 0)
        end
        entry = { data = data, root = root, references = 0, hash = hash }
        mounts[hash] = entry
    end
    entry.references = entry.references + 1
    return entry
end

-- A real folder outside the game source (`katsa <folder>`) is mounted once and used from there.
local function mountFolder(source)
    -- A path that climbs out of the virtual tree is a real one; getInfo rejects it.
    local inside, virtual =
        pcall(katsa.filesystem.getInfo, type(source) == 'string' and source, 'directory')
    if type(source) ~= 'string' or inside and virtual then
        return source
    end
    local kind = require('source.katsa.core.native.nativeLib').stat(source)
    if kind ~= 'directory' then
        local _, virtualFile = pcall(katsa.filesystem.getInfo, source, 'file')
        if not (kind or virtualFile) then
            error('Cannot find the scene: ' .. source)
        end
        return source
    end
    -- The mount name is the path with other characters as `_`; two folders that differ only in
    -- such characters (`a-b`, `a_b`) get a numbered name instead of sharing one mount.
    local base = '_sceneFolders/' .. source:gsub('[^%w]', '_')
    local mount, index = base, 1
    while mounts[mount] and mounts[mount] ~= source do
        index = index + 1
        mount = base .. '_' .. index
    end
    if not mounts[mount] then
        assert(katsa.filesystem.mount(source, mount, true))
        mounts[mount] = source
    end
    return sceneRoot(mount)
end

function Package.open(source)
    source = mountFolder(source)
    local directory = type(source) == 'string' and katsa.filesystem.getInfo(source, 'directory')
    local archive = not directory and mountArchive(source)
    local root = directory and Paths.normalize(source) or archive.root
    local self = setmetatable(
        { root = root, archive = archive, modules = {}, classes = {}, references = 1 },
        Package
    )
    local ok, message = pcall(function()
        if not (rootAt(root)) then
            error('Scene requires main.lua: ' .. root)
        end
        -- conf.lua is optional: a scene (or prefab) without settings has none.
        self.settings = katsa.filesystem.getInfo(root .. '/conf.lua', 'file')
                and self:require('conf')
            or {}
        if not (type(self.settings) == 'table') then
            error('Scene conf.lua must return a table, got ' .. Describe.value(self.settings))
        end
        -- menu-settings.lua holds what only launchers and menus read (id, title, tags ...).
        self.menu = self:loadMenu()
        self.id = self.menu.id or Paths.basename(root)
        assert(
            type(self.id) == 'string' and self.id:match('^[%w_-]+$'),
            'Scene id in menu-settings.lua must be a non-empty stable name'
        )
        Layout.validate(root, self.settings)
        -- The scene's own scripts/ classes; a name the project already uses is an error.
        self.classes = ClassNames.scan(root, ClassNames.project())
        -- `version` is the engine version the scene was made for; a mismatch is reported, not fatal.
        local status, note =
            require('source.engine.core.version').check(self.settings.version, 'Scene ' .. self.id)
        self.compatibility = { status = status, message = note, declared = self.settings.version }
        self.paths = { scene = root .. '/assets', shared = 'assets', package = self }
    end)
    if not ok then
        self:release()
        error(message, 0)
    end
    return self
end

-- Reads the optional menu-settings.lua next to conf.lua; an empty table when it is absent.
function Package:loadMenu()
    local path = self.root .. '/menu-settings.lua'
    if not katsa.filesystem.getInfo(path, 'file') then
        return {}
    end
    local chunk, message = katsa.filesystem.load(path)
    if not chunk then
        error(message)
    end
    setfenv(chunk, {})
    local value = chunk()
    if not (type(value) == 'table') then
        error('menu-settings.lua must return a table, got ' .. Describe.value(value))
    end
    return value
end

function Package:require(name)
    assert(self.references > 0, 'Scene package is released')
    -- `scripts/ui/menu` is `scripts.ui.menu`: a slash works wherever a dot does.
    name = type(name) == 'string' and name:gsub('/', '.') or name
    assert(
        type(name) == 'string' and name:match('^[%w_]+[%.%w_]*$') and not name:find('..', 1, true),
        'Use a dotted scene module name'
    )
    local cached = self.modules[name]
    if not (cached ~= false) then
        error('Circular scene module dependency: ' .. name)
    end
    if cached ~= nil then
        return cached
    end
    -- `a.b` is a/b.lua, or the folder module a/b/init.lua when no such file exists. A folder
    -- module can be split into sibling modules and load them with require('scene.a.b.part').
    local path = self.root .. '/' .. name:gsub('%.', '/') .. '.lua'
    if not katsa.filesystem.getInfo(path, 'file') then
        local folder = self.root .. '/' .. name:gsub('%.', '/') .. '/init.lua'
        if katsa.filesystem.getInfo(folder, 'file') then
            path = folder
        end
    end
    local chunk, message = katsa.filesystem.load(path)
    if not chunk then
        error(message)
    end
    self.modules[name] = false
    if not self.environment then
        local import = require
        self.environment = setmetatable({
            require = function(module)
                if type(module) == 'string' and not Relative.isRelative(module) then
                    module = module:gsub('/', '.')
                end
                -- './part' and '../part' are relative to the calling file inside the scene.
                if Relative.isRelative(module) then
                    local path = Relative.callerPath(2)
                    local prefix = self.root .. '/'
                    if not (path:sub(1, #prefix) == prefix) then
                        error('Relative require outside the scene, got ' .. Describe.value(prefix))
                    end
                    return self:require(Relative.resolve(module, path:sub(#prefix + 1)))
                end
                if module:sub(1, 6) == 'scene.' then
                    return self:require(module:sub(7))
                end
                return import(module)
            end,
        }, {
            -- A scene class loads on its first read; everything else is a plain global (project
            -- classes load through the metatable of _G).
            __index = function(_, key)
                local entry = self.classes[key]
                if entry then
                    if entry.access then
                        return entry.access(entry)
                    end
                    local value = self:loadClass(entry)
                    rawset(self.environment, key, value)
                    return value
                end
                return _G[key]
            end,
        })
    end
    setfenv(chunk, self.environment)
    local ok, value = pcall(chunk)
    if not ok then
        self.modules[name] = nil
        error(path .. ': ' .. tostring(value), 0)
    end
    self.modules[name] = value == nil and true or value
    return self.modules[name]
end

-- The module of one scene class (see core/classNames), loaded once.
function Package:loadClass(entry)
    return ClassNames.resolve(entry, function(found)
        return self:require(found.module)
    end)
end

-- Loads every class of this scene so an error hidden by lazy loading shows up (smoke tests).
function Package:loadClasses()
    return ClassNames.loadAll(self.classes, function(found)
        return self:require(found.module)
    end)
end

function Package:registerNodes(world, names)
    for _, name in ipairs(names) do
        local definition = self:require('nodes.' .. name)
        if definition.register then
            definition.register(world)
        else
            world:registerNodeType(name, definition)
        end
    end
end

function Package:retain()
    assert(self.references > 0, 'Scene package is released')
    self.references = self.references + 1
end

function Package:release()
    if self.references == 0 then
        return
    end
    self.references = self.references - 1
    if self.references == 0 then
        self.modules = {}
        local archive = self.archive
        if archive then
            archive.references = archive.references - 1
            if archive.references == 0 then
                assert(katsa.filesystem.unmount(archive.data), 'Could not unmount scene archive')
                mounts[archive.hash] = nil
            end
        end
    end
end

return Package
