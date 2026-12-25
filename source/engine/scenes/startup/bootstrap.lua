local Runtime = require('../../core.loop.runtime')
local Manager = require('../../core.loop.sceneManager')
local Display = require('source.katsa.host.displayDpi')
local WindowHost = require('./windowHost')
local Channel = require('source.katsa.process.channel')

local Bootstrap = {}

-- The project is what the program's conf.lua returned (`katsa.projectConfig`, see boot.lua).
function Bootstrap.install(options)
    options = options or {}
    local project = katsa.projectConfig or {}
    katsa.errorhandler = function(message)
        return require('source.engine.debug.crash.errorScreen').create(
            require('source.engine.core.util.traceback').report(message)
        )
    end
    require('source.engine.core.globals').install()
    Runtime.initialize()
    if jit then
        katsa.log.write(
            'log',
            'JIT ' .. (jit.status() and 'on' or 'off') .. ', ' .. jit.arch,
            'runtime'
        )
    end
    -- `project.version` is the engine the project was made for; a mismatch only warns.
    require('source.engine.core.version').check(project.version, 'Project')
    Runtime.frameRateLimit = Runtime.validateFrameRateLimit(project.frameRateLimit or 0)
    -- A project (conf.lua) can add scenes, a start scene and `shared://` folders; the engine's own
    -- `assets` always come first.
    local opened = require('source.engine.scenes.package.project').read(project)
    -- Modules of the project's scripts/ that declare `className` become globals (lazy).
    require('source.engine.core.classNames').installProject()
    local shared = opened.shared
    require('source.engine.plugins').setDefaults(project.plugins)
    local createScene = options.createScene
        or function(owner, source)
            local Loader = require('source.engine.scenes.package.loader')
            return require('source.engine.scenes.runtime.host').new(
                owner,
                Loader.open(source, require('source.engine.scenes.package.catalog'), shared)
            )
        end
    Runtime.createScene = createScene
    WindowHost.install()
    local manager
    local host -- the scenes of the main window: this manager's WindowHost
    local testRunner
    local testing = false
    local smoke, frames = false, 0
    katsa.run = require('source.engine.core.loop.frameLoop').run

    Runtime.activeScene = function()
        return manager and manager.stack[#manager.stack]
    end

    Runtime.canReuseWindowFrame = function()
        if
            smoke
            or (testRunner and not testRunner.allowWindowFrameReuse)
            or not manager
            or #manager.stack ~= 1
        then
            return false
        end
        local scene = manager.stack[1]
        return scene.canReuseWindowFrame and scene:canReuseWindowFrame() or false
    end

    function katsa.load(arguments)
        arguments = arguments or {}
        -- Scenes read launch options (e.g. --host, --connect) from here.
        katsa.launchArguments = arguments
        local source = opened.start
        require('source.engine.scenes.package.catalog').register(opened.scenes)
        -- --shared <folder> (repeatable) adds a folder `shared://` also answers to.
        for index, argument in ipairs(arguments) do
            if argument == '--shared' then
                local folder = assert(arguments[index + 1], '--shared requires a folder')
                local point = '_sharedArgument/' .. #shared
                assert(katsa.filesystem.mount(folder, point, true))
                shared[#shared + 1] = point
            end
        end
        testing = options.registry and options.registry.contains(arguments) or false
        for index, argument in ipairs(arguments) do
            if argument == '--scene' or argument == '--scene-package' then
                source = assert(
                    arguments[index + 1],
                    argument .. ' requires a scene ID, directory or archive'
                )
            elseif argument == '--smoke-test' then
                smoke, frames = true, 0
            elseif argument == '--server' then
                Runtime.headless = true
                if Runtime.frameRateLimit == 0 then
                    Runtime.frameRateLimit = 60
                end
            end
        end
        if options.beforeLoad then
            options.beforeLoad(arguments)
        end
        -- `console = true` in conf.lua: every window that runs a scene gets a console window of its
        -- own, named after it (see debug/windowConsole.lua). The main window uses the process's
        -- console, which Windows is asked to open when the program started without one.
        Runtime.windowConsoles = project.console == true
            and not testing
            and not smoke
            and not Runtime.headless
            and katsa.system.getOS() ~= 'Android'
        if Runtime.windowConsoles and katsa.process and katsa.process.isSupported() then
            if katsa.process.attachConsole() then
                katsa.process.setConsoleTitle('Console - ' .. katsa.window.getTitle())
            end
        end
        local interrupted = false
        if not testing and not smoke then
            interrupted = require('source.engine.debug.log.session').start(
                Runtime.headless and 'server' or nil
            )
        end
        katsa.graphics.setDefaultFilter('linear', 'linear')
        manager = Manager.new(options.managerOptions)
        manager.sceneFactory, manager.startScene = createScene, source
        -- Services the project's conf.lua switches on live from here to the end of the program.
        manager.services:startProject(project.services)
        -- The project's own start scene (not a `--scene` override): where a Menu button returns.
        manager.homeScene = opened.start
        host = WindowHost.attach(manager, {
            -- What only the main window does around the shared handling of these events.
            focus = function()
                if Runtime.headless then
                    return false -- a server has no window to lose focus
                end
                Runtime.windowFrameDirty = true
            end,
            visible = function(_, visible)
                if Runtime.headless then
                    return false
                end
                Runtime.windowFrameDirty = true
                require('source.engine.debug.log.session').mark(nil, visible)
            end,
            resize = function()
                Runtime.windowFrameDirty = true
                -- The desktop compositor may discard the old contents more than once while a
                -- window changes mode, so a reused frame would show black: draw a few frames at
                -- the new size.
                Runtime.windowRedrawFrames = 4
                katsa.graphics.refreshViewport()
            end,
        })
        -- Plain functions for scripts: katsa.profiler.start('name') ... katsa.profiler.stop('name').
        local profiler = manager.profiler
        katsa.profiler = {
            start = function(name)
                return profiler:start(name)
            end,
            stop = function(name)
                return profiler:stop(name)
            end,
            scope = function(name, fn, ...)
                return profiler:scope(name, fn, ...)
            end,
            isEnabled = function()
                return profiler.enabled
            end,
        }
        -- --profile records every frame of the session and saves logs/profile-*.json and .csv on quit.
        for _, argument in ipairs(arguments) do
            if argument == '--profile' then
                manager.profiler:startRecording({
                    scene = source,
                    loading = manager.profiler.loading,
                    started = os.date('!%Y-%m-%dT%H:%M:%SZ'),
                })
            end
        end
        -- No scene or no start scene leaves a window with a short message; a scene that fails to
        -- load is an error like any other (the crash screen). Test and smoke runs fail instead.
        local function showFailure(reason)
            assert(not (testing or smoke), reason)
            local scene, message = manager:switch(function(owner)
                return require('source.engine.scenes.startup.empty').new(owner, { reason = reason })
            end)
            -- Inside an input handler the switch is only queued (nil, no message).
            assert(scene or manager.pendingSwitch, message)
        end
        if interrupted and not Runtime.headless and katsa.system.getOS() == 'Android' then
            -- A phone has no console: show what the killed run logged before starting normally.
            local Session = require('source.engine.debug.log.session')
            Session.hold(true)
            assert(manager:switch(function(owner)
                return require('source.engine.scenes.startup.crashReport').new(owner, function()
                    -- Called from an input handler: the switch is queued, and a scene that fails
                    -- to load is reported by the manager like any other.
                    Session.hold(false)
                    if source then
                        manager:switch(createScene, source)
                    else
                        showFailure('The project names no start scene.')
                    end
                end)
            end))
        elseif not source then
            local names = {}
            for _, entry in ipairs(opened.scenes) do
                names[#names + 1] = entry.id
            end
            showFailure(
                #names == 0
                        and 'No scene to run. Start katsa with a scene or project folder/archive, ' .. 'or drop one on the window: katsa <path>'
                    or 'The project names no start scene: set `startScene` in its conf.lua. '
                        .. 'Scenes found: '
                        .. table.concat(names, ', ')
            )
        else
            local scene, message = manager:switch(createScene, source)
            if not scene then
                -- The red crash screen with the full report, like any other error.
                error(
                    'Could not start scene "' .. tostring(source) .. '": ' .. tostring(message),
                    0
                )
            end
        end
        if options.registry then
            testRunner = options.registry.create(arguments, manager)
        end
    end

    function katsa.filedropped(file)
        -- A scene that takes dropped files itself (the level editor imports them as assets)
        -- sets `katsa.dropHandler(path) -> boolean`; otherwise a dropped file is loaded as a scene.
        if katsa.dropHandler and katsa.dropHandler(file:getFilename()) then
            return
        end
        file:open('r')
        local bytes = file:read()
        file:close()
        local data = katsa.filesystem.newFileData(bytes, file:getFilename():match('[^/\\]+$'))
        manager:switch(createScene, data)
    end

    function katsa.update(dt)
        katsa.window.flushMessages()
        Channel.pollAll(dt)
        if Display.update(dt) then
            katsa.resize(katsa.graphics.getDimensions())
        end
        manager:update(math.min(dt, 0.1), Runtime.frameDelta or dt)
        local windowsStart = manager.profiler:begin()
        WindowHost.updateAll(dt)
        manager.profiler:finish('Window scenes', windowsStart)
        if testRunner then
            testRunner:update(dt)
        end
    end

    function katsa.draw()
        manager:draw()
        manager.profiler:frame()
        if testRunner then
            testRunner:draw()
        end
        if smoke then
            frames = frames + 1
            -- KATSA_SMOKE_FRAMES runs more frames (scripted checks, screenshots);
            -- KATSA_SMOKE_SHOT=<file.png> saves the last frame.
            local last = tonumber(os.getenv('KATSA_SMOKE_FRAMES')) or 10
            local shot = os.getenv('KATSA_SMOKE_SHOT')
            if shot and frames == last - 1 then
                katsa.graphics.captureScreenshot(shot)
            end
            if frames == last then
                assert(
                    #manager.journal.entries == 0,
                    'Scene reported runtime errors: '
                        .. tostring(
                            manager.journal.entries[1] and manager.journal.entries[1].message
                        )
                )
                -- Classes load lazily; the smoke run loads them all so a broken one fails here.
                local ClassNames = require('source.engine.core.classNames')
                ClassNames.loadAll(ClassNames.project(), ClassNames.requireRooted)
                local scene = Runtime.activeScene()
                if scene and scene.package then
                    scene.package:loadClasses()
                end
                print(('PASSED SMOKE: %d update/render frames'):format(last))
                katsa.event.quit()
            end
        end
    end

    function katsa.resize(w, h)
        host:handle('resize', w, h)
    end

    -- The OS resize loop (dragging a window edge) blocks the frame loop; the platform calls this
    -- to re-fit the scenes and draw one frame at the new size.
    if katsa.platform and katsa.platform.onLiveResize then
        local lastWidth, lastHeight
        katsa.platform:onLiveResize(function(w, h)
            if w ~= lastWidth or h ~= lastHeight then
                lastWidth, lastHeight = w, h
                katsa.resize(w, h)
            end
            -- The game keeps running while the window is held: one frame of update and draw.
            katsa.update(math.min(katsa.timer.step(), 0.1))
            katsa.graphics.origin()
            katsa.graphics.clear(katsa.graphics.getBackgroundColor())
            katsa.draw()
            katsa.graphics.present()
        end)
    end

    -- The window's events go to its host, the same code every other window uses.
    for _, name in ipairs({
        'touchpressed',
        'touchmoved',
        'touchreleased',
        'mousepressed',
        'mousemoved',
        'mousereleased',
        'wheelmoved',
        'textinput',
        'keypressed',
        'keyreleased',
        'focus',
        'visible',
    }) do
        katsa[name] = function(...)
            return host:handle(name, ...)
        end
    end

    -- Controllers belong to no window: the focused window's scenes get them.
    for _, name in ipairs({
        'gamepadadded',
        'gamepadremoved',
        'gamepadpressed',
        'gamepadreleased',
        'gamepadaxis',
    }) do
        katsa[name] = function(...)
            return WindowHost.focused():handle(name, ...)
        end
    end

    -- A scene may refuse to quit by returning true from its `quit` method (the top scene is
    -- asked; ask the player in it, with katsa.window.showMessageBox for instance). Windows, the
    -- profile and the scenes are released only once nobody refuses.
    function katsa.quit()
        if manager and manager:dispatch('quit') == true then
            return true
        end
        -- A test run reports its result (and fails the process when a check failed).
        if testRunner and testRunner.finish then
            testRunner:finish()
        end
        require('source.engine.debug.log.session').mark(nil, false)
        WindowHost.closeAll()
        Channel.closeAll()
        if package.loaded['source.katsa.dialog.windows'] then
            package.loaded['source.katsa.dialog.windows'].closeNotifications()
        end
        if manager then
            local recording = manager.profiler:stopRecording()
            if recording and #recording.rows > 0 then
                for _, format in ipairs({ 'json', 'csv' }) do
                    local ok, path = pcall(manager.profiler.save, recording, format)
                    katsa.log.write(
                        ok and 'log' or 'warn',
                        'Profile ' .. tostring(path),
                        'profiler'
                    )
                end
            end
            manager:release()
        end
    end

    function katsa.errorhandler(message)
        local traceback = require('source.engine.core.util.traceback').report(message)
        if manager and manager.journal then
            manager.journal:record('Runtime', traceback, nil, 'errorhandler')
        else
            katsa.log.error(traceback, 'errorhandler')
        end
        print(traceback)
        if Runtime.headless then
            -- A server has no error screen: the traceback is in the console and the log; exit.
            return function()
                return 1
            end
        end
        if testing or smoke then
            katsa.filesystem.write('testError.txt', traceback)
            return function()
                return 1
            end
        end
        return require('source.engine.debug.crash.errorScreen').create(traceback)
    end
end

return Bootstrap
