local Objects = require('../util.objects')
local Array = require('../../math.array')
local Paths = require('../../scenes.package.paths')
local ipairs = require('../../math.array').ipairs
local pairs = require('../../math.array').pairs
local Describe = require('../../core.util.describe')
-- Reference-counted immutable assets shared by explicit scene scopes.
local missingImage = 'assets/textures/engine/fallback/missing.png'
-- The plain-fill texture every object without an image is tinted through; it has no file, the
-- engine creates it (a manifest or scene entry named `white` still takes precedence).
local whiteImage = 'builtin:white'
local Resources = {}
Resources.__index = Resources

-- While a scene loads (`hold`), an asset whose last lease ends is kept idle instead of freed, so
-- the next prefab or node that asks for it gets the same copy: a scene that builds three prefabs
-- around one model imports it once. `settle` frees what nobody took again.
local holds = 0
local idleStores = setmetatable({}, { __mode = 'k' })

function Resources.hold()
    holds = holds + 1
end

function Resources.settle()
    holds = math.max(0, holds - 1)
    if holds > 0 then
        return
    end
    for store in pairs(idleStores) do
        idleStores[store] = nil
        local idle = store.idle
        store.idle = nil
        for _, entry in pairs(idle or {}) do
            entry.owner:release()
        end
    end
end

function Resources.new(manifest, store, paths)
    store = store or { entries = {} }
    store.imageErrors = store.imageErrors or {}
    if paths and paths.package then
        paths.package:retain()
    end
    return setmetatable({
        manifest = manifest or {},
        store = store,
        owned = {},
        leases = {},
        images = {},
        imageVariants = {},
        imageErrors = store.imageErrors,
        paths = paths,
        canonicalPaths = {},
        imageLookups = {},
    }, Resources)
end

function Resources:scope(manifest, paths)
    self.store.imageErrors = self.imageErrors
    return Resources.new(manifest or self.manifest, self.store, paths or self.paths)
end

