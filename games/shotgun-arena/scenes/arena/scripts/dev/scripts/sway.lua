-- Turns the view right, then up, and prints where the muzzle is on screen: the gun must lag behind
-- (right turn: muzzle moves LEFT on screen; looking up: muzzle moves DOWN).
local S = {}
local base
function S.drive(pilot, command, dt, look, state)
    local f = pilot.frame
    if f >= 20 and f < 30 then look:turn(2.5, 0) end
    if f >= 50 and f < 60 then look:turn(0, -2) end -- dy<0 looks up
end
function S.update(pilot, dt, state)
    local f = pilot.frame
    local x, y, d = state.camera.node:project(state.viewmodel:muzzlePosition())
    if f == 18 then base = { x, y } end
    if f >= 16 and f <= 70 and f % 2 == 0 then
        print(string.format('SWAY f=%d x=%.0f y=%.0f yaw=%.0f pitch=%.0f', f, x or -1, y or -1, state.look.yaw, state.look.pitch))
    end
    if f == 16 then pilot:shot('s0_rest') end
    if f == 24 then pilot:shot('s1_turning') end
    if f == 44 then pilot:shot('s2_turned') end
    if f == 62 then pilot:shot('s3_up') end
    if f % 4 == 0 and f >= 16 and f <= 64 then
        local c, r, p = state.camera.node:getWorldTransform(), state.camera.rig:getWorldTransform(), state.viewmodel.pivot:getWorldTransform()
        local function fmt(t) return string.format('%.1f,%.1f,%.1f', t[1], t[2], t[3]) end
        print(string.format('POSE f=%d cam rot=%s pos=%s | rig rot=%s pos=%s | pivot rot=%s pos=%s', f, fmt(c.rotation), fmt(c.position), fmt(r.rotation), fmt(r.position), fmt(p.rotation), fmt(p.position)))
    end
    if f == 72 then katsa.quit() end
end
return S
