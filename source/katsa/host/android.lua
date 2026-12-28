-- The Android host: libmain.so (native/source/host/android.c) forwards these calls to methods of
-- KatsaActivity. `Android.host()` is the loaded library, or nil anywhere but on Android.
local ffi = require('ffi')
local Native = require('source.katsa.core.native.native')

ffi.cdef([[
int katsa_android_notify(int id, const char* title, const char* text, int kind);
void katsa_android_cancel_notification(int id);
int katsa_android_notification_permission(int request);
int katsa_android_share_file(const char* path, const char* title);
int katsa_android_set_orientation(const char* orientation);
]])

local Android = {}

local library
function Android.host()
    if library == nil then
        library = Native.os() == 'Android' and Native.load('Host') or false
    end
    return library or nil
end

return Android
