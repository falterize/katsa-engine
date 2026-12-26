local Objects = require('../core.util.objects')
local Paths = require('./paths')
local FileIO = require('./fileIO')
local Describe = require('../core.util.describe')

local Files = {}
Files.__index = Files

function Files.new(namespace, options)
    options = options or {}
    namespace = Paths.namespace(namespace)
    return setmetatable({
        root = 'saves/' .. namespace,
        fs = options.filesystem or katsa.filesystem,
        maxBytes = options.maxFileBytes or 64 * 1024 * 1024,
    }, Files)
end

function Files:path(relative)
    return self.root .. '/' .. Paths.relative(relative)
end

function Files:readPath(relative)
    relative = Paths.relative(relative)
    local path = self.root .. '/' .. relative
    if self.fs.getInfo(path, 'file') then
        return path, false
    end
    if self.fs.getInfo(path .. '.bak', 'file') then
        return path .. '.bak', true
    end
end

function Files:read(relative)
    local ok, bytes, metadata = pcall(function()
        local path, recovered = self:readPath(relative)
        if not path then
            error(('Data file %s/%s does not exist'):format(self.root, tostring(relative)))
        end
        local fs = self.fs
        local info = assert(fs.getInfo(path, 'file'), 'Data file vanished while reading: ' .. path)
        if not (self.maxBytes == 0 or info.size <= self.maxBytes) then
            error(
                ('Data file %s has %d bytes, over the read limit of %d (maxFileBytes)'):format(
                    path,
                    info.size,
                    self.maxBytes
                )
            )
        end
        local text, readError = fs.read(path)
        if not text then
            error(('Cannot read %s: %s'):format(path, tostring(readError)))
        end
        return text, { path = path, recovered = recovered, bytes = info.size }
    end)
    if not ok then
        return nil, tostring(bytes)
    end
    return bytes, metadata
end

function Files:write(relative, bytes)
    local ok, result = pcall(function()
        local path = self:path(relative)
        if type(bytes) ~= 'string' then
            if not (Objects.isObject(bytes) and bytes:typeOf('Data')) then
                error(
                    ('Data file %s: content must be a string or a Data object, got %s'):format(
                        path,
                        Describe.value(bytes)
                    )
                )
            end
            bytes = bytes:getString()
        end
        if not (self.maxBytes == 0 or #bytes <= self.maxBytes) then
            error(
                ('Data file %s: %d bytes is over the write limit of %d (maxFileBytes)'):format(
                    path,
                    #bytes,
                    self.maxBytes
                )
            )
        end
        FileIO.publish(self.fs, path, bytes)
        return { path = path, bytes = #bytes }
    end)
    return ok and true or nil, ok and result or tostring(result)
end

function Files:exists(relative)
    return self:readPath(relative) ~= nil
end

function Files:remove(relative)
    local ok, failure = pcall(function()
        relative = Paths.relative(relative)
        local path = self.root .. '/' .. relative
        for _, name in ipairs({ path, path .. '.bak', path .. '.tmp' }) do
            if self.fs.getInfo(name) then
                if not (self.fs.remove(name)) then
                    error('Cannot remove data file ' .. name)
                end
            end
        end
    end)
    return ok and true or nil, not ok and tostring(failure) or nil
end

function Files:list(directory, recursive)
    local ok, result = pcall(function()
        directory = Paths.relative(directory or '', true)
        local found, seen = {}, {}
        local function visit(root, relative)
            local path = root .. (relative == '' and '' or '/' .. relative)
            if not self.fs.getInfo(path, 'directory') then
                return
            end
            for _, name in ipairs(self.fs.getDirectoryItems(path)) do
                local item = relative == '' and name or relative .. '/' .. name
                if self.fs.getInfo(root .. '/' .. item, 'directory') then
                    if recursive then
                        visit(root, item)
                    end
                elseif not item:match('%.tmp$') then
                    item = item:gsub('%.bak$', '')
                    if not seen[item] then
                        found[#found + 1], seen[item] = item, true
                    end
                end
            end
        end
        visit(self.root, directory)
        table.sort(found)
        return found
    end)
    if not ok then
        return nil, tostring(result)
    end
    return result
end

function Files:open(relative, mode)
    local ok, file = pcall(function()
        mode = mode or 'r'
        if not (mode == 'r' or mode == 'w' or mode == 'a') then
            error('Use r, w or a file mode, got ' .. Describe.value(mode))
        end
        local path = self:path(relative)
        if mode == 'r' then
            path = assert(self:readPath(relative), 'Data file does not exist')
        else
            assert(self.fs.createDirectory(path:match('^(.*)/')))
            if mode == 'a' and not self.fs.getInfo(path, 'file') then
                local previous = self:readPath(relative)
                if previous then
                    -- Preserve old bytes when appending to a file recovered from its
                    -- backup. Copy in chunks so large streams stay bounded.
                    local temporary = path .. '.tmp'
                    FileIO.copy(self.fs, previous, temporary)
                    assert(FileIO.rename(self.fs, temporary, path), 'Cannot import append source')
                end
            end
        end
        local handle = assert(self.fs.newFile(path))
        assert(handle:open(mode))
        return handle
    end)
    if not ok then
        return nil, tostring(file)
    end
    return file
end

function Files:createDirectory(directory)
    local ok, failure = pcall(function()
        directory = Paths.relative(directory or '', true)
        assert(self.fs.createDirectory(self.root .. (directory == '' and '' or '/' .. directory)))
    end)
    return ok and true or nil, not ok and tostring(failure) or nil
end

function Files:listDirectories(directory)
    local ok, result = pcall(function()
        directory = Paths.relative(directory or '', true)
        local found, seen = {}, {}
        local path = self.root .. (directory == '' and '' or '/' .. directory)
        if self.fs.getInfo(path, 'directory') then
            for _, name in ipairs(self.fs.getDirectoryItems(path)) do
                if self.fs.getInfo(path .. '/' .. name, 'directory') and not seen[name] then
                    found[#found + 1], seen[name] = name, true
                end
            end
        end
        table.sort(found)
        return found
    end)
    if not ok then
        return nil, tostring(result)
    end
    return result
end

return Files
