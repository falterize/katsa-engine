-- What the scene is made of: physics, the level, the player, its camera and controls, and the
-- screen. `create` returns the scene state that main.lua hands to the systems.
local Content = {}
Content.__index = Content

function Content.create(scene)
    local world = scene.root:find('World3D')
    local self = setmetatable({
        scene = scene,
        world = world,
        world2D = world:find('World2D'),
        -- One unit is one meter. `interpolate` draws moving bodies between the fixed physics
        -- steps, so motion is smooth at any frame rate.
        physics = scene:createPhysics3D({ unitsPerMeter = 1, interpolate = true }),
    }, Content)
    Level.build(world)
    self.player = Player.new(world, self.physics)
    self.camera = PlayerCamera.new(world, self.physics, self.player.body)
    self.controls = PlayerControls.new(scene, self.camera)
    self.interface = Interface.new(self)
    return self
end

-- Pointer events reach the scene state before the screen widgets (see "Pointers and picking" in
-- the manual): the controls take the mouse from here.
function Content:pointerpressed(id, x, y)
    self.controls:pointerpressed(id, x, y)
end

function Content:pointermoved(id, x, y, dx, dy)
    self.controls:pointermoved(id, dx, dy)
end

return Content
