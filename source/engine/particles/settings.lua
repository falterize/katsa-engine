local Settings = {}

-- Emitter properties that hold one vector of the system's dimension (2 or 3 numbers).
Settings.vectorKeys = {
    'direction',
    'shapeSize',
    'acceleration',
    'gravity',
    'attractionPoint',
    'axisRight',
    'axisUp',
}

function Settings.create(dimension)
    return {
        _settingsKind = 'Particles',
        wind = dimension == 2 and { 0, 0 } or { 0, 0, 0 },
        maxParticles = 4096,
        collisionBudget = 64,
        fixedDelta = 1 / 60,
        maxSteps = 4,
    }
end
return Settings
