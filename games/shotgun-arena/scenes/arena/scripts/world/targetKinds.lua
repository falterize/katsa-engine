-- What each kind of target is: size, surface, toughness, how it moves and how it breaks. Add a kind
-- here and name it in ArenaLayout to get a new target; the Target class reads only this table.
--   body      'Dynamic' (pushed by pellets), 'Static' or 'Kinematic' (moves on a path)
--   debris    colour of the chunks it breaks into
--   respawn   seconds until it comes back
local TargetKinds = { className = 'TargetKinds' }

TargetKinds.list = {
    crateWood = {
        size = { 1.2, 1.2, 1.2 },
        surface = 'crateWood',
        health = 70,
        body = 'Dynamic',
        density = 0.35,
        debris = { 0.72, 0.5, 0.28 },
        respawn = 7,
        score = 10,
        material = 'wood',
    },
    crateMetal = {
        size = { 1.2, 1.2, 1.2 },
        surface = 'crateMetal',
        health = 170,
        body = 'Dynamic',
        density = 0.9,
        debris = { 0.45, 0.62, 0.48 },
        respawn = 9,
        score = 25,
        material = 'metal',
    },
    bullseye = {
        size = { 1.5, 1.5, 0.14 },
        surface = 'target',
        health = 36,
        body = 'Static',
        debris = { 0.92, 0.2, 0.2 },
        respawn = 4,
        score = 15,
        material = 'wood',
        post = true, -- a stand under the board
        flips = true, -- falls backward instead of breaking when destroyed
    },
    dummy = {
        shape = 'Capsule',
        size = { 0.7, 1.8, 0.7 },
        color = { 0.85, 0.3, 0.28 },
        health = 100,
        body = 'Static',
        debris = { 0.7, 0.05, 0.06 },
        respawn = 5,
        score = 40,
        material = 'flesh',
        flips = true,
    },
    slider = {
        size = { 1.5, 1.5, 0.14 },
        surface = 'target',
        health = 48,
        body = 'Kinematic',
        debris = { 0.95, 0.85, 0.2 },
        respawn = 5,
        score = 30,
        material = 'wood',
    },
}

function TargetKinds.get(name)
    return assert(TargetKinds.list[name], 'unknown target kind ' .. tostring(name))
end

return TargetKinds
