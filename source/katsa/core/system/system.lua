-- katsa.system: operating system queries and shell integration.
local Native = require('source.katsa.core.native.native')

local System = {}
local platform

-- Connects the window layer that reads the system. Called once by the host at start; games do not
-- call it.
function System.setPlatform(p)
    platform = p
end

-- Returns the operating system name: 'Windows', 'Linux', 'OS X' or 'Android'.
function System.getOS()
    local name = Native.os()
    if name == 'OSX' then
        return 'OS X'
    end
    return name
end

-- Returns the number of logical processor cores.
function System.getProcessorCount()
    return platform and platform:getProcessorCount() or 1
end

-- Returns the text on the system clipboard, or an empty string when there is none.
function System.getClipboardText()
    return platform and platform:getClipboard() or ''
end

-- Puts text on the system clipboard.
function System.setClipboardText(text)
    if platform then
        platform:setClipboard(text)
    end
end

-- Opens a web address (or a file path) in the default program of the system. Returns true on
-- success.
function System.openURL(url)
    return platform ~= nil and platform:openURL(url)
end

local share = require('source.katsa.host.android').host

-- Whether shareFile can open a share sheet here (Android).
function System.canShare()
    return share() ~= nil
end

-- Opens the system share sheet with a file from the save directory, so the person can send it to
-- any app (a messenger, mail, a drive): `katsa.system.shareFile('logs/latest.log', 'Send the log')`.
-- `title` heads the sheet. Returns true when the sheet opened; false, reason where there is no
-- share sheet (desktop) or the file is missing.
function System.shareFile(path, title)
    if not (type(path) == 'string' and path ~= '') then
        error(
            'katsa.system.shareFile: path must be a file in the save directory, got '
                .. tostring(path),
            2
        )
    end
    local host = share()
    if not host then
        return false, 'Sharing needs Android; the file is in the save directory: ' .. path
    end
    if not katsa.filesystem.getInfo(path, 'file') then
        return false, 'No such file in the save directory: ' .. path
    end
    local full = katsa.filesystem.getSaveDirectory() .. '/' .. path
    if host.katsa_android_share_file(full, title or path:match('[^/]+$')) ~= 1 then
        return false, 'The share sheet did not open for ' .. path
    end
    return true
end

-- Returns 'unknown', nil, nil: battery state is not read on any platform yet.
function System.getPowerInfo()
    return 'unknown', nil, nil
end

return System
