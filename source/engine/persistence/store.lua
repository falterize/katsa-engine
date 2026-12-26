local Json = require('vendor.json')
local Paths = require('./paths')
local FileIO = require('./fileIO')
local Describe = require('../core.util.describe')

local Store = {}
Store.__index = Store

local function copy(value)
    return Json.decode(Json.encode(value))
end

local function defaults(data, fallback)
    for key, value in pairs(fallback) do
        if data[key] == nil then
            data[key] = copy(value)
        elseif type(data[key]) == 'table' and type(value) == 'table' then
            defaults(data[key], value)
        end
    end
    return data
end

local function checksum(payload)
    return katsa.data.encode('hex', katsa.data.hash('sha256', payload))
end

function Store.new(namespace, options)
    options = options or {}
    local version = options.version or 1
    if not (type(version) == 'number' and version >= 1 and version % 1 == 0) then
        error(
            'Save option `version` must be a whole number from 1, got ' .. Describe.value(version)
        )
    end
    return setmetatable({
        root = 'saves/' .. Paths.namespace(namespace),
        version = version,
        defaults = copy(options.defaults or {}),
        migrations = options.migrations or {},
        fs = options.filesystem or katsa.filesystem,
        maxBytes = options.maxBytes or 8 * 1024 * 1024,
    }, Store)
end

function Store:paths(slot, exact)
    local name = Paths.relative(slot or 'progress')
    local stem = self.root .. '/' .. name
    if exact or name:match('[^/]+$'):find('.', 1, true) then
        return stem, stem .. '.bak', true
    end
    return stem .. '.a.json', stem .. '.b.json'
end

