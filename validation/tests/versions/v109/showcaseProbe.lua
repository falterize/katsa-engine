-- Diagnostic (not pass/fail): a picture of the appShowcase screen before Start. Run with the examples:
--   xvfb-run -a luajit tools/dev/katsa.lua ../katsa-engine-examples --test-v109.showcase
local Previous = require('validation.tests.versions.v107.physics2D')
local Tests = setmetatable({}, { __index = Previous })
Tests.__index = Tests

function Tests.new(manager)
    return setmetatable(Previous.new(manager), Tests)
end

function Tests:update() end

function Tests:draw()
    if self.done then
        return
    end
    self.done = true
    local scene = assert(self.manager:switch(require('source.runtime.game').new, 'appShowcase'))
    local state = scene.state or scene.package.instance
    state.onQuit = function() end
    for _ = 1, 5 do
        katsa.update(0.1)
        katsa.graphics.origin()
        katsa.graphics.clear(katsa.graphics.getBackgroundColor())
        katsa.draw()
    end
    katsa.graphics.captureScreenshot('tmp/showcase.png')
    katsa.graphics.present()
    katsa.event.quit()
end

return Tests
