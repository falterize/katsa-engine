-- Errors say what failed, where, and what they got, so nobody has to guess:
--   * a node that cannot be created names its class and name, and keeps the caller's stack;
--   * a node that cannot be placed names itself (path and class) and the parent;
--   * value checks quote the value they got;
--   * data paths quote the path and the rule it breaks.
local Module = {}

local function newWorld()
    local Resources = require('source.engine.core.resources')
    local World3D = require('source.engine.world.world')
    local world = World3D.new(
        Resources.new(require('validation.tests.fixtures.manifest')),
        require('source.engine.graphics.lighting.defaults').create()
    )
    world:createPhysics({})
    return world
end

local function failure(fn, ...)
    local ok, message = xpcall(fn, require('source.engine.core.util.traceback').handler, ...)
    return not ok and tostring(message) or ''
end

local function has(text, ...)
    for _, part in ipairs({ ... }) do
        if not text:find(part, 1, true) then
            return false
        end
    end
    return true
end

function Module.run(self)
    local world = newWorld()
    local folder = world:create('Folder', { name = 'Props' })
    local body = world:create('Body3D', { name = 'Crate' })
    local hitbox = world:create('Collider3D', { name = 'Hitbox' }, body)
    local message = failure(function()
        hitbox:setParent(folder)
    end)
    self:check(
        has(
            message,
            'Crate/Hitbox (Collider3D)',
            'Props (Folder)',
            'Collider3D requires a Body3D parent'
        ),
        'A node that cannot be placed names itself, its parent and the rule: '
            .. message:match('^[^\n]*')
    )
    self:check(
        has(message, 'errorMessages.lua'),
        '...and the stack reaches the code that made the call'
    )
    message = failure(function()
        world:create('Collider3D', { name = 'Loose' }, folder)
    end)
    self:check(
        has(message, 'Cannot create Collider3D "Loose"', 'Folder "Props"'),
        'A node that cannot be created names its class, its name and the cause: '
            .. message:match('^[^\n]*')
    )
    message = failure(function()
        require('source.engine.core.util.validate').number('fast', 'Body3D.mass')
    end)
    self:check(
        has(message, 'Body3D.mass', 'finite number', 'got string "fast"'),
        'A number check quotes the value it got: ' .. message:match('^[^\n]*')
    )
    message = failure(function()
        require('source.engine.persistence.paths').relative('saves/../secret.json')
    end)
    self:check(
        has(message, 'saves/../secret.json', '".."'),
        'A data path check quotes the path and the rule: ' .. message:match('^[^\n]*')
    )
    local Models = require('source.engine.import.models')
    local path = 'validation/tests/fixtures/models/broken/badIndex.obj'
    message = failure(Models.decode, path, world.resources)
    self:check(
        has(
            message,
            'Cannot import model "' .. path .. '"',
            'line 4 ("f 1 2 7")',
            'position index 7'
        ),
        'A model that cannot be imported names the file, the line and the cause: '
            .. message:match('^[^\n]*')
    )
    message = failure(Models.decode, 'assets/models/missing.fbx', world.resources)
    self:check(
        has(message, 'missing.fbx', 'unsupported format .fbx'),
        'An unsupported model format names the file and the formats that are read'
    )
    local Journal = require('source.engine.debug.log.journal')
    local journal, logged = Journal.new(4), nil
    local log = katsa.log.error
    katsa.log.error = function(text)
        logged = text
    end
    local crate = world:create('Folder', { name = 'Crate' }, folder)
    journal:record('Shaders', 'wave.glsl:5: undeclared name', crate, 'wave.glsl')
    katsa.log.error = log
    self:check(
        has(logged or '', 'Props/Crate (Folder)', 'wave.glsl:5: undeclared name')
            and not (logged or ''):find('wave.glsl: wave.glsl', 1, true),
        'A journal record prints the node path and class with the message: ' .. tostring(logged)
    )
    folder:destroy()
    message = failure(function()
        folder:addTag('x')
    end)
    self:check(
        has(message, 'Props (Folder)', 'destroyed'),
        'A call on a destroyed node names the node: ' .. message:match('^[^\n]*')
    )
    world:release()
end

return Module
