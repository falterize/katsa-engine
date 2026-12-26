-- Compiles engine and user shaders through the composer.
--
-- Programs.compile('assets/shaders/engine/world.glsl', {
--     shaders = { userShader },          -- parsed with Programs.parse
--     defines = { KATSA_SOLID = true },
--     constants = { skinEnabled = false },
-- })
-- returns the native shader and the composed program (uniform metadata, modes, flags).
-- Compile errors are reported against the authored files, not the composed text.
local Composer = require('./composer')
local unpack = require('../../math.array').unpack

local Programs = {}

-- Reads and parses one user shader file. `kind` limits the accepted shader_type.
function Programs.parse(path, kind)
    return Composer.user(path, { kind = kind })
end

-- Parses shader source held in memory (tests, generated shaders).
function Programs.parseText(text, label, kind)
    return Composer.parseText(text, label, { kind = kind })
end

function Programs.compile(template, options)
    local program = Composer.build(template, options)
    local ok, shader = pcall(katsa.graphics.newShader, program.source)
    if not ok then
        error(template .. ': ' .. Composer.explain(program, shader), 0)
    end
    return shader, program
end

-- Runs `build(...)` (parsing or compiling a user shader). A broken user shader must not stop the
-- game: on an error the message, which names the authored file and line, goes to the error journal
-- of `resources` blamed on `node`, and the result is false, so the caller draws without that
-- shader. Callers cache the false, which reports a broken file once; a changed shader file restarts
-- the scene (hot reload), which starts the caches afresh.
function Programs.attempt(resources, node, build, ...)
    local result = { pcall(build, ...) }
    if result[1] then
        return unpack(result, 2)
    end
    local journal = resources and resources.store and resources.store.journal
    if journal then
        journal:record('Shaders', result[2], node, node and node.shaderPath)
    else
        katsa.log.error(tostring(result[2]), 'Shaders', true)
    end
    return false
end

return Programs
