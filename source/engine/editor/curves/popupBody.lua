-- Shared pieces of the curve popups (goal list and point sequence): emptying the popup body and a
-- labelled button that first commits a pending text edit.
local PopupBody = {}

function PopupBody.clear(popup)
    popup.workspace:cancelEdit()
    popup.focusNode, popup.inputCallback = nil, nil
    while #popup.body.children > 0 do
        popup.body.children[#popup.body.children]:destroy()
    end
end

-- x and width are fractions of the body width; y is in pixels.
function PopupBody.button(popup, text, x, y, width, callback)
    local node = popup.ui:labelButton({
        position = { x, 4, 0, y },
        size = { width, -8, 0, 34 },
        text = text,
        fontSize = 13,
        backgroundColor = { 0.085, 0.135, 0.19 },
    }, popup.body)
    node:connect('press', function()
        if popup.workspace.editing and not popup:commitInput() then
            return
        end
        callback()
    end)
    return node
end

return PopupBody
