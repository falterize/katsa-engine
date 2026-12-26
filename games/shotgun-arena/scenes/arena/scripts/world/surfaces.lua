-- The materials of the arena: a texture, how many meters one repeat covers and a tint. Textures are
-- drawn with crisp texels to match the low-poly look of the weapon.
local Surfaces = { className = 'Surfaces' }

Surfaces.list = {
    floor = { map = 'shared://textures/floor.png', tile = 4, tint = { 1, 1, 1 } },
    concrete = { map = 'shared://textures/concrete.png', tile = 5, tint = { 1, 1, 1 } },
    orange = { map = 'shared://textures/gridOrange.png', tile = 4, tint = { 1, 1, 1 } },
    blue = { map = 'shared://textures/gridBlue.png', tile = 4, tint = { 1, 1, 1 } },
    grey = { map = 'shared://textures/gridGrey.png', tile = 4, tint = { 1, 1, 1 } },
    hazard = { map = 'shared://textures/hazard.png', tile = 2, tint = { 1, 1, 1 } },
    crateWood = { map = 'shared://textures/crateWood.png', tile = 0, tint = { 1, 1, 1 } },
    crateMetal = { map = 'shared://textures/crateMetal.png', tile = 0, tint = { 1, 1, 1 } },
    target = { map = 'shared://textures/target.png', tile = 0, tint = { 1, 1, 1 } },
}

function Surfaces.get(name)
    return assert(Surfaces.list[name], 'unknown surface ' .. tostring(name))
end

return Surfaces
