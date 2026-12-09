-- A malformed message or a failing handler must not stop the server; a player that keeps
-- sending broken messages is disconnected.
local Net = require('source.engine.net')
local P = require('source.engine.net.wire.protocol')

local Module = {}

local function nested(depth)
    local value = { 1 }
    for _ = 2, depth do
        value = { value }
    end
    return value
end

function Module.run(self)
    if not pcall(require, 'source.katsa.net') then
        return
    end
    katsa = katsa or require('source.katsa')

    local deep = Net.Codec.writer()
    deep:value(nested(40))
    local reader = Net.Codec.reader(deep:finish())
    self:check(not pcall(reader.value, reader), 'A value nested beyond the limit is refused')
    local shallow = Net.Codec.writer()
    shallow:value(nested(20))
    reader = Net.Codec.reader(shallow:finish())
    self:check(pcall(reader.value, reader), 'A value within the nesting limit still decodes')

    local port = 47900 + math.floor(os.clock() * 1000 + os.time()) % 90
    local server = Net.Server.new({}, { port = port, maxPlayers = 2 })
    local handled = 0
    server:remote('boom'):onServer(function()
        error('handler bug')
    end)
    server:remote('count'):onServer(function()
        handled = handled + 1
    end)
    server:start()
    local client = Net.Client.new({}, { address = '127.0.0.1', port = port, name = 'Fault' })
    client:connect()
    local function run(frames)
        for _ = 1, frames do
            server:update(1 / 60)
            if client.host then
                client:update(1 / 60)
            end
        end
    end
    run(90)
    self:check(client:isConnected(), 'The fault test client connects')

    local function send(build)
        local writer = Net.Codec.writer()
        build(writer)
        client.link:send(writer:finish(), P.RELIABLE)
        run(8)
    end
    local function truncated()
        send(function(writer)
            writer:u8(P.REMOTE)
        end)
    end
    local function good()
        client:remote('count'):fireServer()
        run(8)
    end

    client:remote('boom'):fireServer()
    run(8)
    good()
    self:check(
        server:getPlayerCount() == 1 and handled == 1,
        'A remote handler that raises is logged and the server keeps serving'
    )

    truncated()
    send(function(writer)
        writer:u8(P.REMOTE)
        writer:string('count')
        writer:u8(1)
        writer:value(nested(40))
    end)
    good()
    self:check(
        server:getPlayerCount() == 1 and handled == 2,
        'Truncated and too deeply nested messages are dropped without stopping the server'
    )

    for _ = 1, 5 do
        truncated()
    end
    -- Faults are forgiven over time: 20 s later five more are still below the limit.
    run(1200)
    for _ = 1, 5 do
        truncated()
    end
    good()
    self:check(
        server:getPlayerCount() == 1 and handled == 3,
        'Invalid messages that are spread out over time do not disconnect a player'
    )

    -- Valid traffic (inputs, pings) flows between these, yet the faults add up.
    local reason
    client.disconnected:connect(function(text)
        reason = text
    end)
    for _ = 1, 12 do
        truncated()
    end
    -- The disconnect handshake needs real time, not only frames.
    local deadline = os.clock() + 3
    while (server:getPlayerCount() > 0 or client:isConnected()) and os.clock() < deadline do
        run(1)
    end
    self:check(
        server:getPlayerCount() == 0
            and not client:isConnected()
            and reason == 'Too many invalid messages',
        'A player that keeps sending invalid messages is disconnected with a reason'
    )
    client:disconnect()

    -- The same protection on the client: the server is the sender here.
    local second = Net.Client.new({}, { address = '127.0.0.1', port = port, name = 'Listener' })
    local heard = 0
    second:remote('boom'):onClient(function()
        error('client handler bug')
    end)
    second:remote('hear'):onClient(function()
        heard = heard + 1
    end)
    server:remote('boom')
    server:remote('hear')
    second:connect()
    local function runBoth(frames)
        for _ = 1, frames do
            server:update(1 / 60)
            if second.host then
                second:update(1 / 60)
            end
        end
    end
    runBoth(90)
    local player = next(server.players) and select(2, next(server.players))
    self:check(second:isConnected() and player ~= nil, 'The second client connects')
    local function sendBad()
        player.link:send(string.char(P.SPAWN), P.RELIABLE)
        runBoth(8)
    end
    server:remote('boom'):fireAll()
    runBoth(8)
    server:remote('hear'):fireAll()
    runBoth(8)
    self:check(
        second:isConnected() and heard == 1,
        'A client handler that raises is logged and the client keeps running'
    )
    -- A bug in game code is not the sender's fault: it is never counted against the server.
    for _ = 1, 12 do
        server:remote('boom'):fireAll()
        runBoth(2)
    end
    sendBad()
    server:remote('hear'):fireAll()
    runBoth(8)
    self:check(
        second:isConnected() and heard == 2,
        'A truncated message from the server is dropped and the client keeps running'
    )
    local clientReason
    second.disconnected:connect(function(text)
        clientReason = text
    end)
    for _ = 1, 12 do
        sendBad()
    end
    self:check(
        not second:isConnected() and clientReason == 'Too many invalid messages from the server',
        'A client leaves a server that keeps sending invalid messages'
    )
    second:disconnect()
    server:stop()
end

return Module
