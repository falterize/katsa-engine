-- Every tunable number of the game in one place. Server and client code share this file, so the
-- two sides can never disagree about how a weapon or a body behaves. Pure data: no nodes, no
-- engine calls.
local Config = { className = 'Config' }

Config.player = {
    height = 1.8, -- meters, the capsule
    maxHealth = 100,
    radius = 0.38,
    eyeHeight = 1.62, -- from the feet
    walkSpeed = 7.5, -- meters per second
    sprintSpeed = 12.5,
    groundAcceleration = 80, -- speed change per second on the ground
    airAcceleration = 16,
    jumpSpeed = 8.6,
    coyoteTime = 0.12, -- seconds after leaving a ledge in which a jump still works
    jumpBuffer = 0.14, -- seconds a jump press is remembered before landing
    maxSlope = 50, -- the steepest walkable slope, in degrees
    groundTolerance = 0.25, -- how far below the feet still counts as ground
    fallLimit = -30, -- below this height the player respawns
    spawn = { 0, 2, -22 },
    spawnYaw = 0,
    -- Where players (re)appear in a room: x, y, z and the yaw that faces the middle of the arena.
    spawns = { { 0, 2, -22, 0 }, { -20, 2, -6, 73 }, { 20, 2, -6, 287 }, { -20, 2, 24, 140 }, { 20, 2, 24, 220 }, { 0, 2, 28, 180 } },
}

Config.look = {
    mouseSensitivity = 0.11, -- degrees per pixel
    stickSpeed = 180, -- degrees per second at full deflection
    minPitch = -89,
    maxPitch = 89,
}

Config.camera = {
    baseFov = 92, -- fast shooters want a wide lens
    sprintFov = 8, -- added while sprinting
    adsFov = 60, -- the field of view when aiming down the sights
    shotFov = 5, -- kick added by every shot, decays at once
    landingFov = -3,
    near = 0.04,
    far = 600,
    bobFrequency = 1.55, -- cycles per meter walked
    bobAmplitude = 0.035,
    swayTilt = 1.6, -- degrees of roll when strafing
}

Config.shotgun = {
    capacity = 6,
    pellets = 10,
    spread = 4.2, -- degrees, cone half angle
    adsSpread = 0.55, -- the share of the spread left when fully aimed
    range = 70, -- meters
    pelletSpeed = 160, -- meters per second: pellets are real projectiles, not instant rays
    pelletGravity = 5, -- meters per second squared: they drop a little over distance
    pelletStep = 1 / 120, -- longest slice of time simulated at once, seconds
    pelletDamage = 12,
    fireInterval = 0.12, -- seconds between a trigger pull and the next possible one
    pumpTime = 0.52, -- the pump cycle that follows every shot
    shellTime = 0.42, -- one shell loaded
    reloadStartTime = 0.35,
    reloadEndTime = 0.3,
    recoilKick = 3.4, -- degrees of pitch added per shot
    recoilYaw = 0.9, -- random sideways kick, degrees
    impulse = 2.2, -- push on a dynamic body per pellet
}

Config.effects = {
    shakeDecay = 1.8, -- trauma lost per second
    shotTrauma = 0.55,
    landTrauma = 0.3,
    hitStop = 0, -- seconds of slow motion on a kill (0 = off)
    decalLife = 14, -- seconds a bullet hole stays
    decalPool = 64,
    tracerPool = 40,
    shellPool = 10,
}

return Config
