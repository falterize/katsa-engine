-- Android notifications: libmain.so (native/source/host/android.c) forwards to KatsaActivity.
local ffi = require('ffi')
local Native = require('source.katsa.core.native.native')

ffi.cdef([[
int katsa_android_notify(int id, const char* title, const char* text, int kind);
void katsa_android_cancel_notification(int id);
int katsa_android_notification_permission(int request);
]])

local Android = {}

local library
local function host()
    if library == nil then
        library = Native.load('Host') or false
    end
    return library or nil
end

function Android.available()
    return host() ~= nil
end

function Android.show(id, title, message, kind)
    local lib = host()
    return lib ~= nil and lib.katsa_android_notify(id, title, message, kind) == 1
end

function Android.cancel(id)
    local lib = host()
    if lib then
        lib.katsa_android_cancel_notification(id)
    end
end

function Android.hasPermission()
    local lib = host()
    return lib ~= nil and lib.katsa_android_notification_permission(0) == 1
end

function Android.requestPermission()
    local lib = host()
    return lib ~= nil and lib.katsa_android_notification_permission(1) == 1
end

return Android
