-- Frame times of one scene, read as `scene.time`. Scenes read them from here instead of receiving
-- two positional deltas, so wall time and simulation time cannot be swapped by mistake.
local SceneTime = {}
SceneTime.__index = SceneTime

-- elapsed / delta: simulation time, scaled by the application clock and the world's TimeScale (the
-- `dt` of `update` and `update3D`). unscaledElapsed / unscaledDelta: wall-clock time, for what must
-- not slow down or stop with TimeScale (network timeouts, UI motion, voice capture).
function SceneTime.new()
    return setmetatable({ elapsed = 0, delta = 0, unscaledElapsed = 0, unscaledDelta = 0 }, SceneTime)
end

-- Sets this frame's deltas once, before any hook runs. Only `elapsed` accumulates the simulation
-- delta: a focused frame advances it, an unfocused one does not.
function SceneTime:begin(delta, unscaledDelta)
    self.delta = delta
    self.unscaledDelta = unscaledDelta
    self.unscaledElapsed = self.unscaledElapsed + unscaledDelta
end

function SceneTime:advance()
    self.elapsed = self.elapsed + self.delta
end

return SceneTime
