local ipairs = require('../../math.array').ipairs

-- What the two matrix dialogs (interaction groups, shader layers) have in common: a live-edit popup
-- whose buttons read Done / Close, and the buttons of its body.
local MatrixDialog = {}

-- Opens the popup (`key` names it). Edits apply as they are made, so Apply / Cancel become
-- Done / Close.
function MatrixDialog.open(workspace, key)
    local Popup = require('source.engine.editor.panels.popup')
    if workspace.popup then
        workspace.popup:close(true)
    end
    workspace.selected = workspace.selected or workspace.scene.world._node
    local popup = Popup.new(workspace, { key = key, kind = 'string', value = '', readOnly = true })
    workspace.popup = popup
    popup.message.text = 'Live edits; each matrix is symmetric.'
    for _, node in ipairs(popup.panel.children) do
        if node.text == 'Apply' then
            node.text = 'Done'
        elseif node.text == 'Cancel' then
            node.text = 'Close'
        end
    end
    return popup
end

-- A button in the popup body; `x` and `width` are fractions of the row. An action that raises
-- shows its message instead of closing the dialog.
function MatrixDialog.button(popup, text, x, y, width, fn, enabled)
    local node = popup.ui:labelButton({
        position = { x, 4, 0, y },
        size = { width, -8, 0, 34 },
        text = text,
        fontSize = 12,
        textScaled = true,
        maxTextSize = 12,
        enabled = enabled ~= false,
        backgroundColor = { 0.09, 0.16, 0.23 },
    }, popup.body)
    node:connect('press', function()
        local ok, err = pcall(fn)
        if not ok then
            popup.message.text = tostring(err)
        end
    end)
    return node
end

return MatrixDialog
