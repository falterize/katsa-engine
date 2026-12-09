local Application = require('game.runtime.application')

local Tests = {}

-- Every Lua file below a folder, as paths.
local function files(folder, found)
    local FS = katsa.filesystem
    for _, name in ipairs(FS.getDirectoryItems(folder)) do
        local path = folder .. '/' .. name
        if FS.getInfo(path, 'directory') then
            files(path, found)
        elseif name:match('%.lua$') then
            found[#found + 1] = path
        end
    end
    return found
end

function Tests.run(tester)
    local FS = katsa.filesystem
    tester:check(
        not FS.getInfo('source/runtime') and not FS.getInfo('source/devtools'),
        'The engine has no runtime or devtools folder: the project supplies them'
    )
    local offenders = {}
    for _, path in ipairs(files('source', {})) do
        local text = FS.read(path)
        if text:find("require%('game%.") or text:find('require%("game%.') then
            offenders[#offenders + 1] = path
        end
    end
    tester:check(#offenders == 0, 'Nothing under source/ requires the project: ' .. #offenders)

    local full = Application.new(tester.manager, 'physics2D')
    full:load()
    tester:check(
        full.input.controller and full.controls and full:module('freeCamera') and full.pauseMenu,
        'The project module list gives a scene touch controls, the camera buttons and a pause menu'
    )
    full:release()

    -- A scene that lists no input modules: pointers and keys still route, nothing else exists.
    local bare = Application.new(tester.manager, 'physics2D', { modules = {} })
    bare:load()
    tester:check(
        bare.input.controller == nil and bare.controls == nil and bare.pauseMenu == nil,
        'Game creates no controls or pause menu of its own'
    )
    local ok = pcall(function()
        bare.input:press('finger', 10, 10)
        bare.input:move('finger', 12, 10, 2, 0)
        bare.input:release('finger', 12, 10)
        bare:keypressed('escape')
        bare.input:update(1 / 60)
    end)
    tester:check(ok, 'An Input without a controller takes pointers and keys')
    bare:release()
end

return Tests
