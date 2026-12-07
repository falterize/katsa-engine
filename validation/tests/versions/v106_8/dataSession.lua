local Tests = {}
Tests.__index = Tests

function Tests.new(manager)
    return setmetatable({ manager = manager }, Tests)
end

function Tests:update() end

function Tests:draw()
    if self.done then
        return
    end
    self.done = true
    local phase = os.getenv('KATSA_DATA_SESSION_PHASE')
    local data = self.manager.data:scope('validation-session-v1068', {
        version = phase == 'read' and 2 or 1,
        migrations = {
            [1] = function(value)
                value.upgraded = true
                return value
            end,
        },
    })
    if phase == 'write' then
        assert(data:delete('profile'))
        assert(data:write('profile', { marker = 1068, score = 17 }))
        assert(data:write('payload.bin', 'persistent\0bytes', { format = 'binary' }))
    else
        assert(phase == 'read', 'Select write/read data session phase')
        local profile, metadata = data:read('profile')
        assert(
            profile and profile.marker == 1068 and profile.score == 17 and profile.upgraded,
            'Persistent progress did not survive process/source replacement'
        )
        assert(metadata.migrated and metadata.version == 2, 'Updated schema migration did not run')
        assert(
            data:read('payload.bin', { format = 'binary' }) == 'persistent\0bytes',
            'Persistent binary file changed'
        )
        assert(data:delete('profile'))
        assert(data:delete('payload.bin', { format = 'binary' }))
    end
    print('PASSED DATA SESSION ' .. phase .. ' ' .. data:directory())
    katsa.event.quit()
end

return Tests
