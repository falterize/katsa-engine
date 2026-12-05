-- `scene.camera` is the world's current Camera3D, never a camera the engine made on its own: a
-- scene creates its camera like any node and sets `World3D.currentCamera`; a scene with none draws
-- no 3D at all. Reading gives the current camera (nil without one); it cannot be assigned, set
-- `World3D.currentCamera` instead.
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
            error('scene.camera is read-only: set World3D.currentCamera', 2)
        end
        rawset(self, key, value)
    end
end

return CameraAlias
