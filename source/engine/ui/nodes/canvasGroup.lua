local Node = require('../../nodes')

local CanvasGroup = Node.define('CanvasGroup', 'Frame')
-- Layout reads this: the group's own rectangle is a hard limit for ignoring descendants.
CanvasGroup.canvasGroup = true

function CanvasGroup.initialize(self)
    self.zIndex = self.zIndex or 0
    self.transparency = self.transparency or 0
    self.capture = self.capture == true
end

return CanvasGroup
