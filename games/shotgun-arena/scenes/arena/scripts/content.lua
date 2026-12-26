-- What the scene is made of. Builds the world, the player, the weapon, the effects and the screen,
-- wires them together through the event bus, and returns the scene state that main.lua hands to the
-- systems. Nothing else in the project builds nodes at start-up: to add a feature, add a module and
-- construct it here.
local Content = {}
Content.__index = Content

function Content.create(scene)
    local world = scene.root:find('World3D')
    local events = GameEvents.new()
    local self = setmetatable({
        scene = scene,
        world = world,
        world2D = world:find('World2D'),
        events = events,
        -- One unit is one meter. `interpolate` draws moving bodies between the fixed physics
        -- steps, so motion is smooth at any frame rate.
        physics = scene:createPhysics3D({ unitsPerMeter = 1, interpolate = true }),
    }, Content)

    Settings.load(scene)
    self.environment = Atmosphere.apply(world)
    Settings.apply(self)
    ArenaBuilder.build(world)
    self.targets = TargetField.new(world, events)
    self.lamps = Lamps.new(world)

    self.look = PlayerLook.new(Config.player.spawnYaw, 0)
    self.player = PlayerBody.new(world, self.physics, events)
    self.camera = PlayerCamera.new(world, events)
    self.controls = PlayerControls.new(scene, self.look)

    self.weapon = Shotgun.new(events)
    self.viewmodel = Viewmodel.new(world, self.camera, events)
    self.flashlight = Flashlight.new(self)
    self.combat = Combat.new(self.physics, events, self.player.node.physics)
    self.aim = function()
        return self.camera.eye, self.camera:aimYaw(), self.camera:aimPitch()
    end

    self.effects = Effects.new(self)
    self.sound = Sfx.new(self)
    self.interface = Hud.new(self)
    self.tutorial = Tutorial.new(self)
    self.menu = MainMenu.new(self)
    -- The menu opens first; scripted runs (SHOTGUN_SCRIPT) start straight in the arena.
    self.started = os.getenv('SHOTGUN_SCRIPT') ~= nil
    if not self.started then
        self.menu:show(true)
    end
    if self.controls.touch then
        self.touchControls = TouchControls.new(scene, self.look)
    end
    -- A lost or refused connection brings the menu back with the reason.
    events:on('netDisconnected', function(reason)
        self.dropped = reason or 'no answer'
    end)
    self.autopilot = Autopilot.create(self)
    return self
end

-- Pointer events reach the scene state before the screen widgets: the controls take the mouse here.
function Content:pointerpressed(id, x, y)
    if self.tutorial and self.tutorial:pointerpressed() then
        return
    end
    self.controls:pointerpressed(id, x, y)
end

function Content:pointermoved(id, x, y, dx, dy)
    self.controls:pointermoved(id, dx, dy)
end

-- Starts a room. options: host (true to run the server here), address and port to join, name.
function Content:startRoom(options)
    self:leaveRoom()
    local address, port = options.address, options.port
    if options.host then
        local ok, rules = pcall(function()
            return NetRules.new({
                port = port,
                name = options.roomName or (options.name .. "'s room"),
                maxPlayers = options.maxPlayers or 8,
                spawns = Config.player.spawns,
                health = Config.player.maxHealth,
            }):start()
        end)
        if not ok then
            katsa.log.write('warn', 'Could not host a room: ' .. tostring(rules))
            return false
        end
        self.server = rules
        address = '127.0.0.1'
    end
    self:resetPlayer()
    self.net = NetClient.new(self, { address = address, port = port, name = options.name })
    self.netHud = NetHud.new(self, self.net)
    return true
end

function Content:leaveRoom()
    if self.netHud then
        self.netHud:release()
        self.netHud = nil
    end
    if self.net then
        self.net:release()
        self.net = nil
    end
    if self.server then
        self.server:stop()
        self.server = nil
    end
end

-- Puts the player back at the start with a full magazine.
function Content:resetPlayer()
    self.look.yaw, self.look.pitch = Config.player.spawnYaw, 0
    self.player:respawn()
    self.weapon.ammo, self.weapon.state = Config.shotgun.capacity, 'ready'
    self.events:emit('ammoChanged', self.weapon.ammo)
end

function Content:release()
    self:leaveRoom()
    self.flashlight:release()
    self.targets:release()
    self.effects:release()
    self.events:release()
end

return Content