function Resources:own(value)
    self.owned[#self.owned + 1] = value
    return value
end

function Resources:canonical(path)
    local entry = self.manifest[path]
    path = entry and entry.path or path
    if path == whiteImage then
        return path
    end
    local cached = self.canonicalPaths[path]
    if cached then
        return cached
    end
    local resolved = Paths.resolve(path, self.paths)
    self.canonicalPaths[path] = resolved
    return resolved
end

function Resources:cached(kind, key, loader)
    assert(not self.released, 'Resource scope is released')
    local id = kind .. ':' .. key
    local entry = self.store.entries[id]
    local idle = self.store.idle
    if not entry and idle and idle[id] then
        entry, idle[id] = idle[id], nil
        self.store.entries[id] = entry
    end
    if not entry then
        local owner = Resources.new(self.manifest, self.store, self.paths)
        local started = katsa.loadNote and katsa.timer.getTime()
        local ok, value = pcall(loader, owner)
        if started then
            -- Nested loads (a model's textures) count in their own kind and in this one.
            katsa.loadNote(kind, (katsa.timer.getTime() - started) * 1000, key)
        end
        if not ok then
            owner:release()
            if self.store.journal then
                self.store.journal:record('Resources', value, nil, kind .. ':' .. key)
            end
            error(kind .. ' resource ' .. key .. ': ' .. tostring(value), 0)
        end
        entry = { value = value, owner = owner, references = 0 }
        self.store.entries[id] = entry
    end
    if not self.leases[id] then
        entry.references = entry.references + 1
        self.leases[id] = true
    end
    return entry.value
end

-- Loads a model file as data, without building nodes: `model.parts`, `model.nodes`, clips. Each
-- call returns an own copy of the shared import. To put a model into a world use
-- `world3D:loadModel(path, settings)`.
function Resources:loadModel(path)
    return require('source.engine.import.models').load(path, self)
end

function Resources:releaseAsset(kind, key)
    local id = kind .. ':' .. key
    if not self.leases[id] then
        return
    end
    self.leases[id] = nil
    local entry = self.store.entries[id]
    entry.references = entry.references - 1
    if entry.references == 0 then
        self.store.entries[id] = nil
        if holds > 0 then
            self.store.idle = self.store.idle or {}
            self.store.idle[id] = entry
            idleStores[self.store] = true
        else
            entry.owner:release()
        end
    end
end

function Resources:loadImage(source, label)
    if source == nil or source == '' then
        source = missingImage
    end
    label = label or tostring(source)
    local pixels, encoded
    if type(source) == 'string' then
        local read, data = pcall(katsa.filesystem.newFileData, source)
        if read then
            encoded = data
        end
    end
    if type(source) == 'string' or source.typeOf and not source:typeOf('ImageData') then
        local decoded, data = pcall(katsa.image.newImageData, encoded or source)
        if decoded then
            pixels = data
        end
    elseif source.typeOf and source:typeOf('ImageData') then
        pixels = source
    end
    local ok, value = pcall(katsa.graphics.newImage, pixels or source, { mipmaps = true })
    if not ok then
        self.imageErrors[label] = tostring(value)
        if self.store.journal then
            self.store.journal:record(
                'Resources',
                'Image fallback: ' .. label .. ': ' .. tostring(value),
                nil,
                label
            )
        end
        local fallback, image = pcall(katsa.graphics.newImage, missingImage)
        if fallback then
            value = image
        else
            -- The diagnostic texture must also survive a missing fallback file.
            local data = katsa.image.newImageData(16, 16)
            data:mapPixel(function(x, y)
                local cell = (math.floor(x / 4) + math.floor(y / 4)) % 2
                return cell * 0.7, 0, cell * 0.9, 1
            end)
            value = katsa.graphics.newImage(data)
            data:release()
        end
    else
        self.imageErrors[label] = nil
    end
    if ok and pixels then
        local opacitySource = encoded
        if not opacitySource and Objects.isObject(source) and source:typeOf('FileData') then
            opacitySource = source
        end
        require('source.engine.graphics.materials.opacity').register(value, pixels, opacitySource)
    end
    if encoded then
        encoded:release()
    end
    if pixels and pixels ~= source then
        pixels:release()
    end
    return self:own(value)
end

-- Names an image of this scene: `resources:define('stone', { path = 'shared://x.png', filter =
-- 'nearest' })` (or just the path). Later `colorMap = 'stone'` and `resources:image('stone')` find it.
function Resources:define(name, entry)
    if not (type(name) == 'string' and name ~= '') then
        error('Resource name must be a non-empty string, got ' .. Describe.value(name))
    end
    self.manifest[name] = type(entry) == 'string' and { path = entry } or entry
    return self
end

function Resources:image(name)
    return self:imageVariant(name, nil)
end

-- Loads (or finds in the store) one texture of an image file with its sampler settings and
-- remembers it under `lookupKey`. Kept out of `imageVariant`, which runs for every mesh in every
-- frame: LuaJIT does not compile a function that defines a closure on any of its return paths.
local function loadImageVariant(self, name, lookupKey, authored, filter, pixel, wrap, suffix)
    local path = self:canonical(authored)
    local image = self:cached('image', path .. '|' .. filter .. suffix, function(owner)
        local value
        if path == whiteImage then
            local data = katsa.image.newImageData(1, 1)
            data:mapPixel(function()
                return 1, 1, 1, 1
            end)
            value = owner:loadImage(data, path)
            data:release()
        else
            value = owner:loadImage(path, path)
        end
        local anisotropy = math.min(8, katsa.graphics.getSystemLimits().textureanisotropy or 1)
        local sampler = (path == missingImage or owner.imageErrors[path]) and 'nearest' or filter
        if path == whiteImage then
            sampler = 'nearest'
        end
        value:setFilter(sampler, sampler, sampler == 'linear' and anisotropy or 1)
        if sampler == 'linear' and value:getMipmapCount() > 1 then
            value:setMipmapFilter('linear')
        elseif sampler == 'nearest' then
            value:setMipmapFilter()
        end
        value:setWrap(wrap, wrap)
        return value
    end)
    if wrap == 'repeat' then
        local cache = pixel and self.imageVariants or self.images
        cache[name] = image
    end
    local lookup = self.imageLookups[lookupKey] or {}
    self.imageLookups[lookupKey] = lookup
    lookup.path, lookup.filter, lookup.image = authored, filter, image
    lookup.id = 'image:' .. path .. '|' .. filter .. suffix
    return image
end

-- `wrap` is 'repeat' (default) or 'clamp'. A clamped image is a texture of its own, so the
-- shared repeating copy that other users sample is never changed.
function Resources:imageVariant(name, pixel, wrap)
    wrap = wrap or 'repeat'
    local suffix = wrap == 'repeat' and '' or '|' .. wrap
    local lookupKey = name == nil and '' or name .. suffix
    if name == nil or name == '' then
        name = missingImage
    end
    local entry = self.manifest[name]
    local authored = entry and entry.path or name
    if name == 'white' and not entry then
        authored = whiteImage
    end
    local filter = pixel == nil and (entry and entry.filter or 'linear')
        or (pixel and 'nearest' or 'linear')
    local lookup = self.imageLookups[lookupKey]
    if
        lookup
        and lookup.path == authored
        and lookup.filter == filter
        and self.leases[lookup.id]
    then
        return lookup.image
    end
    return loadImageVariant(self, name, lookupKey, authored, filter, pixel, wrap, suffix)
end

-- Hot reload: replaces the pixels of every loaded copy of an image file (one per sampler filter).
-- `path` is the file path as the store keys it. Returns how many textures changed, or false when
-- the file now has another size and the textures must be created again.
function Resources:reloadImage(path)
    local prefix = 'image:' .. path .. '|'
    local data
    local count = 0
    for id, entry in pairs(self.store.entries) do
        if id:sub(1, #prefix) == prefix then
            data = data or katsa.image.newImageData(path)
            local image = entry.value
            local w, h = image:getDimensions()
            if data:getWidth() ~= w or data:getHeight() ~= h or data:getFormat() ~= 'rgba8' then
                return false
            end
            image:replacePixels(data)
            count = count + 1
        end
    end
    return count
end

function Resources:isMissingImage(name)
    if name == nil or name == '' or name == missingImage then
        return true
    end
    local entry = self.manifest[name]
    return self.imageErrors[self:canonical(entry and entry.path or name)] ~= nil
end

function Resources:preload(items)
    local result = {}
    for i, item in ipairs(items) do
        if not (Array.is(item)) then
            error('Preload requires typed entries, got ' .. Describe.value(item))
        end
        if item.kind == 'image' then
            result[i] = self:imageVariant(item.path, item.pixel)
        elseif item.kind == 'model' or item.kind == 'animation' then
            result[i] = require('source.engine.import.models').load(item.path, self)
        elseif item.kind == 'sound' then
            local path = self:canonical(item.path)
            result[i] = self:cached('sound', path .. '|flat', function(owner)
                if not (katsa.filesystem.getInfo(path)) then
                    error('Missing sound: ' .. path)
                end
                return { owner:own(katsa.audio.newSource(path, 'static')) }
            end)
        else
            error('Unknown preload kind: ' .. tostring(item.kind))
        end
    end
    return result
end

function Resources:releaseOwned(value)
    for i, item in ipairs(self.owned) do
        if item == value then
            item:release()
            table.remove(self.owned, i)
            return
        end
    end
end

function Resources:release()
    if self.released then
        return
    end
    self.released = true
    local firstError
    local ids = {}
    for id in pairs(self.leases) do
        ids[#ids + 1] = id
    end
    for _, id in ipairs(ids) do
        local kind, key = id:match('^([^:]+):(.*)$')
        local ok, err = pcall(self.releaseAsset, self, kind, key)
        if not ok then
            firstError = firstError or err
        end
    end
    for i = #self.owned, 1, -1 do
        local item = self.owned[i]
        local ok, err = pcall(item.release, item)
        if not ok then
            firstError = firstError or err
        end
    end
    self.owned, self.images, self.imageVariants = {}, {}, {}
    self.canonicalPaths = {}
    self.imageLookups = {}
    if self.paths and self.paths.package then
        local ok, err = pcall(self.paths.package.release, self.paths.package)
        if not ok then
            firstError = firstError or err
        end
    end
    if firstError then
        error(firstError, 0)
    end
end

return Resources
