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
    local scene =
        assert(self.manager:switch(require('game.runtime.application').new, 'appShowcase'))
    local state = scene.state or scene.package.instance
    state.onQuit = function() end
    if os.getenv('KATSA_OVERSCAN') then
        state:setOverscan(true)
        for _ = 1, 3 do
            katsa.event.pump()
            for name, a, b, c, d, e in katsa.event.poll() do
                katsa.handlers[name](a, b, c, d, e)
            end
        end
        local w, h = katsa.window.getSize()
        local gw, gh = katsa.graphics.getDimensions()
        local layout = katsa.window.getContentLayout()
        print(
            'OVERSCAN window',
            w,
            h,
            'game',
            gw,
            gh,
            'rect',
            layout and layout.rx,
            layout and layout.rw
        )
    end
    if os.getenv('KATSA_RUN') then
        state:start()
        local shots = 0
        for frame = 1, 400 do
            katsa.event.pump()
            for name, a, b, c, d, e in katsa.event.poll() do
                katsa.handlers[name](a, b, c, d, e)
            end
            katsa.update(0.1)
            katsa.graphics.origin()
            katsa.graphics.clear(katsa.graphics.getBackgroundColor())
            katsa.draw()
            local step = state.timeline and state.timeline:current()
            if step == 'pixels' and frame % 5 == 0 and shots < 9 then
                shots = shots + 1
                katsa.graphics.captureScreenshot('tmp/pixels' .. shots .. '.png')
                print('PIXELS', frame, katsa.graphics.getDimensions())
                local ui = scene._ui
                    or (scene.package and scene.package.instance and scene.package.instance._ui)
                print(
                    'UI',
                    ui and ui.width,
                    ui and ui.scale,
                    katsa.window.getContentLayout() and katsa.window.getContentLayout().layoutScale
                )
            end
            katsa.graphics.present()
        end
    end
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
