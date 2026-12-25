-- katsa.dialog: native file dialogs, text prompts and notifications. Named after Godot's
-- DisplayServer calls (file_dialog_show, dialog_input_text); the window-level wrappers live in
-- katsa.window (`fileDialogShow`, `dialogInputText`) and katsa.notification.
--
-- Every call blocks until the player answers. Results: a list of paths or the entered text, an
-- empty list or nil when the player cancelled, and nil plus a reason when the system has no such
-- dialog (a phone, a Linux desktop without zenity or kdialog).
local ffi = require('ffi')
local Filters = require('./filters')
local Posix = require('./posix')

local Dialog = {}

local MODES = { openFile = true, openFiles = true, openDir = true, openAny = true, saveFile = true }

-- The Windows backend and the native handle of the main window (the dialogs belong to it).
local function windowsBackend()
    return require('source.katsa.dialog.windows'), katsa.window.getNativeHandle()
end

local function name()
    return ffi.os
end

local function unsupported()
    local system = require('source.katsa.core.native.native').os()
    return nil, 'There are no native dialogs on ' .. tostring(system)
end

-- Desktop systems only: Android reports itself as Linux to ffi.os.
local function supported()
    local system = name()
    return (system == 'Windows' or system == 'Linux' or system == 'OSX')
        and require('source.katsa.core.native.native').os() ~= 'Android'
end

-- Normalises the options table; `title` and the texts are always strings.
function Dialog.normalize(options)
    options = options or {}
    return {
        title = tostring(options.title or ''),
        description = tostring(options.description or ''),
        text = tostring(options.text or ''),
        password = options.password == true,
        directory = options.directory,
        filename = options.filename,
        showHidden = options.showHidden == true,
        filters = Filters.parse(options.filters),
    }
end

-- options: mode ('openFile', 'openFiles', 'openDir', 'openAny' or 'saveFile'), title, directory,
-- filename, showHidden, filters (Godot's '*.png, *.jpg ; Images' strings).
-- Returns the paths (a list, empty when cancelled) and the 0-based index of the chosen filter.
function Dialog.pickFiles(options)
    options = options or {}
    local mode = options.mode or 'openFile'
    assert(MODES[mode], 'Unknown file dialog mode ' .. tostring(mode))
    if mode == 'openAny' then
        mode = 'openFile'
    end
    if not supported() then
        return unsupported()
    end
    local normal = Dialog.normalize(options)
    local ok, paths, filter
    if name() == 'Windows' then
        local backend, handle = windowsBackend()
        ok, paths, filter = pcall(backend.pick, handle, mode, normal)
    else
        ok, paths, filter = pcall(Posix.run, mode, normal, name())
    end
    if not ok then
        return nil, tostring(paths)
    end
    if paths == nil then
        return nil, filter -- the reason
    end
    return paths, filter or 0
end

-- options: title, description, text (the initial value), password. Returns the entered text, or
-- nil when cancelled, or nil plus a reason when there is no dialog.
function Dialog.inputText(options)
    if not supported() then
        return unsupported()
    end
    local normal = Dialog.normalize(options)
    local ok, result, reason
    if name() == 'Windows' then
        local backend, handle = windowsBackend()
        ok, result = pcall(backend.prompt, handle, normal)
    else
        ok, result, reason = pcall(Posix.run, 'input', normal, name())
        if ok and type(result) == 'table' then
            result = result[1] or nil
        end
    end
    if not ok then
        return nil, tostring(result)
    end
    return result, reason
end

return Dialog
