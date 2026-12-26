-- Opens the main menu and photographs the logo arriving, flying to its place and hanging there.
local S = {}
function S.drive(pilot, command, dt, look, state) end
function S.update(pilot, dt, state)
    local f = pilot.frame
    if f == 1 then
        state.started = false
        state.menu:show(true)
    end
    if f == 4 then pilot:shot('m1_arrive') end
    if f == 16 then pilot:shot('m2_blur') end
    if f == 34 then pilot:shot('m3_fly') end
    if f == 80 then pilot:shot('m4_menu') end
    if f == 90 then state.menu.screen, state.menu.selected = 'join', 1; state.menu:startBrowser(true) end
    if f == 110 then pilot:shot('m5_join') end
    if f == 112 then katsa.quit() end
end
return S
