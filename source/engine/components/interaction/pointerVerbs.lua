-- The pointer verbs shared by Button2D and Button3D. A pointer `id` ('mouse', a touch id, or
-- 'code') presses, then either releases (a `click` follows) or is cancelled (it left the object or
-- turned into a camera drag). Signals: press, release, click, cancel; each gets (button, pointerId, target), the button first like every UI signal.
-- `checked` = true also requires the class's `canActivate()` (radius, visibility, ...), like a
-- player's click; calls from code skip it by default. The class provides `getTarget()`.
local Signals = require('../../nodes.core.signals')
local PointerVerbs = {}

local function alive(self)
    return self.enabled and not self.destroyed and not self._destroying
end

function PointerVerbs.install(Class)
    -- Presses the button for a pointer id (default 'code'), as a finger or the mouse would. Returns
    -- false when it cannot be pressed.
    function Class:pointerDown(id, checked)
        id = id or 'code'
        if not alive(self) or checked and not self:canActivate() then
            return false
        end
        self._held = self._held or {}
        self._held[id] = true
        Signals.emit(self, 'press', self, id, self:getTarget())
        return true
    end

    -- Releases the press of a pointer id (default 'code'); a release over the button fires click.
    -- Returns false when nothing was held.
    function Class:pointerUp(id)
        id = id or 'code'
        if not (self._held and self._held[id]) then
            return false
        end
        self._held[id] = nil
        Signals.emit(self, 'release', self, id, self:getTarget())
        Signals.emit(self, 'click', self, id, self:getTarget())
        return true
    end

    -- Cancels a press that is held by the pointer id (default 'code') without a click. Returns
    -- false when nothing was held.
    function Class:pointerCancel(id)
        id = id or 'code'
        if not (self._held and self._held[id]) then
            return false
        end
        self._held[id] = nil
        Signals.emit(self, 'cancel', self, id, self:getTarget())
        return true
    end

    -- Press and release in one go: emits press, release and click.
    function Class:tap(id, checked)
        return self:pointerDown(id, checked) and self:pointerUp(id)
    end
end

return PointerVerbs
