-- The scene's lifecycle. `scripts/content.lua` builds the scene; the systems in `systems/` run it
-- every frame, in the order of SYSTEMS (systems not listed run after them, by name).
local Scene = {}

local SYSTEMS = {
    simulation = { order = 10 },
}

function Scene.create(scene, context)
    local state = require('scene.scripts.content').create(scene)
    scene.systems:discover(context, state, SYSTEMS)
    return state
end

function Scene.update(state, dt)
    local scene = state.scene
    scene.systems:update(dt)
    -- The worlds stand still while the window has no focus.
    if scene.focused then
        scene.systems:update3D(scene.time:scaled(state.world))
        scene.systems:update2D(scene.time:scaled(state.world2D))
    end
end

function Scene.destroy(state)
    state.scene.systems:release()
    state:release()
end

return Scene
