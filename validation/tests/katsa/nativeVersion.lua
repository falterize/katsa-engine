-- The native library must be as new as the binding: an older one (built before a function was
-- added) is refused at load with a message that says how to update it, instead of failing at the
-- first call with "cannot resolve symbol".
return function(T)
    local Lib = require('source.katsa.core.native.nativeLib')
    local library = Lib.get()
    T.check(library ~= nil, 'nativeVersion: the built library loads')
    T.check(
        library and library.katsa_version() >= Lib.VERSION,
        'nativeVersion: the built library is as new as the binding'
    )
    T.check(Lib.outdated({
        katsa_version = function()
            return Lib.VERSION
        end,
    }, 'katsa.dll') == nil, 'nativeVersion: a library of the needed version is accepted')
    local reason = Lib.outdated({
        katsa_version = function()
            return Lib.VERSION - 1
        end,
    }, 'old/katsa.dll')
    T.check(
        reason ~= nil
            and reason:find('old/katsa.dll', 1, true)
            and reason:find('tools/native/build.py', 1, true)
            and reason:find('katsa-native-', 1, true),
        'nativeVersion: an older library is refused with its path and how to update it'
    )
end
