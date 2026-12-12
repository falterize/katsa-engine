-- Lifecycle only: what the scene builds and what it updates every frame lives in `scripts`.
local Scene = {}

function Scene.create(scene, context)
    return context:require('scripts.game').create(scene, context)
end

function Scene.update(game, dt)
    game:update(dt)
end

function Scene.destroy(game)
    game:destroy()
end

return Scene
