-- The system dialogs of katsa.window (file, text input and message box with your own buttons),
-- named after the Godot DisplayServer calls they mirror.
local Dialogs = {}

-- Godot's DisplayServer.file_dialog_show: a native file dialog that answers through `callback(ok,
-- paths, filterIndex)`. `mode` is 'openFile', 'openFiles', 'openDir', 'openAny' or 'saveFile';
-- `filters` are Godot strings such as '*.png, *.jpg ; Images'. The call blocks until the dialog
-- closes; the callback is optional, the paths (a list, empty when cancelled) are also returned.
local function fileDialogShow(title, directory, filename, showHidden, mode, filters, callback)
    local paths, index = require('source.katsa.dialog').pickFiles({
        title = title,
        directory = directory ~= '' and directory or nil,
        filename = filename ~= '' and filename or nil,
        showHidden = showHidden,
        mode = mode,
        filters = filters,
    })
    katsa.timer.step()
    if callback then
        callback(paths ~= nil and #paths > 0, paths or {}, index or 0)
    end
    return paths, index
end

-- Godot's DisplayServer.dialog_input_text: asks for a line of text in a system dialog. Answers
-- through `callback(text)` and returns the text; nil when cancelled or unavailable.
local function dialogInputText(title, description, existingText, callback, password)
    local text, reason = require('source.katsa.dialog').inputText({
        title = title,
        description = description,
        text = existingText,
        password = password,
    })
    katsa.timer.step()
    if callback and text ~= nil then
        callback(text)
    end
    return text, reason
end

-- Godot's DisplayServer.dialog_show: a message box with your own buttons; `callback(index)` gets
-- the 1-based number of the pressed button. Returns it too.
local function dialogShow(Window, title, description, buttons, callback)
    local index = Window.showMessageBox(title, description, buttons, 'info')
    if callback and index then
        callback(index)
    end
    return index
end

-- Adds the dialog functions to the katsa.window table.
function Dialogs.install(Window)
    Window.fileDialogShow = fileDialogShow
    Window.dialogInputText = dialogInputText
    -- Shows a dialog described by a table (message box, file or folder picker, colour or input
    -- dialog) and returns what the user chose. Prefer the helpers in katsa.dialog for the common
    -- cases.
    function Window.dialogShow(...)
        return dialogShow(Window, ...)
    end
end

return Dialogs
