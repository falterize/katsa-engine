-- Effect definitions and support queries.

local State = require('source.katsa.audio.state')
local Audio = State.Audio

-- Returns true when the audio driver supports effects such as reverb and echo.
function Audio.isEffectsSupported()
    return State.driver.effectsSupported and true or false
end

-- Returns how many effects one source can use at once (0 when effects are not supported).
function Audio.getMaxSourceEffects()
    return State.driver.maxSourceEffects or 0
end

-- Defines a named effect from a settings table, or removes it when settings is false. Sources and
-- sound groups refer to it by name.
function Audio.setEffect(name, settings)
    if settings == false then
        State.effects[name] = nil
        State.driver.removeEffect(name)
        return true
    end
    assert(type(settings) == 'table', 'Effect settings must be a table')
    State.effects[name] = settings
    State.driver.defineEffect(name, settings)
    return true
end

-- Returns the settings table an effect was defined with, or nil.
function Audio.getEffect(name)
    return State.effects[name]
end

-- Returns the sorted names of the effects defined with setEffect.
function Audio.getActiveEffects()
    local list = {}
    for name in pairs(State.effects) do
        list[#list + 1] = name
    end
    table.sort(list)
    return list
end

-- Returns how many sources are playing now (same as getActiveSourceCount).
function Audio.getSourceCount()
    return Audio.getActiveSourceCount()
end
