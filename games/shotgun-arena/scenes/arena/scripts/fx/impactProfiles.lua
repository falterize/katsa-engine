-- What a pellet looks like when it lands on each kind of surface. Pure data: add a material here
-- (and name it in a surface or target kind) to get a new look, no code changes.
--   dust    puffs of smoke: count, colour, size
--   chips   solid fragments: count, colour, speed
--   sparks  glowing streaks: count
--   hole    the decal left behind: 'bullet' | 'metal' | 'blood' | nil
--   ricochet chance of a ricochet whine
local ImpactProfiles = { className = 'ImpactProfiles' }

ImpactProfiles.list = {
    concrete = {
        dust = { count = 3, color = { 0.82, 0.8, 0.75 }, size = 1.0 },
        chips = { count = 5, color = { 0.62, 0.62, 0.64 }, speed = 1.0 },
        sparks = { count = 2 },
        hole = 'bullet',
        ricochet = 0.12,
    },
    tile = {
        dust = { count = 3, color = { 0.7, 0.72, 0.75 }, size = 1.0 },
        chips = { count = 5, color = { 0.5, 0.52, 0.56 }, speed = 1.1 },
        sparks = { count = 1 },
        hole = 'bullet',
        ricochet = 0.1,
    },
    painted = {
        dust = { count = 2, color = { 0.8, 0.7, 0.6 }, size = 0.8 },
        chips = { count = 6, color = { 0.9, 0.55, 0.3 }, speed = 1.1 },
        sparks = { count = 2 },
        hole = 'bullet',
        ricochet = 0.2,
    },
    wood = {
        dust = { count = 2, color = { 0.72, 0.58, 0.4 }, size = 0.8 },
        chips = { count = 8, color = { 0.74, 0.5, 0.28 }, speed = 1.3 },
        sparks = { count = 0 },
        hole = nil,
        ricochet = 0,
    },
    metal = {
        dust = { count = 1, color = { 0.6, 0.62, 0.65 }, size = 0.6 },
        chips = { count = 3, color = { 0.78, 0.85, 0.82 }, speed = 1.4 },
        sparks = { count = 9 },
        hole = 'metal',
        ricochet = 0.55,
    },
    flesh = {
        dust = { count = 2, color = { 0.4, 0.02, 0.03 }, size = 0.45 }, -- a thin red mist
        chips = { count = 34, color = { 0.55, 0.01, 0.03 }, speed = 1.25, blood = true }, -- spray of drops
        sparks = { count = 0 },
        hole = 'blood',
        ricochet = 0,
    },
}

-- Which profile a block surface uses.
ImpactProfiles.bySurface = {
    floor = 'tile',
    concrete = 'concrete',
    orange = 'painted',
    blue = 'painted',
    grey = 'painted',
    hazard = 'painted',
}

function ImpactProfiles.forSurface(surface)
    return ImpactProfiles.list[ImpactProfiles.bySurface[surface] or 'concrete']
end

return ImpactProfiles
