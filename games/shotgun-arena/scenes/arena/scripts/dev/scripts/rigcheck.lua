-- A point 10 m ahead on the rig must be at the screen centre, at any yaw and pitch.
local S = {}
function S.drive(pilot, command, dt, look) if pilot.frame == 5 then look.yaw = 35 look.pitch = 20 end end
function S.update(pilot, dt, state)
    if pilot.frame == 8 then
        local probe = state.world:create('Node3D', { position = { 0, 0, 10 } }, state.camera.rig)
        local p = probe:getWorldTransform().position
        local x, y, d = state.camera.node:project(p)
        print(string.format('RIGCHECK screen=(%.0f,%.0f) depth=%.1f', x or -1, y or -1, d or -1))
        local sx, sy = state.scene.window and 0 or 0, 0
        katsa.quit()
    end
end
return S
