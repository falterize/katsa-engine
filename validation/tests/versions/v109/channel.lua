-- Message channels between programs: both ends in one process, through the save directory.
local Channel = require('source.katsa.process.channel')

local Module = {}

function Module.run(self)
    local host = Channel.open('probe-channel', 'host')
    local child = Channel.open('probe-channel', 'child')
    local got = {}
    child:on('load', function(path, options)
        got[#got + 1] = { path, options and options.level }
    end)
    host:on('ready', function(a, b)
        got.ready = { a, b }
    end)
    host:send('load', 'level1.xml', { level = 3 })
    host:send('load', 'level2.xml')
    self:check(
        child:poll() == 2
            and got[1][1] == 'level1.xml'
            and got[1][2] == 3
            and got[2][1] == 'level2.xml',
        'Messages arrive in order with their values'
    )
    self:check(child:poll() == 0, 'A message is delivered once')
    child:send('ready', true, nil)
    host:poll()
    self:check(
        got.ready and got.ready[1] == true and got.ready[2] == nil,
        'The other direction works and keeps nil arguments'
    )
    Channel.pollAll(1)
    self:check(
        not pcall(host.send, host, 'bad', function() end),
        'Values that cannot be sent are refused'
    )
    child:close()
    host:close()
    self:check(
        not katsa.filesystem.getInfo('ipc/probe-channel.host')
            and not katsa.filesystem.getInfo('ipc/probe-channel.child'),
        'Closing removes the channel files'
    )
    self:check(not pcall(Channel.open, 'bad name', 'host'), 'A channel name is a plain word')
end

return Module
