-- Client side of input: sends the local player's inputs and the state of owned entities.
local Codec = require('../wire.codec')
local Channels = require('../wire.channels')
local P = require('../wire.protocol')
local Registry = require('../rpc.registry')
local send = require('./send')

local REDUNDANT_INPUTS = 3

local Input = {}

local function sendInputs(self)
    local first = math.max(self.inputSeq - REDUNDANT_INPUTS + 1, 1)
    local writer = Codec.writer()
    writer:u8(P.INPUT)
    writer:u8(self.inputSeq - first + 1)
    for seq = first, self.inputSeq do
        writer:u32(seq)
        writer:value(self.pending[seq])
    end
    send(self, writer, Channels.state())
end

function Input.inputTick(self)
    local input = self.inputProvider()
    self.inputSeq = self.inputSeq + 1
    self.pending[self.inputSeq] = input
    sendInputs(self)
    for _, entity in pairs(self.entities) do
        local definition = entity.definition
        if entity.local_ and definition.simulate and not definition.clientAuthoritative then
            definition.simulate(entity.object, input, self.tickDelta)
        end
    end
    -- Bound memory if the server stops acknowledging.
    self.pending[self.inputSeq - 120] = nil
end

function Input.sendOwnedState(self)
    local writer, count, body = Codec.writer(), 0, Codec.writer()
    for id, entity in pairs(self.entities) do
        if entity.local_ and entity.definition.clientAuthoritative then
            body:u32(id)
            Registry.writeState(
                entity.definition,
                body,
                Registry.capture(entity.definition, entity.object)
            )
            count = count + 1
        end
    end
    if count > 0 then
        writer:u8(P.CLIENT_STATE)
        writer:u16(count)
        self.link:send(writer:finish() .. body:finish(), Channels.state())
    end
end

-- Moves the delay toward what the measured jitter needs: up quickly (a starved entity freezes),
-- down slowly (so a quiet moment does not cause the next stall).

return Input
