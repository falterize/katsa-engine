-- EFX (OpenAL Soft) for the driver: effects live in auxiliary slots that a source feeds through
-- its auxiliary sends; filters attach to the dry path. Slots, effects and filters are objects of
-- one context, so every output (openal/output.lua) keeps its own; this module only fills them.
local ffi = require('ffi')
local Api = require('./api')

local Efx = {}

local EFX = {
    EFFECT_TYPE = 0x8001,
    SLOT_EFFECT = 0x0001,
    SLOT_GAIN = 0x0002,
    DIRECT_FILTER = 0x20005,
    SEND_FILTER = 0x20006,
    FILTER_TYPE = 0x8001,
    LOWPASS = 1,
    HIGHPASS = 2,
    BANDPASS = 3,
}
Efx.MAX_SENDS = 0x20003

local TYPES = { reverb = 0x0001, chorus = 0x0002, distortion = 0x0003, echo = 0x0004 }
local FILTERS = { lowpass = EFX.LOWPASS, highpass = EFX.HIGHPASS, bandpass = EFX.BANDPASS }
local WAVEFORMS = { sine = 0, triangle = 1 }

-- [type] = { key, AL parameter, minimum, maximum } for each tunable float of an effect.
local PARAMETERS = {
    reverb = {
        { 'density', 0x0001, 0, 1 },
        { 'diffusion', 0x0002, 0, 1 },
        { 'gain', 0x0003, 0, 1 },
        { 'gainhf', 0x0004, 0, 1 },
        { 'decaytime', 0x0005, 0.1, 20 },
        { 'decayhfratio', 0x0006, 0.1, 2 },
        { 'reflectionsgain', 0x0007, 0, 3.16 },
        { 'reflectionsdelay', 0x0008, 0, 0.3 },
        { 'lategain', 0x0009, 0, 10 },
        { 'latedelay', 0x000A, 0, 0.1 },
        { 'airabsorptiongainhf', 0x000B, 0.892, 1 },
        { 'roomrollofffactor', 0x000C, 0, 10 },
    },
    echo = {
        { 'delay', 0x0001, 0, 0.207 },
        { 'tapdelay', 0x0002, 0, 0.404 },
        { 'damping', 0x0003, 0, 0.99 },
        { 'feedback', 0x0004, 0, 1 },
        { 'spread', 0x0005, -1, 1 },
    },
    chorus = {
        { 'rate', 0x0003, 0, 10 },
        { 'depth', 0x0004, 0, 1 },
        { 'feedback', 0x0005, -1, 1 },
        { 'delay', 0x0006, 0, 0.016 },
    },
    distortion = {
        { 'edge', 0x0001, 0, 1 },
        { 'gain', 0x0002, 0.01, 1 },
        { 'lowcut', 0x0003, 80, 24000 },
        { 'center', 0x0004, 80, 24000 },
        { 'bandwidth', 0x0005, 80, 24000 },
    },
}

local function clamp(value, low, high)
    return math.max(low, math.min(high, tonumber(value) or low))
end

local id = ffi.new('unsigned int[1]')

local function generate(gen)
    gen(1, id)
    return id[0]
end

local function delete(remove, value)
    id[0] = value
    remove(1, id)
end

-- The EFX entry points of the current context's library, or nil when one is missing.
function Efx.load(lib)
    local names = {
        genEffects = { 'alGenEffects', 'KGenObjects' },
        deleteEffects = { 'alDeleteEffects', 'KDeleteObjects' },
        effecti = { 'alEffecti', 'KSetInt' },
        effectf = { 'alEffectf', 'KSetFloat' },
        genSlots = { 'alGenAuxiliaryEffectSlots', 'KGenObjects' },
        deleteSlots = { 'alDeleteAuxiliaryEffectSlots', 'KDeleteObjects' },
        sloti = { 'alAuxiliaryEffectSloti', 'KSetInt' },
        slotf = { 'alAuxiliaryEffectSlotf', 'KSetFloat' },
        genFilters = { 'alGenFilters', 'KGenObjects' },
        deleteFilters = { 'alDeleteFilters', 'KDeleteObjects' },
        filteri = { 'alFilteri', 'KSetInt' },
        filterf = { 'alFilterf', 'KSetFloat' },
    }
    local efx = {}
    for key, entry in pairs(names) do
        efx[key] = Api.proc(lib, entry[1], entry[2])
        if not efx[key] then
            return nil
        end
    end
    return efx
