local ffi = require('ffi')
local Timing = require('source.engine.import.timing')
local stage = Timing.start()
-- Parenthesize the read result: katsa also returns the byte count, whereas cdef
-- must receive only the header string.
ffi.cdef((assert(katsa.filesystem.read('vendor/joltPhysics/include/joltc.ffi.h'))))
local platformName, architectureName = katsa.system.getOS(), ffi.arch
local platform = ({ Windows = 'win', Linux = 'linux', Android = 'android', ['OS X'] = 'osx' })[platformName]
local architecture = ({ x64 = 'x64', arm64 = 'arm64', arm = 'arm' })[architectureName]
assert(platform and architecture, 'No Jolt binary for ' .. platformName .. '/' .. architectureName)
local filename = platformName == 'Windows' and 'joltc.dll'
    or platformName == 'OS X' and 'libjoltc.dylib'
    or 'libjoltc.so'
local relative = 'vendor/joltPhysics/native/' .. platform .. '-' .. architecture .. '/' .. filename
local FS = katsa.filesystem
local folderOf = function(hash)
    return 'native-cache/joltc-' .. hash
end
-- Fast path: a stamp (size and modification time of the bundled file) remembers the fingerprint of
-- the last verified copy, so a normal start reads and hashes nothing. Anything unusual (no stamp,
-- different size or time, no modification time at all, cached copy missing or of another size)
-- takes the full path below, which is the original verification.
local stampPath = 'native-cache/joltc-' .. platform .. '-' .. architecture .. '.stamp'
local info = FS.getInfo(relative, 'file')
local stamp = info
    and info.modtime
    and info.modtime > 0
    and ('%d:%d'):format(info.size, info.modtime)
local hash, source
local saved = stamp and FS.read(stampPath)
if saved then
    local savedStamp, savedHash = saved:match('^(.-)|(.+)$')
    local cached = savedHash and FS.getInfo(folderOf(savedHash) .. '/' .. filename, 'file')
    if savedStamp == stamp and cached and cached.size == info.size then
        hash, source = savedHash, 'stamp match, nothing read'
    end
end
Timing.stop('jolt: stamp check', stage, stampPath)
stage = Timing.start()
local folder, target
if not hash then
    local bytes = assert(FS.read(relative), 'Missing Jolt native library: ' .. relative)
    Timing.stop('jolt: read bundled library', stage, relative)
    stage = Timing.start()
    hash = require('source.engine.core.resources.fingerprint').of(bytes)
    Timing.stop('jolt: fingerprint of the library', stage, #bytes .. ' bytes')
    stage = Timing.start()
    folder = folderOf(hash)
    assert(FS.createDirectory(folder))
    target = folder .. '/' .. filename
    local old = FS.read(target)
    Timing.stop('jolt: read cached copy', stage, target)
    stage = Timing.start()
    -- A content-addressed path lets multiple project versions share the same
    -- verified binary without trying to replace a DLL already loaded by Windows.
    source = 'verified'
    if old ~= bytes then
        assert(FS.write(target, bytes))
        source = 'written'
        Timing.stop('jolt: write cached copy (first run or new version)', stage, target)
    end
    if stamp then
        FS.write(stampPath, stamp .. '|' .. hash)
    end
else
    folder = folderOf(hash)
    target = folder .. '/' .. filename
end
katsa.log.write('log', ('jolt library: %s, hash %s, %s'):format(relative, hash, source), 'load')
stage = Timing.start()
local lib
if platformName == 'Android' then
    -- Android 10+ may forbid dlopen from writable application storage. Custom
    -- APKs should package the matching library in their ABI native-lib directory.
    local ok, packaged = pcall(ffi.load, 'joltc')
    if ok then
        lib = packaged
    end
end
lib = lib
    or require('source.katsa.core.native.native').loadFile(
        katsa.filesystem.getSaveDirectory() .. '/' .. target
    )
Timing.stop('jolt: load native library', stage, filename)
stage = Timing.start()
assert(lib.JPH_Init(), 'Jolt initialization failed')
Timing.stop('jolt: JPH_Init', stage, filename)
-- Keep the library alive for the entire Lua state; worlds own their native handles.
return { ffi = ffi, C = lib, hash = hash, platform = platform .. '-' .. architecture }
