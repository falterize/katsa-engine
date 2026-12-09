-- Development launcher: run a game with the Lua sources in this repository, without building a host.
--   luajit tools/dev/katsa.lua <game folder | game.katsa | game.zip>
-- Run it from the repository root so `source.katsa.*` resolves.
package.path = './?.lua;./?/init.lua;' .. package.path
-- KATSA_LOADED_MODULES=<file>: append every module that was loaded to <file> on exit (the input of
-- tools/dev/deadModules.py, which lists the modules no run ever loaded).
local dump = os.getenv('KATSA_LOADED_MODULES')
if dump then
    local exit = os.exit
    os.exit = function(...)
        local file = io.open(dump, 'a')
        if file then
            for name in pairs(package.loaded) do
                file:write(name, '\n')
            end
            file:close()
        end
        exit(...)
    end
end
local args = {}
for i = 1, #arg do
    args[i] = arg[i]
end
local Native = require('source.katsa.core.native.native')
local target = ({ Windows = 'windows', Linux = 'linux', OSX = 'macos', Android = 'android' })[Native.os()]
Native.addDirectory('native/build/' .. target)
local boot = require('source.katsa.host.boot')
local status = boot.start({ exe = arg[-1] or 'luajit', prefix = { arg[0] }, args = args })
os.exit(status)
