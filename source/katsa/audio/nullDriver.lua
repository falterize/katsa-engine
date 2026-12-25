-- Silent driver: keeps Source state only. Used on servers, in tests and when no audio device
-- exists. Queues swallow their samples and report no clock; there is nothing to capture.
local Driver = { name = 'null', effectsSupported = true, maxSourceEffects = 4 }

local function noop() end
for _, name in ipairs({
    'createVoice',
    'createQueue',
    'destroyVoice',
    'play',
    'stop',
    'pause',
    'seek',
    'update',
    'queue',
    'clearQueue',
    'feed',
    'updateListener',
    'updateGlobal',
    'defineEffect',
    'removeEffect',
    'setCaptureVolume',
    'closeCapture',
}) do
    Driver[name] = noop
end

function Driver.isPlaying()
    return false
end

function Driver.pending()
    return 0
end

-- No clock: queue users fall back to their own (see Queue:getPlayedSeconds).
function Driver.played()
    return nil
end

function Driver.openCapture()
    return nil, 'no audio output (silent driver)'
end

return Driver
