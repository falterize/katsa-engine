-- Walks forward, looks at a crate wall, fires, takes screenshots.
local S = {}
function S.drive(pilot, command, dt, look, state)
    local f = pilot.frame
    command.moveZ = f > 30 and f < 90 and 1 or 0
    if f == 100 then look.pitch = -2 end
    command.firePressed = f == 120 or f == 150
    command.fire = command.firePressed
end
function S.update(pilot, dt, state)
    local f = pilot.frame
    if f % 10 == 0 then local p = state.player.node.position print(string.format('F%d dt=%.3f pos %.2f %.2f %.2f grounded=%s', f, dt, p[1], p[2], p[3], tostring(state.player.grounded))) end
    if f == 20 then pilot:shot('a_start') end
    if f == 95 then pilot:shot('b_walk') end
    if f == 123 then pilot:shot('c_fire') end
    if f == 135 then pilot:shot('d_pump') end
    if f == 170 then katsa.quit() end
end
return S
