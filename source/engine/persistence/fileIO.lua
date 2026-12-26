local FileIO = {}

-- Every failure names the operation and the file (inside the save directory) it was done on.
local function must(ok, failure, action, path)
    if not ok then
        error(('Cannot %s "%s": %s'):format(action, tostring(path), tostring(failure)), 3)
    end
    return ok
end

function FileIO.rename(fs, source, target)
    if fs.rename then
        return fs.rename(source, target)
    end
    local directory = fs.getSaveDirectory() .. '/'
    return os.rename(directory .. source, directory .. target)
end

function FileIO.write(fs, path, bytes)
    local file = must(fs.newFile(path), 'the file system refused it', 'open for writing', path)
    local opened, openError = file:open('w')
    must(opened, openError, 'open for writing', path)
    local written, failure = pcall(function()
        local wrote, writeError = file:write(bytes)
        must(wrote, writeError, 'write', path)
        local flushed, flushError = file:flush()
        must(flushed, flushError, 'write', path)
    end)
    local closed, closeError = file:close()
    must(written, failure, 'write', path)
    must(closed, closeError, 'close', path)
end

function FileIO.publish(fs, path, bytes, verify, preserveBackup)
    local existing = fs.getInfo(path)
    must(
        not existing or existing.type == 'file',
        'it is a ' .. tostring(existing and existing.type),
        'save data to',
        path
    )
    local directory = path:match('^(.*)/')
    must(
        fs.createDirectory(directory),
        'the file system refused it',
        'create the directory',
        directory
    )
    local temporary, backup = path .. '.tmp', path .. '.bak'
    FileIO.write(fs, temporary, bytes)
    if verify then
        verify(temporary)
    end
    if existing then
        if preserveBackup then
            -- Recovery may have selected the backup because the primary is bad.
            -- Never rotate that damaged primary over the last verified record.
            must(fs.remove(path), 'the file system refused it', 'replace the damaged file', path)
        else
            if fs.getInfo(backup) then
                must(fs.remove(backup), 'the file system refused it', 'replace the backup', backup)
            end
            must(
                FileIO.rename(fs, path, backup),
                'the rename failed',
                'keep the previous file as',
                backup
            )
        end
    end
    local committed, failure = FileIO.rename(fs, temporary, path)
    if not committed then
        if fs.getInfo(backup) and not fs.getInfo(path) then
            FileIO.rename(fs, backup, path)
        end
        error(('Cannot commit data file "%s": %s'):format(path, tostring(failure)), 0)
    end
end

function FileIO.copy(fs, source, target)
    local input = must(fs.newFile(source), 'the file system refused it', 'open', source)
    local output = must(fs.newFile(target), 'the file system refused it', 'open', target)
    local opened, openError = input:open('r')
    must(opened, openError, 'open for reading', source)
    local ok, failure = pcall(function()
        local ready, readyError = output:open('w')
        must(ready, readyError, 'open for writing', target)
        while not input:isEOF() do
            local bytes, readError = input:read(65536)
            must(bytes, readError, 'read', source)
            local wrote, writeError = output:write(bytes)
            must(wrote, writeError, 'write', target)
        end
        local flushed, flushError = output:flush()
        must(flushed, flushError, 'write', target)
    end)
    input:close()
    local closed, closeError = output:close()
    must(ok, failure, 'copy ' .. source .. ' to', target)
    must(closed, closeError, 'close', target)
end

return FileIO
