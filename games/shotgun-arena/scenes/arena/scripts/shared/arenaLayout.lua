-- The test arena as data: solid blocks and where targets stand. Pure tables, so a dedicated
-- server can read the same file to build collision without any rendering code.
--
-- Blocks:  { name, position = {x, y, z}, size = {x, y, z}, rotation = {pitch, yaw, roll},
--            surface = 'concrete' }       (surfaces are defined in world/surfaces.lua)
-- Targets: { kind, position = {x, y, z}, ... }   (kinds are defined in world/targetKinds.lua)
local Layout = { className = 'ArenaLayout' }

local blocks = {}
local function block(name, position, size, surface, rotation)
    blocks[#blocks + 1] = {
        name = name,
        position = position,
        size = size,
        surface = surface,
        rotation = rotation or { 0, 0, 0 },
    }
end

local W, H = 70, 12 -- arena width/depth and wall height

-- The ground and the four walls.
block('Floor', { 0, -0.5, 0 }, { W, 1, W }, 'floor')
block('WallNorth', { 0, H / 2, W / 2 + 0.5 }, { W + 2, H, 1 }, 'concrete')
block('WallSouth', { 0, H / 2, -W / 2 - 0.5 }, { W + 2, H, 1 }, 'concrete')
block('WallEast', { W / 2 + 0.5, H / 2, 0 }, { 1, H, W }, 'concrete')
block('WallWest', { -W / 2 - 0.5, H / 2, 0 }, { 1, H, W }, 'concrete')

-- The dais in the middle: a ramp from the south, a flat top to shoot from.
block('Dais', { 0, 0.6, 8 }, { 16, 1.2, 14 }, 'orange')
block('DaisRamp', { 0, 0.52, -2.3 }, { 8, 0.4, 8.4 }, 'orange', { 8.2, 0, 0 })
block('DaisCoverLeft', { -5, 1.8, 13 }, { 4, 1.2, 0.6 }, 'concrete')
block('DaisCoverRight', { 5, 1.8, 13 }, { 4, 1.2, 0.6 }, 'concrete')

-- Two catwalks along the east and west walls, each with a long ramp up from the south.
for _, side in ipairs({ -1, 1 }) do
    local x = side * 28
    local name = side < 0 and 'West' or 'East'
    block('Catwalk' .. name, { x, 3.75, 11 }, { 9, 0.5, 40 }, 'blue')
    block('CatwalkRamp' .. name, { x, 1.87, -17.7 }, { 7, 0.5, 21.4 }, 'blue', { 10.8, 0, 0 })
    block('CatwalkRail' .. name, { x - side * 4.2, 4.5, 11 }, { 0.4, 1, 40 }, 'hazard')
end

-- Pillars and low cover.
for _, px in ipairs({ -15, 15 }) do
    for _, pz in ipairs({ -6, 20 }) do
        block('Pillar', { px, 5, pz }, { 3, 10, 3 }, 'concrete')
    end
end
block('CoverA', { -10, 0.7, -12 }, { 7, 1.4, 0.8 }, 'concrete')
block('CoverB', { 10, 0.7, -12 }, { 7, 1.4, 0.8 }, 'concrete')
block('CoverC', { 0, 0.7, -14 }, { 3, 1.4, 3 }, 'hazard')
block('StepsA', { -20, 0.4, -20 }, { 5, 0.8, 5 }, 'orange')
block('StepsB', { -20, 0.8, -24.5 }, { 5, 1.6, 4 }, 'orange')
block('StepsC', { 20, 0.4, -20 }, { 5, 0.8, 5 }, 'orange')
block('StepsD', { 20, 0.8, -24.5 }, { 5, 1.6, 4 }, 'orange')

Layout.blocks = blocks

-- Targets. `kind` picks a definition from world/targetKinds.lua.
local targets = {}
local function target(kind, position, extra)
    local entry = extra or {}
    entry.kind, entry.position = kind, position
    targets[#targets + 1] = entry
end

-- The gallery: bullseyes in a row at the north wall.
for i = -3, 3 do
    target('bullseye', { i * 8, 1.7, 31 })
end
-- A mixed crate yard on the left, a metal one on the right.
for _, p in ipairs({ { -12, 0.6, 2 }, { -10.6, 0.6, 2 }, { -11.3, 1.8, 2 }, { -13.4, 0.6, 4.2 } }) do
    target('crateWood', p)
end
for _, p in ipairs({ { 12, 0.6, 2 }, { 13.4, 0.6, 2 }, { 12.7, 1.8, 2 } }) do
    target('crateMetal', p)
end
-- A wall of crates in front of the dais to blow through.
for i = -2, 2 do
    for row = 0, 1 do
        target('crateWood', { i * 1.25, 0.6 + row * 1.2, -8 })
    end
end
-- Crates on the dais and the catwalks.
for _, p in ipairs({ { -4, 2.4, 6 }, { 0, 2.4, 6 }, { 4, 2.4, 6 }, { -3, 3.6, 9 } }) do
    target('crateWood', p)
end
for _, side in ipairs({ -1, 1 }) do
    for z = 6, 26, 5 do
        target('crateMetal', { side * 28, 4.9, z })
    end
end
-- Sliding targets on rails, far enough to need aim.
target('slider', { 0, 2.4, 22 }, { range = 12, speed = 1.1 })
target('slider', { -6, 4.0, 25 }, { range = 9, speed = 1.7, phase = 2 })
target('slider', { 6, 1.4, 17 }, { range = 14, speed = 0.8, phase = 4 })

-- Training dummies: a capsule stands in for another player, so the blood effects can be seen in
-- single player.
for _, p in ipairs({ { -8, 0.9, 16 }, { 8, 0.9, 16 }, { -20, 0.9, 6 }, { 20, 0.9, 6 } }) do
    target('dummy', p)
end

Layout.targets = targets

return Layout
