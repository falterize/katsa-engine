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

    self.environment = Atmosphere.apply(world)
    ArenaBuilder.build(world)
    self.targets = TargetField.new(world, events)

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
    if self.controls.touch then
        self.touchControls = TouchControls.new(scene, self.look)
    end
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

function Content:release()
    self.flashlight:release()
    self.targets:release()
    self.effects:release()
    self.events:release()
end

return Content