function Store:decode(path)
    local fs = self.fs
    local info = fs.getInfo(path)
    if not info then
        return nil, 'missing'
    end
    local ok, record = pcall(function()
        if not (info.type == 'file') then
            error(('%s is a %s, not a file'):format(path, tostring(info.type)))
        end
        if not (info.size <= self.maxBytes) then
            error(
                ('%s has %d bytes, over the limit of %d (maxBytes)'):format(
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
        local envelope = Json.decode(text)
        if not (envelope.format == 1) then
            error(
                ('%s: unknown save envelope format %s (expected 1)'):format(
                    path,
                    Describe.value(envelope.format)
                )
            )
        end
        if not (type(envelope.payload) == 'string') then
            error(path .. ': the save has no payload')
        end
        if not (checksum(envelope.payload) == envelope.checksum) then
            error(
                path
                    .. ': the checksum does not match the payload (the file is damaged or was edited)'
            )
        end
        local data = Json.decode(envelope.payload)
        if not (type(data.data) == 'table') then
            error(path .. ': the save data is ' .. Describe.value(data.data) .. ', not a table')
        end
        if not (type(data.version) == 'number' and data.version >= 1 and data.version % 1 == 0) then
            error(
                path
                    .. ': the save version is '
                    .. Describe.value(data.version)
                    .. ', not a whole number from 1'
            )
        end
        if
            not (
                type(data.generation) == 'number'
                and data.generation >= 1
                and data.generation % 1 == 0
            )
        then
            error(
                path
                    .. ': the save generation is '
                    .. Describe.value(data.generation)
                    .. ', not a whole number from 1'
            )
        end
        data.path = path
        return data
    end)
    if ok then
        return record
    end
    return nil, tostring(record)
end

function Store:latest(slot, exact)
    local a, b = self:paths(slot, exact)
    local first, firstError = self:decode(a)
    local second, secondError = self:decode(b)
    local record = first
    if second and (not record or second.generation > record.generation) then
        record = second
    end
    local damaged = firstError ~= nil and firstError ~= 'missing'
        or secondError ~= nil and secondError ~= 'missing'
    return record, damaged, a, b
end

function Store:read(slot, exact)
    local ok, data, metadata = pcall(function()
        local record, damaged, primary, backup = self:latest(slot, exact)
        if not record then
            if not not damaged then
                error(
                    ('Both copies of the save are damaged: %s (%s), %s (%s)'):format(
                        primary,
                        select(2, self:decode(primary)) or 'ok',
                        backup,
                        select(2, self:decode(backup)) or 'ok'
                    )
                )
            end
            return copy(self.defaults), { status = 'new', version = self.version, generation = 0 }
        end
        if not (record.version <= self.version) then
            error(
                ("%s has save version %d, newer than this game's version %d"):format(
                    record.path,
                    record.version,
                    self.version
                )
            )
        end
        local originalVersion = record.version
        local _, _, named = self:paths(slot, exact)
        while record.version < self.version do
            local from = record.version
            local migrate = assert(
                self.migrations[from],
                ('%s has save version %d: migrations[%d] is missing (it turns version %d into %d)'):format(
                    record.path,
                    from,
                    from,
                    from,
                    from + 1
                )
            )
            record.data = migrate(record.data)
            if not (type(record.data) == 'table') then
                error(
                    ('migrations[%d] must return the new data table, got %s'):format(
                        from,
                        Describe.value(record.data)
                    )
                )
            end
            record.version = record.version + 1
        end
        return defaults(record.data, self.defaults),
            {
                status = (damaged or named and record.path == backup) and 'recovered' or 'loaded',
                generation = record.generation,
                version = record.version,
                migrated = originalVersion ~= record.version,
            }
    end)
    if not ok then
        return nil, tostring(data)
    end
    return data, metadata
end

function Store:write(slot, data, exact)
    local ok, metadata = pcall(function()
        if not (type(data) == 'table') then
            error('Save data must be a table, got ' .. Describe.value(data))
        end
        local record, damaged, a, b = self:latest(slot, exact)
        if not (record or not damaged) then
            error(
                ('Refusing to overwrite damaged saves %s and %s; recover or remove them first'):format(
                    a,
                    b
                )
            )
        end
        if not (not record or record.version <= self.version) then
            error(
                ("Cannot overwrite %s: its save version %d is newer than this game's version %d"):format(
                    tostring(record and record.path),
                    record and record.version or 0,
                    self.version
                )
            )
        end
        local generation = record and record.generation + 1 or 1
        local payload =
            Json.encode({ version = self.version, generation = generation, data = data })
        local bytes = Json.encode({ format = 1, checksum = checksum(payload), payload = payload })
        if not (#bytes <= self.maxBytes) then
            error(
                ('The save "%s" has %d bytes, over the limit of %d (maxBytes)'):format(
                    tostring(slot or 'progress'),
                    #bytes,
                    self.maxBytes
                )
            )
        end
        local _, _, named = self:paths(slot, exact)
        if named then
            FileIO.publish(self.fs, a, bytes, function(temporary)
                local _, failure = self:decode(temporary)
                if not not failure then
                    error('The written save did not read back: ' .. tostring(failure))
                end
            end, record and record.path == b)
            return { generation = generation, version = self.version, path = a }
        end
        local target = record and record.path == a and b or a
        local temporary = target .. '.tmp'
        local fs = self.fs
        local created, directoryError = fs.createDirectory(target:match('^(.*)/'))
        if not created then
            error(
                ('Cannot create the save directory %s: %s'):format(
                    target:match('^(.*)/'),
                    tostring(directoryError)
                )
            )
        end
        FileIO.write(fs, temporary, bytes)
        local _, failure = self:decode(temporary)
        if not not failure then
            error('The written save did not read back: ' .. tostring(failure))
        end
        -- Publish only the inactive generation. The last committed file survives
        -- interruption during write, validation, removal or rename of its sibling.
        if fs.getInfo(target) then
            if not (fs.remove(target)) then
                error('Cannot replace the older save copy ' .. target)
            end
        end
        if not (FileIO.rename(fs, temporary, target)) then
            error(('Cannot rename %s to %s'):format(temporary, target))
        end
        return { generation = generation, version = self.version, path = target }
    end)
    return ok and true or nil, ok and metadata or tostring(metadata)
end

function Store:remove(slot, exact)
    local ok, failure = pcall(function()
        local a, b = self:paths(slot, exact)
        for _, path in ipairs({ a, b, a .. '.tmp', b .. '.tmp' }) do
            if self.fs.getInfo(path) then
                if not (self.fs.remove(path)) then
                    error('Cannot remove save: ' .. path)
                end
            end
        end
    end)
    return ok and true or nil, not ok and tostring(failure) or nil
end

return Store
