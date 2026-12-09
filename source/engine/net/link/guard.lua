-- Keeps a receiver alive when a message goes wrong. The server and the client both read bytes from
-- the network, and both run game code (remote handlers, signals) while doing it.
--
-- Guard.receive runs the handler of one message. Two kinds of failure are told apart:
--   * a protocol error (truncated data, an over-nested value, an unknown tag) is the sender's
--     fault: it is logged as a warning and adds to the sender's fault score; the score falls with
--     time and reaching the limit asks the caller to drop the sender;
--   * any other error is a bug in game code: it is logged with its traceback and never counted.
local Codec = require('../wire.codec')

local Guard = {}

-- Faults add up to LIMIT and are forgiven at DECAY per second, so valid traffic cannot be
-- interleaved with bad packets forever and a rare glitch costs nothing.
Guard.LIMIT = 8
Guard.DECAY = 0.5

local function describe(problem)
    if Codec.isProtocolError(problem) then
        return problem
    end
    return debug.traceback(tostring(problem), 2)
end

-- `state` holds the sender's score (a table owned by the caller), `who` names it in the log and
-- `now` is the receiver's clock in seconds. Returns whether the handler succeeded and whether the
-- sender should be dropped.
function Guard.receive(state, who, now, handler, ...)
    local ok, problem = xpcall(handler, describe, ...)
    if ok then
        return true, false
    end
    if not Codec.isProtocolError(problem) then
        katsa.log.write(
            'error',
            ('A handler failed on a message from %s: %s'):format(who, tostring(problem)),
            'Net'
        )
        return false, false
    end
    local score = (state.faultScore or 0) - (now - (state.faultTime or now)) * Guard.DECAY
    state.faultScore, state.faultTime = math.max(0, score) + 1, now
    katsa.log.warn(
        ('Invalid network message from %s: %s'):format(who, tostring(problem)),
        'Net',
        false
    )
    return false, state.faultScore >= Guard.LIMIT
end

local function pack(...)
    return { ... }, select('#', ...)
end

-- Runs game code that a message depends on (a request handler, a state validator). Returns the
-- results, how many there are and whether it succeeded; a failure is logged with its traceback and
-- gives no results.
function Guard.call(handler, ...)
    local results, count = pack(xpcall(handler, debug.traceback, ...))
    if not results[1] then
        katsa.log.write('error', 'A network handler failed: ' .. tostring(results[2]), 'Net')
        return {}, 0, false
    end
    return { unpack(results, 2, count) }, count - 1, true
end

return Guard
