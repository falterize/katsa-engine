-- The menu and the node catalog run on the standalone host (no `kind` setting any more): their
-- UI is drawn by the host, a still menu lets the loop reuse the last frame, and a change repaints.
local Module = {}

function Module.run(self)
    local menu = assert(self.manager:switch(require('game.runtime.menu').new))
    self:check(menu.runtime == 'standalone', 'The menu runs on the standalone host')
    menu:update(0.016, 0.016)
    katsa.graphics.clear(0, 0, 0, 1)
    menu:draw()
    menu:update(0.016, 0.016)
    self:check(menu:canReuseWindowFrame(), 'A still menu lets the loop reuse the last frame')
    menu.state.loadingLabel.text = 'Loading...'
    self:check(not menu:canReuseWindowFrame(), 'A change in the menu asks for a new frame')
    menu.showStats = true
    self:check(not menu:canReuseWindowFrame(), 'The Stats overlay keeps the frame repainting')

    local catalog = assert(self.manager:switch(require('game.runtime.nodeCatalog').new))
    catalog:update(0.016, 0.016)
    katsa.graphics.clear(0, 0, 0, 1)
    catalog:draw()
    self:check(catalog.runtime == 'standalone', 'The node catalog runs on the standalone host')
    self.manager:switch(require('game.runtime.menu').new)
end

return Module
