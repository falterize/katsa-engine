-- Shared audio state: the public module table, the source class and the active driver.
local State = {
    Audio = {},
    Methods = {},
    listener = {
        position = { 0, 0, 0 },
        orientation = { 0, 0, -1, 0, 1, 0 },
        velocity = { 0, 0, 0 },
        volume = 1,
    },
    effects = {},
    driver = require('source.katsa.audio.nullDriver'),
    sources = setmetatable({}, { __mode = 'k' }),
    -- Playing sources are held here so a sound played and dropped (`newSource(...):play()`) is not
    -- collected, and its voice freed, before it ends.
    playing = {},
}
State.Methods.__index = State.Methods

-- The first Source opens the OpenAL output unless a driver was chosen already; without a device
-- (servers, CI) or with KATSA_AUDIO=null the silent driver stays.
function State.ensureDriver()
    if State.driverChosen then
        return
    end
    State.driverChosen = true
    if os.getenv('KATSA_AUDIO') == 'null' then
        return
    end
    local ok, driver = pcall(function()
        return require('source.katsa.audio.openal').open()
    end)
    if ok and driver then
        State.driver = driver
        driver.updateListener(State.listener)
        driver.updateGlobal(State)
    end
end

-- The Source-style fields the driver reads (State.driver.update), with fresh tables on every call.
-- `fields` adds or overrides entries; a Source and a live queue both start from this.
function State.newVoiceFields(fields)
    local voice = {
        _looping = false,
        _volume = 1,
        _pitch = 1,
        _position = { 0, 0, 0 },
        _velocity = { 0, 0, 0 },
        _direction = { 0, 0, 0 },
        _cone = { 6.2831855, 6.2831855, 0 },
        _relative = false,
        _rolloff = 1,
        _refDistance = 1,
        _maxDistance = 3.4028235e38,
        _airAbsorption = 0,
        _minVolume = 0,
        _maxVolume = 1,
        _effects = {},
    }
    for key, value in pairs(fields) do
        voice[key] = value
    end
    return voice
end

return State
