-- katsa.window.showMessageBox: a system dialog that blocks until it is answered.
--   katsa.window.showMessageBox(title, message, type, attachToWindow) -> shown (boolean)
--   katsa.window.showMessageBox(title, message, buttons, type, attachToWindow, enter, escape)
--       -> index of the pressed button (nil when it could not be shown or was closed)
-- `type` is 'info' (default), 'warning' or 'error'; `buttons` is a list of labels; `enter` and
-- `escape` are button indexes the Return and Escape keys answer.
local MessageBox = {}

local KINDS = { info = 0x40, warning = 0x20, error = 0x10 }

function MessageBox.show(platform, title, message, ...)
    local first = ...
    local buttons, kind, attach, enter, escape
    if type(first) == 'table' then
        buttons, kind, attach, enter, escape = ...
        assert(#buttons > 0, 'A message box with buttons needs at least one label')
    else
        kind, attach = ...
    end
    kind = kind or 'info'
    assert(KINDS[kind], "The message box type must be 'info', 'warning' or 'error'")
    local result = platform:showMessageBox(
        tostring(title),
        tostring(message),
        KINDS[kind],
        buttons,
        attach ~= false,
        enter,
        escape
    )
    -- The program stood still while the box was open: that time is not a frame.
    katsa.timer.step()
    return result
end

return MessageBox