end

-- True when `settings` names an effect type OpenAL has (a 'filter' is a source setting).
function Efx.known(settings)
    return TYPES[settings.type] ~= nil
end

-- Fills (creating when needed) the slot of effect `name` in `output` from `settings`. Raises
-- when OpenAL rejects a value.
function Efx.define(output, name, settings)
    local efx, lib = output.efx, output.lib
    local entry = output.slots[name]
    if not entry then
        entry = { effect = generate(efx.genEffects), slot = generate(efx.genSlots) }
        output.slots[name] = entry
    end
    lib.alGetError()
    efx.effecti(entry.effect, EFX.EFFECT_TYPE, TYPES[settings.type])
    for _, parameter in ipairs(PARAMETERS[settings.type]) do
        local value = settings[parameter[1]]
        if type(value) == 'number' then
            efx.effectf(entry.effect, parameter[2], clamp(value, parameter[3], parameter[4]))
        end
    end
    if settings.type == 'chorus' then
        efx.effecti(entry.effect, 0x0001, WAVEFORMS[settings.waveform or 'sine'] or 0)
        efx.effecti(entry.effect, 0x0002, math.floor(clamp(settings.phase or 90, -180, 180)))
    end
    efx.sloti(entry.slot, EFX.SLOT_EFFECT, entry.effect)
    efx.slotf(entry.slot, EFX.SLOT_GAIN, clamp(settings.volume or 1, 0, 1))
    if lib.alGetError() ~= 0 then
        error('OpenAL rejected the ' .. settings.type .. ' effect settings')
    end
end

-- Deletes the slot of effect `name` in `output`, after the voices that send to it let go.
function Efx.remove(output, name)
    local entry = output.slots[name]
    if entry then
        output.slots[name] = nil
        for owner, voice in pairs(output.voices) do
            if owner._effects[name] then
                Efx.apply(output, owner, voice)
            end
        end
        output.efx.sloti(entry.slot, EFX.SLOT_EFFECT, 0)
        delete(output.efx.deleteSlots, entry.slot)
        delete(output.efx.deleteEffects, entry.effect)
    end
end

-- Deletes the dry-path filter of `owner` in `output`, if it has one.
function Efx.dropFilter(output, owner)
    local filter = output.filters[owner]
    if filter then
        output.filters[owner] = nil
        output:noteFilter(owner, nil)
        delete(output.efx.deleteFilters, filter)
    end
end

-- Dry-path filter from Source:setFilter({ type, volume, lowgain, highgain }).
local function applyFilter(output, owner, voice)
    local efx, settings = output.efx, owner._filter
    local filter = output.filters[owner]
    if not settings then
        if filter then
            output.lib.alSourcei(voice, EFX.DIRECT_FILTER, 0)
        end
        return
    end
    local kind = FILTERS[settings.type or 'lowpass']
    if not kind then
        return
    end
    if not filter then
        filter = generate(efx.genFilters)
        output.filters[owner] = filter
        output:noteFilter(owner, filter)
    end
    efx.filteri(filter, EFX.FILTER_TYPE, kind)
    efx.filterf(filter, 1, clamp(settings.volume or 1, 0, 1)) -- gain
    if kind == EFX.LOWPASS then
        efx.filterf(filter, 2, clamp(settings.highgain or 1, 0, 1))
    elseif kind == EFX.HIGHPASS then
        efx.filterf(filter, 2, clamp(settings.lowgain or 1, 0, 1))
    else
        efx.filterf(filter, 2, clamp(settings.lowgain or 1, 0, 1))
        efx.filterf(filter, 3, clamp(settings.highgain or 1, 0, 1))
    end
    output.lib.alSourcei(voice, EFX.DIRECT_FILTER, filter)
end

-- Applies the filter of `owner` and sends its effects (sorted by name) to auxiliary sends
-- 0..n-1 of `voice`, clearing the rest.
function Efx.apply(output, owner, voice)
    applyFilter(output, owner, voice)
    local names = {}
    for name in pairs(owner._effects) do
        if output.slots[name] then
            names[#names + 1] = name
        end
    end
    table.sort(names)
    for send = 0, output.sends - 1 do
        local entry = names[send + 1] and output.slots[names[send + 1]]
        output.lib.alSource3i(voice, EFX.SEND_FILTER, entry and entry.slot or 0, send, 0)
    end
end

return Efx
