-- Android notifications: libmain.so (native/source/host/android.c) forwards to KatsaActivity.
local host = require('source.katsa.host.android').host

local Android = {}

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
