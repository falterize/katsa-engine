-- OpenAL driver against OpenAL Soft's "null" backend (no sound card needed).
return function(T)
    local ffi = require('ffi')
    if jit.os == 'Windows' then
        return T.skip('openal: null backend setup is POSIX only')
    end
    ffi.cdef('int setenv(const char* name, const char* value, int overwrite);')
    ffi.C.setenv('ALSOFT_DRIVERS', 'null', 1)
    local Driver = require('source.katsa.audio.openal')
    local driver, reason = Driver.open()
    if not driver then
        return T.skip('openal: unavailable (' .. tostring(reason) .. ')')
    end
    local Audio = require('source.katsa.audio')
    local Sound = require('source.katsa.sound')
    Audio.setDriver(driver)

    local data = Sound.newSoundData(44100, 44100, 16, 1)
    local source = Audio.newSource(data, 'static')
    T.check(not driver.isPlaying(source), 'a new voice is not playing')
    source:play()
    T.check(driver.isPlaying(source), 'play starts the OpenAL voice')
    source:pause()
    T.check(not driver.isPlaying(source) and source:isPaused(), 'pause stops the voice')
    source:play()
    source:stop()
    T.check(not driver.isPlaying(source), 'stop ends playback')

    source:setVolume(0.5)
    source:setPosition(1, 2, 3)
    Audio.setPosition(0, 0, 0)
    Audio.setDistanceModel('linear')
    Audio.setDopplerScale(2)
    T.check(
        source:getVolume() == 0.5 and Audio.getDopplerScale() == 2,
        'properties reach the driver'
    )

    local copy = source:clone()
    copy:play()
    T.check(driver.isPlaying(copy) and not driver.isPlaying(source), 'clones play independently')
    copy:release()

    -- EFX: effects become auxiliary slots, filters attach to the dry path.
    T.check(driver.effectsSupported and driver.maxSourceEffects >= 1, 'OpenAL reports EFX support')
    local fx = Audio.newSource(data, 'static')
    for name, settings in pairs({
        reverb = { type = 'reverb', decaytime = 2.5, gain = 0.4, volume = 1 },
        echo = { type = 'echo', delay = 0.1, feedback = 0.5, volume = 1 },
        chorus = { type = 'chorus', waveform = 'triangle', rate = 2, volume = 1 },
        distortion = { type = 'distortion', edge = 0.4, gain = 0.2, volume = 1 },
    }) do
        local ok, err = pcall(Audio.setEffect, name, settings)
        T.check(ok, name .. ' effect is accepted by OpenAL ' .. tostring(err))
        T.check(fx:setEffect(name, true), name .. ' attaches to a source')
    end
    T.check(
        fx:setFilter({ type = 'lowpass', volume = 1, highgain = 0.1 }),
        'low-pass filter applies'
    )
    fx:setFilter(nil)
    for _, name in ipairs({ 'reverb', 'echo', 'chorus', 'distortion' }) do
        Audio.setEffect(name, false)
    end
    fx:play()
    T.check(driver.isPlaying(fx), 'a source with effects plays')
    fx:release()
    source:release()

    -- A mono 16-bit WAV file of `seconds` of a 440 Hz tone, as an encoded string.
    local function wav(seconds, rate)
        local frames = math.floor(seconds * rate)
        local samples = ffi.new('int16_t[?]', frames)
        for i = 0, frames - 1 do
            samples[i] = math.floor(math.sin(i / rate * 440 * 2 * math.pi) * 20000)
        end
        local function u32(n)
            return string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, 0)
        end
        local bytes = frames * 2
        return 'RIFF'
            .. u32(36 + bytes)
            .. 'WAVEfmt '
            .. u32(16)
            .. '\1\0\1\0'
            .. u32(rate)
            .. u32(rate * 2)
            .. '\2\0\16\0'
            .. 'data'
            .. u32(bytes)
            .. ffi.string(samples, bytes)
    end
    -- The loudest sample of the second half (OpenAL Soft ramps gain changes over the first few
    -- milliseconds of a render). Silence is below 16: the mixer dithers by one step.
    local function loudest(buffer, count)
        local peak = 0
        for i = math.floor(count / 2), count - 1 do
            peak = math.max(peak, math.abs(buffer[i]))
        end
        return peak
    end

    -- Streaming: the file is decoded while it plays, a few buffers ahead.
    local file = wav(3, 22050)
    local stream = Audio.newSource(file, 'stream')
    T.check(
        stream:getType() == 'stream' and math.abs(stream:getDuration() - 3) < 1e-6,
        'a streaming source knows the length of its file'
    )
    stream:play()
    T.check(
        driver.isPlaying(stream) and driver.pending(stream) > 0,
        'a streaming source plays with decoded buffers queued'
    )
    stream:seek(2.5)
    T.check(
        driver.isPlaying(stream) and math.abs(stream:tell() - 2.5) < 0.05,
        'a streaming source seeks and keeps playing'
    )
    stream:setLooping(true)
    Audio.update()
    stream:stop()
    T.check(
        not driver.isPlaying(stream) and driver.pending(stream) == 0,
        'stopping a streaming source drops its queue'
    )
    local copy = stream:clone()
    T.check(copy:getType() == 'stream' and copy:isLooping(), 'a streaming source clones')
    copy:release()
    -- A stopped streaming source nobody holds is collected with its encoded file (a producer
    -- closure per source in a weak-keyed table kept every one alive: LuaJIT has no ephemerons).
    local dropped = setmetatable({ Audio.newSource(file, 'stream') }, { __mode = 'v' })
    dropped[1]:play()
    Audio.update()
    dropped[1]:stop()
    collectgarbage()
    collectgarbage()
    T.check(dropped[1] == nil, 'a stopped streaming source nobody holds is collected')

    -- Live queue through the driver.
    local queue = Audio.newQueueSource(22050, 1)
    local pcm = ffi.new('int16_t[2205]')
    queue:queue(pcm, 2205)
    T.check(queue:isPlaying() and queue:getQueued() >= 1, 'a live queue plays what is queued')
    queue:clear()
    T.check(not queue:isPlaying() and queue:getPlayedSeconds() == 0, 'clearing a queue resets it')
    queue:release()

    -- Capture: a loopback output renders the same mix into memory, at the caller's pace.
    local tone = Sound.newSoundData(file)
    local loud = Audio.newSource(tone, 'static')
    loud:setLooping(true)
    loud:play()
    local ok, reason = driver.openCapture(48000, 2, 1)
    if not ok then
        T.skip('openal capture: ' .. tostring(reason))
    else
        local frames = 4800
        local buffer = ffi.new('int16_t[?]', frames * 2)
        driver.renderCapture(buffer, frames)
        T.check(
            loudest(buffer, frames * 2) > 1000,
            'a sound playing when capture opens is recorded'
        )
        driver.setCaptureVolume(0)
        driver.renderCapture(buffer, frames)
        T.check(loudest(buffer, frames * 2) < 16, 'the capture volume scales the recorded mix')
        driver.setCaptureVolume(1)
        loud:stop()
        driver.renderCapture(buffer, frames)
        T.check(loudest(buffer, frames * 2) < 16, 'a stopped sound leaves the recording silent')
        stream:play()
        driver.renderCapture(buffer, frames)
        T.check(loudest(buffer, frames * 2) > 1000, 'a streaming source is recorded too')
        stream:stop()
        local live = Audio.newQueueSource(22050, 1)
        live:queue(ffi.new('int16_t[2205]', 20000), 2205)
        driver.renderCapture(buffer, frames)
        T.check(loudest(buffer, frames * 2) > 1000, 'a live queue is recorded')
        live:release()
        driver.closeCapture()
        local capture = Audio.startCapture({ rate = 44100, channels = 1 })
        T.check(
            capture ~= nil and capture:read(441) ~= nil,
            'katsa.audio.startCapture reads the mix'
        )
        T.check(not pcall(Audio.startCapture), 'only one capture runs at a time')
        capture:stop()
        loud:play()
        T.check(driver.isPlaying(loud), 'the sound card output plays on after the capture closes')
    end
    loud:release()
    stream:release()
    Audio.setDriver(require('source.katsa.audio.nullDriver'))
    driver.close()
end
