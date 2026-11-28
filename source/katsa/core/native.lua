-- Locates native shared libraries on every supported platform.
--
-- Search order for a logical name such as 'SDL2':
--   1. KATSA_LIB_DIR (environment), 2. `lib/` next to the executable (distribution layout),
--   3. the loader's default path (system packages, Android's app libs).
-- A library is loaded once and cached. Failure returns nil plus every attempted name.
local ffi = require('ffi')

local Native = { directories = {}, cache = {}, paths = {} }

local candidates = {
    SDL2 = {
        Windows = { 'SDL2.dll' },
        Linux = { 'libSDL2-2.0.so.0', 'libSDL2.so' },
        OSX = { 'libSDL2-2.0.0.dylib', 'libSDL2.dylib', 'SDL2.framework/SDL2' },
        Android = { 'libSDL2.so' },
    },
    OpenAL = {
        Windows = { 'OpenAL32.dll', 'soft_oal.dll' },
        Linux = { 'libopenal.so.1', 'libopenal.so' },
        OSX = { 'libopenal.1.dylib', '/System/Library/Frameworks/OpenAL.framework/OpenAL' },
        Android = { 'libopenal.so' },
    },
    FreeType = {
        Windows = { 'freetype.dll', 'libfreetype-6.dll' },
        Linux = { 'libfreetype.so.6', 'libfreetype.so' },
        OSX = { 'libfreetype.6.dylib', 'libfreetype.dylib' },
        Android = { 'libfreetype.so' },
    },
    Box2D = {
        Windows = { 'katsa_box2d.dll' },
        Linux = { 'libkatsa_box2d.so' },
        OSX = { 'libkatsa_box2d.dylib' },
        Android = { 'libkatsa_box2d.so' },
    },
    Net = {
        Windows = { 'katsa_net.dll' },
        Linux = { 'libkatsa_net.so' },
        OSX = { 'libkatsa_net.dylib' },
        Android = { 'libkatsa_net.so' },
    },
    Threads = {
        Windows = { 'katsa_threads.dll' },
        Linux = { 'libkatsa_threads.so' },
        OSX = { 'libkatsa_threads.dylib' },
        Android = { 'libkatsa_threads.so' },
    },
    -- FFmpeg (video decoding), newest first: 8.x, 7.x, 6.x, 5.1. Optional; the engine runs without.
    AVUtil = {
        Windows = { 'avutil-60.dll', 'avutil-59.dll', 'avutil-58.dll', 'avutil-57.dll' },
        Linux = { 'libavutil.so.60', 'libavutil.so.59', 'libavutil.so.58', 'libavutil.so.57' },
        OSX = { 'libavutil.60.dylib', 'libavutil.59.dylib', 'libavutil.58.dylib', 'libavutil.57.dylib' },
        Android = { 'libavutil.so' },
    },
    AVCodec = {
        Windows = { 'avcodec-62.dll', 'avcodec-61.dll', 'avcodec-60.dll', 'avcodec-59.dll' },
        Linux = { 'libavcodec.so.62', 'libavcodec.so.61', 'libavcodec.so.60', 'libavcodec.so.59' },
        OSX = { 'libavcodec.62.dylib', 'libavcodec.61.dylib', 'libavcodec.60.dylib', 'libavcodec.59.dylib' },
        Android = { 'libavcodec.so' },
    },
    AVFormat = {
        Windows = { 'avformat-62.dll', 'avformat-61.dll', 'avformat-60.dll', 'avformat-59.dll' },
        Linux = { 'libavformat.so.62', 'libavformat.so.61', 'libavformat.so.60', 'libavformat.so.59' },
        OSX = { 'libavformat.62.dylib', 'libavformat.61.dylib', 'libavformat.60.dylib', 'libavformat.59.dylib' },
        Android = { 'libavformat.so' },
    },
    SWScale = {
        Windows = { 'swscale-9.dll', 'swscale-8.dll', 'swscale-7.dll', 'swscale-6.dll' },
        Linux = { 'libswscale.so.9', 'libswscale.so.8', 'libswscale.so.7', 'libswscale.so.6' },
        OSX = { 'libswscale.9.dylib', 'libswscale.8.dylib', 'libswscale.7.dylib', 'libswscale.6.dylib' },
        Android = { 'libswscale.so' },
    },
    SWResample = {
        Windows = { 'swresample-6.dll', 'swresample-5.dll', 'swresample-4.dll' },
        Linux = { 'libswresample.so.6', 'libswresample.so.5', 'libswresample.so.4' },
        OSX = { 'libswresample.6.dylib', 'libswresample.5.dylib', 'libswresample.4.dylib' },
        Android = { 'libswresample.so' },
    },
    Katsa = {
        Windows = { 'katsa_native.dll' },
        Linux = { 'libkatsa_native.so' },
        OSX = { 'libkatsa_native.dylib' },
        Android = { 'libkatsa_native.so' },
    },
}

