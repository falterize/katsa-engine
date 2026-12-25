-- Network edge cases: values that do not fit their wire field are refused, a closed host is safe
-- to call, a peer that never says hello is dropped, request callbacks are forgotten once answered
-- and player ids wrap instead of overflowing u16.
local Net = require('source.engine.net')

local Module = {}

function Module.run(self)
    if not pcall(require, 'source.katsa.net') then
        return
    end
    katsa = katsa or require('source.katsa')

    local writer = Net.Codec.writer()
    self:check(
        not pcall(writer.u8, writer, 256) and not pcall(writer.u16, writer, 70000),
        'u8 and u16 refuse values that do not fit instead of cutting them'
    )
    self:check(
        not pcall(writer.string, writer, string.rep('x', 70000)),
        'A string longer than its u16 length is refused'
    )
    writer:angle(359.999)
    local angle = Net.Codec.reader(writer:finish()):angle()
    self:check(math.abs(angle) < 0.01, 'An angle just under 360 wraps to 0')
    self:check(
        not pcall(Net.Server.new, {}, { tickRate = 300 }),
        'A tick rate that does not fit its byte is an error'
    )

    local port = 47990 + math.floor(os.clock() * 1000 + os.time()) % 9
    local server = Net.Server.new({}, { port = port, maxPlayers = 2 })
    server:remote('echo'):onRequest(function(_, value)
        return value
    end)
    server:start()
    -- A raw transport peer that connects and never sends a hello.
    local silent = require('source.katsa.net').connect({ port = port })
    local client = Net.Client.new({}, { address = '127.0.0.1', port = port, name = 'Limits' })
    client:connect()
    local function run(frames)
        for _ = 1, frames do
            server:update(1 / 60)
            for _ in silent:poll() do
            end
            if client.host then
                client:update(1 / 60)
            end
        end
    end
    run(90)
    local waiting = next(server.greeting) ~= nil
    run(60 * 6)
    self:check(
        waiting and next(server.greeting) == nil and silent.server:getState() ~= 'connected',
        'A peer that sends no hello within 5 s is disconnected'
    )
    local answer
    client:remote('echo'):request(function(value)
        answer = value
    end, 42)
    run(30)
    self:check(
        answer == 42 and next(client.requests) == nil,
        'A request callback is forgotten once its answer arrived'
    )
    silent:close()
    self:check(
        pcall(function()
            silent:flush()
            silent:broadcast('x')
            return silent:getPeerCount(), silent.server:send('x'), silent.server:getState()
        end),
        'A closed host can still be called without crashing'
    )
    client:disconnect()
    server:stop()

    server.players, server.nextPlayerId = { [1] = true, [2] = true }, 65536
    local Receive = require('source.engine.net.server.receive')
    self:check(
        Receive.allocatePlayerId(server) == 3,
        'Player ids past 65535 wrap to the lowest free id'
    )
end

return Module
