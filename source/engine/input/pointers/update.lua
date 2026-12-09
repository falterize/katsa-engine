local pairs = require('../../math.array').pairs
-- Per-frame input work: hover, capture validation, text focus. Installed on Input.
local Capture = require('./uiCapture')
local Update = {}

function Update.install(Input)
    function Input:update(dt)
        self:flushHover()
        for id, c in pairs(self.captures) do
            if
                c.node
                and (
                    not require('source.engine.ui').canInteract(c.node)
                    or c.billboard and not c.billboard.drawable
                )
            then
                if
                    c.scroll
                    and (not c.billboard or c.billboard.drawable)
                    and require('source.engine.ui').canInteract(c.scroll)
                then
                    c.node.ui:pointer(c.node, 'cancel', 0, 0, id)
                    c.node = c.scroll
                    c.pendingPress = false
                    local x, y = Capture.point(c, c.lastX, c.lastY)
                    c.node.ui:pointer(c.node, 'press', x or 0, y or 0, id)
                else
                    c.node.ui:pointer(c.node, 'cancel', 0, 0, id)
                    self.captures[id] = nil
                end
            end
        end
        local focused = require('source.engine.ui.widgets.textFocus').current
        if focused and not require('source.engine.ui').canInteract(focused) then
            focused:blur()
            focused = nil
        end
        if focused and not self._typing then
            self:control('typing')
        end
        self._typing = focused ~= nil
        if focused or self.scene.consume and self.scene:consume('blocksInput') then
            self:control('blocked')
            return
        end
        self:control('update', dt)
    end
end

return Update