-- 'Windows', 'Linux', 'OSX' or 'Android'.
function Native.os()
    if Native._os then
        return Native._os
    end
    local name = jit.os
    if name == 'Linux' and (os.getenv('ANDROID_ROOT') or os.getenv('ANDROID_DATA')) then
        name = 'Android'
    end
    Native._os = name
    return name
end

function Native.addDirectory(path)
    table.insert(Native.directories, 1, path)
end

local function separator()
    return Native.os() == 'Windows' and '\\' or '/'
end

-- ffi.load for a file path in UTF-8 (every path in katsa is UTF-8).
--
-- LuaJIT's ffi.load calls LoadLibraryExA on Windows, which reads the path in the ANSI code page,
-- so a folder such as C:\Users\Админ or a game folder with characters outside that code page
-- cannot be loaded. A path with non-ASCII bytes is therefore loaded with LoadLibraryW first;
-- Windows then hands that already loaded module to ffi.load when it is asked for the bare file
-- name. Other systems take UTF-8 paths directly.
local wideDeclared = false

local function loadWindowsUnicode(path)
    if not wideDeclared then
        pcall(ffi.cdef, [[
        int MultiByteToWideChar(unsigned int, unsigned long, const char*, int, uint16_t*, int);
        void* LoadLibraryW(const uint16_t* name);
        ]])
        wideDeclared = true
    end
    local kernel32 = ffi.load('kernel32')
    local CP_UTF8 = 65001
    local count = kernel32.MultiByteToWideChar(CP_UTF8, 0, path, -1, nil, 0)
    if count <= 0 then
        error('Invalid UTF-8 library path: ' .. path, 2)
    end
    local wide = ffi.new('uint16_t[?]', count)
    kernel32.MultiByteToWideChar(CP_UTF8, 0, path, -1, wide, count)
    if kernel32.LoadLibraryW(wide) == nil then
        error('cannot load module ' .. path, 2)
    end
    return ffi.load(path:match('[^/\\]+$'))
end

function Native.loadFile(path)
    if Native.os() == 'Windows' and path:find('[\128-\255]') then
        return loadWindowsUnicode(path)
    end
    return ffi.load(path)
end

function Native.load(name)
    if Native.cache[name] ~= nil then
        return Native.cache[name] or nil
    end
    local names = assert(candidates[name],
        'Unknown native library: ' .. tostring(name))[Native.os()]
        or {}
    local tried, reasons = {}, {}
    local directories = {}
    local override = os.getenv('KATSA_LIB_DIR')
    if override and override ~= '' then
        directories[#directories + 1] = override
    end
    for _, directory in ipairs(Native.directories) do
        directories[#directories + 1] = directory
    end
    for _, directory in ipairs(directories) do
        for _, file in ipairs(names) do
            local path = directory .. separator() .. file
            tried[#tried + 1] = path
            local ok, library = pcall(Native.loadFile, path)
            if ok then
                Native.cache[name], Native.paths[name] = library, path
                return library
            end
            reasons[#reasons + 1] = tostring(library):match('[^\r\n]*')
        end
    end
    for _, file in ipairs(names) do
        tried[#tried + 1] = file
        local ok, library = pcall(ffi.load, file)
        if ok then
            Native.cache[name], Native.paths[name] = library, file
            return library
        end
    end
    Native.cache[name] = false
    -- Folders first: the message is shown in a narrow status line and cut at the end. The first
    -- loader reason tells "file missing" from "a dependency of the file is missing".
    local folders = {}
    for _, directory in ipairs(directories) do
        folders[#folders + 1] = directory
    end
    return nil,
        ('Cannot load %s from [%s]; first error: %s; tried: %s'):format(
            name,
            table.concat(folders, ', '),
            reasons[1] or 'none',
            table.concat(tried, ', ')
        )
end

function Native.require(name)
    return assert(Native.load(name))
end

return Native
