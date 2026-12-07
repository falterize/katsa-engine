-- Dialogs and notifications on Linux and macOS through the tools the desktop already has: zenity or
-- kdialog on Linux, osascript on macOS, notify-send for notifications. `commands` only builds the
-- command lines (so they can be tested); `run` starts the first tool that is installed.
local Shell = require('./shell')
local Filters = require('./filters')

local Posix = {}

local quote = Shell.quote

local function join(directory, name)
    if not directory or directory == '' then
        return name
    end
    if directory:sub(-1) ~= '/' then
        directory = directory .. '/'
    end
    return directory .. (name or '')
end

-- A file picker needs a starting path; the folder alone ends with a slash.
local function start(options, mode)
    local path = join(options.directory, mode == 'saveFile' and options.filename or nil)
    return path ~= '' and path or nil
end

local function zenity(kind, o)
    local parts = { 'zenity' }
    local function add(text)
        parts[#parts + 1] = text
    end
    if kind == 'input' then
        add('--entry')
        add('--title=' .. quote(o.title))
        add('--text=' .. quote(o.description))
        add('--entry-text=' .. quote(o.text))
        if o.password then
            add('--hide-text')
        end
    else
        add('--file-selection')
        add('--title=' .. quote(o.title))
        if kind == 'openFiles' then
            add('--multiple')
            add('--separator=' .. quote('\n'))
        elseif kind == 'openDir' then
            add('--directory')
        elseif kind == 'saveFile' then
            add('--save')
            add('--confirm-overwrite')
        end
        local path = start(o, kind)
        if path then
            add('--filename=' .. quote(path))
        end
        for _, filter in ipairs(o.filters) do
            add(
                '--file-filter='
                    .. quote(filter.name .. ' | ' .. table.concat(filter.patterns, ' '))
            )
        end
    end
    return table.concat(parts, ' ')
end

local function kdialog(kind, o)
    local parts = { 'kdialog', '--title', quote(o.title) }
    local function add(text)
        parts[#parts + 1] = text
    end
    if kind == 'input' then
        add(o.password and '--password' or '--inputbox')
        add(quote(o.description))
        if not o.password then
            add(quote(o.text))
        end
        return table.concat(parts, ' ')
    end
    local selectors = {
        openFile = '--getopenfilename',
        openFiles = '--getopenfilename',
        openDir = '--getexistingdirectory',
        saveFile = '--getsavefilename',
    }
    if kind == 'openFiles' then
        add('--multiple')
        add('--separate-output')
    end
    add(selectors[kind])
    add(quote(start(o, kind) or '.'))
    if kind ~= 'openDir' and #o.filters > 0 then
        local lines = {}
        for index, filter in ipairs(o.filters) do
            lines[index] = table.concat(filter.patterns, ' ') .. '|' .. filter.name
        end
        add(quote(table.concat(lines, '\n')))
    end
    return table.concat(parts, ' ')
end

local function appleString(text)
    return '"' .. tostring(text):gsub('\\', '\\\\'):gsub('"', '\\"') .. '"'
end

local function osascript(kind, o)
    local script
    local location = o.directory
            and (' default location (POSIX file ' .. appleString(o.directory) .. ')')
        or ''
    local prompt = ' with prompt ' .. appleString(o.title)
    if kind == 'input' then
        script = 'text returned of (display dialog '
            .. appleString(o.description)
            .. ' default answer '
            .. appleString(o.text)
            .. (o.password and ' with hidden answer' or '')
            .. ' with title '
            .. appleString(o.title)
            .. ')'
    elseif kind == 'openDir' then
        script = 'POSIX path of (choose folder' .. prompt .. location .. ')'
    elseif kind == 'saveFile' then
        script = 'POSIX path of (choose file name'
            .. prompt
            .. (o.filename and (' default name ' .. appleString(o.filename)) or '')
            .. location
            .. ')'
    else
        local types = Filters.extensions(o.filters)
        local typeList = ''
        if types then
            local quoted = {}
            for index, extension in ipairs(types) do
                quoted[index] = appleString(extension)
            end
            typeList = ' of type {' .. table.concat(quoted, ', ') .. '}'
        end
        local choose = 'choose file' .. prompt .. typeList .. location
        if kind == 'openFiles' then
            script = 'set chosen to ('
                .. choose
                .. ' with multiple selections allowed)\n'
                .. 'set out to ""\nrepeat with item_ in chosen\n'
                .. 'set out to out & POSIX path of item_ & linefeed\nend repeat\nreturn out'
        else
            script = 'POSIX path of (' .. choose .. ')'
        end
    end
    return 'osascript -e ' .. quote(script)
end

local NOTIFY_ICONS =
    { info = 'dialog-information', warning = 'dialog-warning', error = 'dialog-error' }

local function notification(os, o)
    if os == 'OSX' then
        return 'osascript -e '
            .. quote(
                'display notification '
                    .. appleString(o.message)
                    .. ' with title '
                    .. appleString(o.title)
            )
    end
    return 'notify-send -u '
        .. (o.type == 'error' and 'critical' or 'normal')
        .. ' -i '
        .. NOTIFY_ICONS[o.type]
        .. ' -- '
        .. quote(o.title)
        .. ' '
        .. quote(o.message)
end

-- The candidate command lines for `kind` ('openFile', 'openFiles', 'openDir', 'saveFile', 'input'
-- or 'notify') on `os` ('Linux' or 'OSX'), as a list of { tool = name, command = line }.
function Posix.commands(kind, options, os)
    if kind == 'notify' then
        return {
            {
                tool = os == 'OSX' and 'osascript' or 'notify-send',
                command = notification(os, options),
            },
        }
    end
    if os == 'OSX' then
        return { { tool = 'osascript', command = osascript(kind, options) } }
    end
    return {
        { tool = 'zenity', command = zenity(kind, options) },
        { tool = 'kdialog', command = kdialog(kind, options) },
    }
end

-- Runs the first installed tool. Returns the lines it printed ({} when the player cancelled) or nil
-- and a reason when none is installed.
function Posix.run(kind, options, os)
    local candidates = Posix.commands(kind, options, os)
    for _, candidate in ipairs(candidates) do
        if Shell.exists(candidate.tool) then
            return Shell.lines(Shell.run(candidate.command))
        end
    end
    local names = {}
    for index, candidate in ipairs(candidates) do
        names[index] = candidate.tool
    end
    return nil, 'None of these programs is installed: ' .. table.concat(names, ', ')
end

return Posix
