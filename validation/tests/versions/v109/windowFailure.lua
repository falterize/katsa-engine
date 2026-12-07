-- A scene error in another window shows a report there; idle windows are not redrawn.
local Module = {}

function Module.run(self)
    local window = assert(katsa.window.create(300, 200, { title = 'Failing', id = 'failing' }))
    local host = window:runScene('objects', { fps = 1000 })
    local scene = host:getScene()

    local draws = 0
    local draw = host.manager.draw
    host.manager.draw = function(...)
        draws = draws + 1
        return draw(...)
    end
    host:step(0.02)
    local first = draws
    scene.canReuseWindowFrame = function()
        return true
    end
    host:step(0.02)
    host:step(0.02)
    self:check(first >= 1 and draws == first, 'An idle window is not drawn again')
    host:handle('resize', 300, 200)
    host:step(0.02)
    self:check(draws > first, 'A resized window is drawn again')

    scene.canReuseWindowFrame = nil
    scene.update = function()
        error('window probe error', 0)
    end
    host:step(0.02)
    self:check(
        window:isOpen() and host.failure and host.failure:find('window probe error', 1, true),
        'A scene error keeps the window and keeps the report'
    )
    host:step(0.02)
    host:handle('mousepressed', 5, 5, 1, false)
    self:check(window:isOpen(), 'The report does not close the window by itself')
    host:handle('close')
    self:check(not window:isOpen() and not host:isOpen(), 'Closing the window dismisses the report')

    local quiet = assert(katsa.window.create(300, 200, { title = 'Closing', id = 'closing' }))
    local other = quiet:runScene('objects', {
        fps = 1000,
        onError = function()
            return false
        end,
    })
    other:getScene().update = function()
        error('closing probe', 0)
    end
    other:step(0.02)
    self:check(not quiet:isOpen(), 'onError returning false closes the window')
end

return Module
