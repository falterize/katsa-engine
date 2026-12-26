-- Engine transform check: where does a child offset by +Z land under a rotated parent?
local S = {}
function S.drive() end
function S.update(pilot, dt, state)
    if pilot.frame == 3 then
        local w = state.world
        for _, rot in ipairs({ { 0, 90, 0 }, { 90, 0, 0 }, { -90, 0, 0 }, { 0, 0, 90 } }) do
            local a = w:create('Node3D', { position = { 0, 0, 0 }, rotation = rot })
            local b = w:create('Node3D', { position = { 1, 2, 3 } }, a)
            local t = b:getWorldTransform()
            local c = w:create('Camera3D', { position = { 0, 0, 0 }, rotation = rot })
            local fwd = c.getForward and c:getForward() or nil
            print(string.format('XFORM parent rot={%d,%d,%d} child local (1,2,3) -> world (%.2f,%.2f,%.2f)', rot[1], rot[2], rot[3], t.position[1], t.position[2], t.position[3]))
        end
        katsa.quit()
    end
end
return S
