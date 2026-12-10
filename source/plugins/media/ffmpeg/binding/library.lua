-- Finds the FFmpeg binaries for the decoder (main thread only: it reads the project files and the
-- save directory, which a decoder thread cannot). The result is plain data for binding/libav.lua:
--
--   { merged = '<file>' }                       the one-file build shipped with the plugin
--   { system = { util = { names }, ... } }      the system's separate libraries
--
-- Order: the plugin's own binary in `native/<os>-<arch>/` (copied to a content-addressed cache in
-- the save directory, because a library inside an archive cannot be loaded), then the system's
-- libraries. Binaries come from source/plugins/media/ffmpeg/build (see README.md of the plugin).
local ffi = require('ffi')
local Native = require('source.katsa.core.native.native')

local Library = {}

local ROOT = 'source/plugins/media/ffmpeg/'

-- Separate system libraries, newest first: 8.x, 7.x, 6.x, 5.1.
local SYSTEM = {
    Linux = {
        util = { 'libavutil.so.60', 'libavutil.so.59', 'libavutil.so.58', 'libavutil.so.57' },
        resample = { 'libswresample.so.6', 'libswresample.so.5', 'libswresample.so.4' },
        codec = { 'libavcodec.so.62', 'libavcodec.so.61', 'libavcodec.so.60', 'libavcodec.so.59' },
        scale = { 'libswscale.so.9', 'libswscale.so.8', 'libswscale.so.7', 'libswscale.so.6' },
        format = {
            'libavformat.so.62',
            'libavformat.so.61',
            'libavformat.so.60',
            'libavformat.so.59',
        },
    },
    ['OS X'] = {
        util = {
            'libavutil.60.dylib',
            'libavutil.59.dylib',
            'libavutil.58.dylib',
            'libavutil.57.dylib',
        },
        resample = { 'libswresample.6.dylib', 'libswresample.5.dylib', 'libswresample.4.dylib' },
        codec = {
            'libavcodec.62.dylib',
            'libavcodec.61.dylib',
            'libavcodec.60.dylib',
            'libavcodec.59.dylib',
        },
        scale = {
            'libswscale.9.dylib',
            'libswscale.8.dylib',
            'libswscale.7.dylib',
            'libswscale.6.dylib',
        },
        format = {
            'libavformat.62.dylib',
            'libavformat.61.dylib',
            'libavformat.60.dylib',
            'libavformat.59.dylib',
        },
    },
    Android = {
        util = { 'libavutil.so' },
        resample = { 'libswresample.so' },
        codec = { 'libavcodec.so' },
        scale = { 'libswscale.so' },
        format = { 'libavformat.so' },
    },
}

local state

-- Nil when some system library cannot be found, otherwise the system config.
local function probe(system)
    for key, names in pairs(system) do
        local found = false
        for _, name in ipairs(names) do
            if pcall(ffi.load, name) then
                found = true
                break
            end
        end
        if not found then
            return nil,
                ('FFmpeg is not installed (no lib%s found; tried %s)'):format(
                    key,
                    table.concat(names, ', ')
                )
        end
    end
    return { system = system }
end

-- Copies the bundled binary of this platform to the save directory and loads it once, so a
-- decoder thread can open it by name. Returns the config or nil plus the reason.
local function bundled()
    local system, architecture = katsa.system.getOS(), ffi.arch
    local platform = ({ Windows = 'win', Linux = 'linux', Android = 'android', ['OS X'] = 'osx' })[system]
    local arch = ({ x64 = 'x64', arm64 = 'arm64', arm = 'arm' })[architecture]
    if not (platform and arch) then
        return nil, 'No FFmpeg binary for ' .. system .. '/' .. architecture
    end
    local filename = system == 'Windows' and 'ffmpeg_merged.dll'
        or system == 'OS X' and 'libffmpeg_merged.dylib'
        or 'libffmpeg_merged.so'
    local relative = ROOT .. 'native/' .. platform .. '-' .. arch .. '/' .. filename
    local bytes = katsa.filesystem.read(relative)
    if not bytes then
        return nil, 'No FFmpeg binary at ' .. relative
    end
    local hash = require('source.engine.core.resources.fingerprint').of(bytes)
    local folder = 'native-cache/ffmpeg-' .. hash
    assert(katsa.filesystem.createDirectory(folder))
    local target = folder .. '/' .. filename
    if katsa.filesystem.read(target) ~= bytes then
        assert(katsa.filesystem.write(target, bytes))
    end
    local path = katsa.filesystem.getSaveDirectory() .. '/' .. target
    -- Loaded here by full path (UTF-8 safe); the thread then finds it by its bare name.
    local ok, message = pcall(Native.loadFile, path)
    if not ok then
        return nil, tostring(message)
    end
    return { merged = path:find('[\128-\255]') and filename or path }
end

-- Returns the config for binding/libav.lua or nil plus why FFmpeg cannot be used here.
function Library.locate()
    if state == nil then
        local config, message = bundled()
        if not config then
            local system = SYSTEM[katsa.system.getOS()]
            if system then
                config, message = probe(system)
            else
                message = (message or 'FFmpeg is not available')
                    .. ' (build it with tools/native/build.py windows --video)'
            end
        end
        state = config or { failure = message }
    end
    if state.failure then
        return nil, state.failure
    end
    return state
end

return Library
