-- Diagnostic probe (not a pass/fail suite): does every part of a car follow the car's Model node
-- when the car is spawned during long frames? Each frame it compares the world translation of the
-- rigid parts (interior, steering wheel, suspension) with the Model root and prints the first
-- frame where one of them is left behind. KATSA_STALE_RUN=<n> lengthens the spawn hitch.
-- KATSA_STALE_DENT=1 also dents and repairs every car in turn while it drives and checks every
-- part (the body too), not only the rigid ones: the case of a body left behind by a moving car.
local Previous = require('validation.tests.versions.v107.physics2D')
local Tests = setmetatable({}, { __index = Previous })
Tests.__index = Tests

local RIGID = { Steering_Wheel = true, Interior = true, Suspension = true }
local SPAWN_AT = 120 -- the second spawn: the player takes over a car
local WATCH = 90
local RUN = tonumber(os.getenv('KATSA_STALE_RUN')) or 0
local DENT = os.getenv('KATSA_STALE_DENT') == '1'

local function watched(part)
    return part and (RIGID[part] or (DENT and not part:match('^Wheel_')))
end

function Tests.new(manager)
    local self = setmetatable(Previous.new(manager), Tests)
    self.frame, self.run, self.bad = 0, RUN, 0
    return self
end

function Tests:update() end

local function hitch(seconds)
    local stop = os.clock() + seconds
    while os.clock() < stop do
    end
end

-- Distance between a part and its Model root, both in world space.
local function offset(part, root)
    local a, b = part:getWorldMatrix(), root:getWorldMatrix()
    local dx, dy, dz = a[4] - b[4], a[8] - b[8], a[12] - b[12]
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function Tests:draw()
    self.frame = self.frame + 1
    local frame = self.frame
    if frame == 1 then
        self.host = require('game.runtime.application').new(self.manager, 'multiplayerCars')
        self.host:load()
        self.session = self.host.state
        self.session:host('Tester', 47980 + math.floor(os.clock() * 100) % 9, { separate = false })
    end
    -- A long frame in the middle of each spawn (the game's own, then the player's car change),
    -- longer every run.
    local lag = (frame < 5 or (frame >= SPAWN_AT and frame < SPAWN_AT + 4))
            and (0.15 + 0.1 * self.run)
        or 0
    local dt = lag > 0 and lag or 1 / 60
    self.host:update(dt, dt)
    self.host:draw()
    if lag > 0 then
        hitch(lag)
    end
    if frame == SPAWN_AT then
        self.session.server.game.bot.sightRadius = 0
        self.session:changeCar()
    end
    for netId, view in pairs(self.session.views) do
        if DENT and view.model and view.model.dents then
            -- Every car is dented for 20 frames, repaired for 20, shifted by its id.
            local phase = (frame + netId * 7) % 40
            if phase == 0 then
                view.model.dents:addImpact({ speed = 20, x = 0, y = 0.5, z = 2, nx = 0, nz = -1 })
                view:markDirty()
            elseif phase == 20 then
                view.model.dents:clear()
                view:markDirty()
            end
        end
        if view.root and view.model then
            -- Drive every car away from its spawn point, so a part left behind shows.
            local model = view.model
            model.x = model.x + 0.15
            if model.rx then
                model.rx = model.rx + 0.15
            end
            for _, node in ipairs(view.root.children or {}) do
                local part = tostring(node.name):match('^Car%d+_(.+)$')
                if watched(part) then
                    self.seen = (self.seen or 0) + 1
                    local gap = offset(node, view.root)
                    if gap > 0.01 then
                        self.bad = self.bad + 1
                        print(
                            ('STALE run %d frame %d: %s is %.2f m from the Model node'):format(
                                self.run,
                                frame,
                                node.name,
                                gap
                            )
                        )
                    end
                end
            end
        end
    end
    local cache = self.session.scene.renderer._frameCache
    if cache and frame > 30 then
        local key = tostring(cache.reason) .. (cache.volatile and ' volatile' or ' reusable')
        self.reasons = self.reasons or {}
        self.reasons[key] = (self.reasons[key] or 0) + 1
    end
    -- What the renderer drew this frame must sit where the node is.
    for _, object in ipairs(self.session.scene.renderer.visible) do
        local part = tostring(object.name):match('^Car%d+_(.+)$')
        if watched(part) then
            local drawn, actual = object.combined or object.matrix, object:getWorldMatrix()
            self.drawn = (self.drawn or 0) + 1
            local gap = math.abs(drawn[4] - actual[4])
                + math.abs(drawn[8] - actual[8])
                + math.abs(drawn[12] - actual[12])
            if gap > 0.5 then
                self.bad = self.bad + 1
                print(
                    ('STALE run %d frame %d: %s drawn %.2f m off'):format(
                        self.run,
                        frame,
                        object.name,
                        gap
                    )
                )
            end
        end
    end
    if frame == SPAWN_AT + WATCH then
        print(
            ('RUN %d: %d nodes and %d drawn parts checked, %d stale'):format(
                self.run,
                self.seen or 0,
                self.drawn or 0,
                self.bad
            )
        )
        for key, count in pairs(self.reasons or {}) do
            print(('frame cache: %s in %d frames'):format(key, count))
        end
        print(self.bad == 0 and 'NO STALE PARTS' or 'STALE PARTS FOUND')
        katsa.event.quit(self.bad == 0 and 0 or 1)
    end
end

return Tests
