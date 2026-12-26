-- Development automation, off unless the environment says so. `SHOTGUN_SCRIPT=name` runs a scripted
-- player from scripts/dev/scripts/<name>.lua and saves screenshots (`SHOTGUN_SHOTS=folder`), so the
-- game can be exercised and looked at without a person at the keyboard (CI, headless machines).
local Autopilot = { className = 'Autopilot' }
Autopilot.__index = Autopilot

function Autopilot.create(state)
    local name = os.getenv('SHOTGUN_SCRIPT')
    if not name or name == '' then
        return nil
    end
    local script = require('scene.scripts.dev.scripts.' .. name)
    local self = setmetatable({ state = state, frame = 0, script = script, time = 0 }, Autopilot)
    state.controls.scripted = function(command, dt, look)
        self.script.drive(self, command, dt, look, state)
    end
    state.controls.captured = true
    return self
end

function Autopilot:shot(label)
    self.state.scene:capture({ file = (os.getenv('SHOTGUN_SHOTS') or 'shots') .. '/' .. label .. '.png' })
end

function Autopilot:update(dt)
    self.frame = self.frame + 1
    self.time = self.time + dt
    if self.script.update then
        self.script.update(self, dt, self.state)
    end
end

return Autopilot
