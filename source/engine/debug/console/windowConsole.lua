-- An extra system console for one window: a terminal window titled "Console - <window title>" that
-- follows that window's log (`entry.window` is the window's key) and closes with the window.
-- A process has a single console of its own, so this is a second program (PowerShell on Windows,
-- a terminal emulator on Linux) showing a file that the window's log entries are appended to.
-- Opened for windows that run scenes when `console = true` is in the project's or the scene's conf
-- (or `console = true` in the options of `runScene`).
local Shell = require('source.katsa.dialog.shell')

local WindowConsole = {}
WindowConsole.__index = WindowConsole

local function powershellQuote(text)
    return "'" .. text:gsub("'", "''") .. "'"
end

-- The command lines that can show `path` in a terminal titled `title`, in order of preference, as
-- a list of { tool = program, command = argument list }. Only builds them.
function WindowConsole.commands(os, title, path)
    if os == 'Windows' then
        local script = (
            '[Console]::OutputEncoding = [Text.Encoding]::UTF8; $Host.UI.RawUI.WindowTitle = %s; '
            .. 'Get-Content -LiteralPath %s -Wait -Encoding UTF8'
        ):format(powershellQuote(title), powershellQuote(path))
        return {
            {
                tool = 'powershell',
                command = { 'powershell', '-NoLogo', '-NoProfile', '-NoExit', '-Command', script },
            },
        }
    elseif os == 'Linux' then
        -- The terminal closes when the command ends: it follows the file until the file is removed.
        local quoted = Shell.quote(path)
        local follow = ('tail -n +1 -F %s & follower=$!; while [ -e %s ]; do sleep 1; done; kill $follower'):format(
            quoted,
            quoted
        )
        return {
            {
                tool = 'x-terminal-emulator',
                command = { 'x-terminal-emulator', '-T', title, '-e', 'sh', '-c', follow },
            },
            {
                tool = 'gnome-terminal',
                command = { 'gnome-terminal', '--title=' .. title, '--', 'sh', '-c', follow },
            },
            {
                tool = 'konsole',
                command = { 'konsole', '-p', 'tabtitle=' .. title, '-e', 'sh', '-c', follow },
            },
            { tool = 'xterm', command = { 'xterm', '-T', title, '-e', 'sh', '-c', follow } },
        }
    end
    return {}
end

local function absolute(relative)
    return katsa.filesystem.getSaveDirectory() .. '/' .. relative
end

local function line(entry)
    return string.format('%s [%s] %s\n', entry.utc, entry.level, entry.message)
end

-- Opens a console for `window`. Returns the console (call `close()`), or nil and a reason.
function WindowConsole.open(window)
    local Process = katsa.process
    if not Process or not Process.isSupported() then
        return nil, 'This system cannot start a console window'
    end
    local os = require('source.katsa.core.native.native').os()
    local key = window:getKey()
    local title = 'Console - ' .. window:getTitle()
    local relative = 'logs/console-' .. key:gsub('[^%w%-_]', '_') .. '.log'
    katsa.filesystem.createDirectory('logs')
    local text = {}
    for _, entry in ipairs(katsa.log.entries(nil, nil, key)) do
        text[#text + 1] = line(entry)
    end
    if not katsa.filesystem.write(relative, table.concat(text)) then
        return nil, 'Cannot write ' .. relative
    end
    local path = absolute(relative)
    local child
    for _, candidate in ipairs(WindowConsole.commands(os, title, path)) do
        if os == 'Windows' or Shell.exists(candidate.tool) then
            child = Process.spawn({ command = candidate.command, console = true })
            if child then
                break
            end
        end
    end
    if not child then
        katsa.filesystem.remove(relative)
        return nil, 'No terminal program was found to show the console'
    end
    local self = setmetatable({ child = child, relative = relative, key = key }, WindowConsole)
    self.unsubscribe = katsa.log.subscribe(function(entry)
        if entry.window == key then
            pcall(katsa.filesystem.append, relative, line(entry))
        end
    end)
    return self
end

-- Closes the terminal: the file goes away (a Linux terminal follows it) and the process ends.
function WindowConsole:close()
    if self.closed then
        return
    end
    self.closed = true
    self.unsubscribe()
    katsa.filesystem.remove(self.relative)
    pcall(self.child.kill, self.child)
end

return WindowConsole
