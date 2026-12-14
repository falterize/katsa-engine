-- The names project code uses without a `require`: the value classes, `Signal`, `Cleanup` and `Geometry`. One table is the
-- whole list, so a new global is one line here (plus its guide entry).
--
-- Engine modules do NOT rely on these globals: they require what they use, so a module still loads
-- on its own (tools, tests, worker threads). Globals are for projects, scenes and prefabs.
local Globals = {}

local registry = {
    CFrame = 'source.engine.math.cframe',
    Cleanup = 'source.engine.core.util.cleanup',
    Color = 'source.engine.math.color',
    Geometry = 'source.engine.graphics.geometry.primitives',
    Signal = 'source.engine.core.signal',
    UDim2 = 'source.engine.math.udim2',
    Vector2 = 'source.engine.math.vector2',
    Vector3 = 'source.engine.math.vector3',
}

-- Global name -> module path (a copy: the list stays private).
function Globals.list()
    local copy = {}
    for name, path in pairs(registry) do
        copy[name] = path
    end
    return copy
end

-- Defines every global in `env` (the global table by default). A global a project already defined
-- stays: the engine never overwrites user code.
function Globals.install(env)
    env = env or _G
    for name, path in pairs(registry) do
        if rawget(env, name) == nil then
            rawset(env, name, require(path))
        end
    end
end

return Globals
