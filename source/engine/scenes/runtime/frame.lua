-- The start of a frame that every scene runtime (Host and Game) shares: frame times, the focus
-- gate and what runs in wall time. The runtime then runs the scene's `update` and its own engine
-- stages (input, cameras, audio), which differ between the two.
local Frame = {}

function Frame.install(class)
    -- Records the frame times; returns the wall-clock delta and whether the window is focused.
    -- An unfocused frame runs only the scene's `update`: the HUD, input, camera and audio work
    -- waits, and the scene decides what else to skip with `scene.focused`.
    function class:beginFrame(dt, realDt)
        local wallDt = realDt or dt
        -- Wall-clock frame time for throttles (Animator.poseRate) that ignore TimeScale.
        self.world.frameRealDelta = wallDt
        self.time:begin(dt, wallDt)
        return wallDt, self.focused ~= false
    end

    -- Focused frames: what moves in wall time and so must not slow with TimeScale. The scene's
    -- own World2D (scrolling, video) and the UI of billboards, which has no scene to step it.
    function class:updateWallTime(wallDt, dt)
        self.time:advance()
        self._ui:update(wallDt, dt)
        for _, board in ipairs(self.world.billboards) do
            board.ui:advance(wallDt)
        end
    end
end

return Frame
