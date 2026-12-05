-- `scene.camera` is the world's active Camera3D, never a camera the engine made on its own: a
-- scene creates its cameras in code (`scene.world:addCamera()`), and a scene with none draws
-- no 3D at all. Reading gives the active camera (nil without one); assigning a camera makes it
-- the active one, like `world:setCamera`.
local CameraAlias = {}

-- Makes `Class` (whose instances hold `world`) expose the `camera` property.
function CameraAlias.install(Class)
    function Class.__index(self, key)
        if key == 'camera' then
            local world = rawget(self, 'world')
            return world and world.activeCamera
        end
        return Class[key]
    end

    function Class.__newindex(self, key, value)
        if key == 'camera' then
            if value ~= self.world.activeCamera then
                self.world:setCamera(value)
            end
            return
        end
        rawset(self, key, value)
    end
end

return CameraAlias
