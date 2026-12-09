-- What a window host does with each katsa callback: name -> function(host, ...).
local EVENTS = {}

-- Breadcrumbs: when a run is killed, the last lines of logs/previous.log say what it was doing.
function EVENTS.touchpressed(host, id, x, y)
    katsa.log.write('log', ('touch down %s at %.0f,%.0f'):format(tostring(id), x, y), 'input')
    host.manager:dispatch('pointerpressed', id, x, y)
    katsa.log.write('log', 'touch down handled', 'input')
end

function EVENTS.touchmoved(host, id, x, y, dx, dy)
    host.manager:dispatch('pointermoved', id, x, y, dx, dy)
end

function EVENTS.touchreleased(host, id, x, y)
    katsa.log.write('log', ('touch up %s'):format(tostring(id)), 'input')
    host.manager:dispatch('pointerreleased', id, x, y)
    katsa.log.write('log', 'touch up handled', 'input')
end

function EVENTS.mousepressed(host, x, y, button, istouch)
    if not istouch then
        host.manager:dispatch('mousebutton', button, true)
        if button == 1 then
            host.manager:dispatch('pointerpressed', 'mouse', x, y)
        end
    end
end

function EVENTS.mousemoved(host, x, y, dx, dy, istouch)
    if not istouch then
        host.manager:dispatch('pointermoved', 'mouse', x, y, dx, dy)
    end
end

function EVENTS.mousereleased(host, x, y, button, istouch)
    if not istouch then
        host.manager:dispatch('mousebutton', button, false)
        if button == 1 then
            host.manager:dispatch('pointerreleased', 'mouse', x, y)
        end
    end
end

function EVENTS.wheelmoved(host, x, y)
    host.manager:dispatch('wheelmoved', x, y)
end

function EVENTS.textinput(host, text)
    host.manager:dispatch('textinput', text)
end

function EVENTS.keyreleased(host, key)
    host.manager:dispatch('keyreleased', key)
end

function EVENTS.keypressed(host, key, scancode, isrepeat)
    if isrepeat and not katsa.keyboard.acceptsRepeat() then
        return
    end
    -- F11 toggles fullscreen in every scene (desktop only; Alt+Enter does too): the window the
    -- scene is in, since the handler runs aimed at it.
    if
        key == 'f11'
        or key == 'return' and (katsa.keyboard.isDown('lalt') or katsa.keyboard.isDown('ralt'))
    then
        if katsa.window.toggleFullscreen then
            katsa.window.toggleFullscreen()
        end
        return
    end
    host.manager:dispatch('keypressed', key)
end

function EVENTS.gamepadadded(host, id)
    host.manager:dispatch('gamepadadded', katsa.gamepad.get(id))
end

function EVENTS.gamepadremoved(host, id)
    host.manager:dispatch('gamepadremoved', katsa.gamepad.forget(id))
end

function EVENTS.gamepadpressed(host, id, button)
    host.manager:dispatch('gamepadpressed', katsa.gamepad.get(id), button)
end

function EVENTS.gamepadreleased(host, id, button)
    host.manager:dispatch('gamepadreleased', katsa.gamepad.get(id), button)
end

function EVENTS.gamepadaxis(host, id, axis, value)
    host.manager:dispatch('gamepadaxis', katsa.gamepad.get(id), axis, value)
end

function EVENTS.focus(host, focused)
    if host.hooks.focus and host.hooks.focus(host, focused) == false then
        return
    end
    host.focused, host.dirty = focused, true
    host.manager:focus(host.focused and host.visible)
end

function EVENTS.visible(host, visible)
    if host.hooks.visible and host.hooks.visible(host, visible) == false then
        return
    end
    host.visible, host.dirty = visible, true
    host.manager:focus(host.focused and host.visible)
end

function EVENTS.resize(host, width, height)
    if host.hooks.resize then
        host.hooks.resize(host, width, height)
    end
    host.width, host.height = width, height
    -- The compositor may drop the old contents while the size changes: draw a few frames.
    host.dirty, host.redraw = true, 4
    for _, scene in ipairs(host.manager.stack) do
        if scene.input then
            scene.input:reset()
        end
        if scene.resize then
            scene:resize(width, height)
        end
    end
end

-- A file dropped on the window: a scene that takes files itself sets `katsa.dropHandler`.
function EVENTS.filedropped(host, path)
    if host.hooks.filedropped then
        return host.hooks.filedropped(host, path)
    end
    if katsa.dropHandler then
        katsa.dropHandler(path)
    end
end

-- The user closed the window. A scene may refuse (its `quit` returns true), as may `onClose`.
function EVENTS.close(host)
    local keep = host.manager:dispatch('quit') == true
        or host.options.onClose and host.options.onClose(host) == false
    if keep then
        host.window._record.closeRequested = false
    else
        local quit = host.window:getQuitOnClose()
        host:close()
        if quit and not host.window:isMain() then
            katsa.event.quit()
        else
            -- A hidden main window that no longer quits on close: the last window going away ends it.
            local main = katsa.window.get('main')
            local open = false
            for _, other in ipairs(katsa.window.getWindows()) do
                open = open or other ~= host.window and other:isVisible()
            end
            if main and not main:isVisible() and not open then
                katsa.event.quit()
            end
        end
    end
end

return EVENTS
