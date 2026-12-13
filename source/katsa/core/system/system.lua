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

-- Returns 'unknown', nil, nil: battery state is not read on any platform yet.
function System.getPowerInfo()
    return 'unknown', nil, nil
end

return System
