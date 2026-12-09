-- Frame times of one scene, read as `scene.time`. Scenes read them from here instead of receiving
-- two positional deltas, so wall time and simulation time cannot be swapped by mistake.
local Clock = require('../world.clock')

local SceneTime = {}
SceneTime.__index = SceneTime

-- delta / elapsed: application time, already scaled by the application clock (pause and
-- `manager.time.scale`); `delta` is the `dt` of the scene's `update` hook. The clocks of the worlds
-- stay independent: `scaled(world)` applies a World3D's TimeScale for the scene's own 3D work,
-- while a World2D applies its own TimeScale inside (`updatePhysics`, its UI), so 2D code is handed
-- the plain `delta`.
-- unscaledDelta / unscaledElapsed: wall-clock time, for what must not slow down or stop (network
-- timeouts, UI motion, voice capture).
function SceneTime.new()
    return setmetatable({ elapsed = 0, delta = 0, unscaledElapsed = 0, unscaledDelta = 0 }, SceneTime)
end

-- Sets this frame's deltas once, before the hook runs.
function SceneTime:begin(delta, unscaledDelta)
    self.delta = delta
    self.unscaledDelta = unscaledDelta
    self.unscaledElapsed = self.unscaledElapsed + unscaledDelta
end

-- A focused frame advances `elapsed`; an unfocused one does not.
function SceneTime:advance()
    self.elapsed = self.elapsed + self.delta
end

-- This frame's delta for one world: `delta * world.timeScale`. `world` is a World3D or World2D
-- node; the only place where a world's TimeScale is applied to the scene delta.
function SceneTime:scaled(world)
    return Clock.delta(world, self.delta)
end

return SceneTime
