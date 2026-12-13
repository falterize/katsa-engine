-- katsa.notification: a message from the program to the person that stays outside the window.
--
--   if katsa.notification.requestPermission() then
--       katsa.notification.show('Download finished', 'level3.zip is ready', { id = 7 })
--   end
--
-- Windows shows a balloon in the notification area, Linux uses notify-send, macOS the notification
-- centre (osascript), Android a notification in the status bar (channel "Katsa"). Godot's core has
-- none; its notification plugins offer the same permission / show / cancel set that is here.
-- Notifications appear now: scheduling for a later time while the program is closed is not part
-- of this module.
local ffi = require('ffi')
local Native = require('source.katsa.core.native.native')

local Notification = {}

local KINDS = { info = 0, warning = 1, error = 2 }

local function android()
    return Native.os() == 'Android' and require('source.katsa.notification.android') or nil
end

-- Returns true when the platform can show notifications (Android).
function Notification.isSupported()
    if android() then
        return android().available()
    end
    return ffi.os == 'Windows' or ffi.os == 'Linux' or ffi.os == 'OSX'
end

-- Android 13 and newer ask the player once; everywhere else this is true.
function Notification.hasPermission()
    local mobile = android()
    return mobile == nil or mobile.hasPermission()
end

-- Asks for the permission when it is missing (the system shows its own dialog). Returns the
-- current state; on Android the answer arrives later, so ask once, then check `hasPermission`.
function Notification.requestPermission()
    local mobile = android()
    if mobile and not mobile.hasPermission() then
        mobile.requestPermission()
    end
    return Notification.hasPermission()
end

-- options: type ('info', 'warning' or 'error'), id (a small integer; a new notification with the
-- same id replaces the old one on Android). Returns whether it was handed to the system.
function Notification.show(title, message, options)
    options = options or {}
    local kind = options.type or 'info'
    assert(KINDS[kind], "The notification type must be 'info', 'warning' or 'error'")
    local data = { title = tostring(title), message = tostring(message), type = kind }
    local mobile = android()
    if mobile then
        return mobile.show(options.id or 0, data.title, data.message, KINDS[kind])
    end
    if ffi.os == 'Windows' then
        return require('source.katsa.dialog.windows').notify(katsa.window.getNativeHandle(), data)
    elseif ffi.os == 'Linux' or ffi.os == 'OSX' then
        local Posix = require('source.katsa.dialog.posix')
        local ok = Posix.run('notify', data, ffi.os)
        return ok ~= nil
    end
    return false
end

-- Removes a shown notification (the id given to `show`; on Windows and desktops there is one).
function Notification.cancel(id)
    local mobile = android()
    if mobile then
        mobile.cancel(id or 0)
    elseif ffi.os == 'Windows' and package.loaded['source.katsa.dialog.windows'] then
        package.loaded['source.katsa.dialog.windows'].closeNotifications()
    end
end

return Notification
