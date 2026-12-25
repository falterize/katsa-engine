-- Diagnostic (not pass/fail): where the operating system's pointer is relative to the appShowcase
-- close button while the show leads it there. Run with the examples project:
--   tools/dev/runTests.sh --test-v109.pointer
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
    state:start()
    for frame = 1, 180 do
        katsa.event.pump()
        for name, a, b, c, d, e in katsa.event.poll() do
            katsa.handlers[name](a, b, c, d, e)
        end
        katsa.update(0.1)
        katsa.graphics.origin()
        katsa.graphics.clear(katsa.graphics.getBackgroundColor())
        katsa.draw()
        local step = state.timeline and state.timeline:current()
        local shot = step == 'press' and not self.shot
        if shot then
            self.shot = true
            katsa.graphics.captureScreenshot(function(image)
                local x0, y0, x1, y1 = 1e9, 1e9, -1, -1
                for y = 0, image:getHeight() - 1 do
                    for x = 0, image:getWidth() - 1 do
                        local r, g, b = image:getPixel(x, y)
                        if r > 0.95 and g > 0.2 and g < 0.3 and b > 0.2 and b < 0.3 then
                            x0, y0, x1, y1 =
                                math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
                        end
                    end
                end
                print(
                    ('PROBE drawn button box x %d..%d y %d..%d centre (%.1f,%.1f) image %dx%d'):format(
                        x0,
                        x1,
                        y0,
                        y1,
                        (x0 + x1) / 2,
                        (y0 + y1) / 2,
                        image:getWidth(),
                        image:getHeight()
                    )
                )
                image:encode('png', '/tmp/pointer-probe.png')
            end)
        end
        if step == 'pointer' or step == 'press' then
            local close = state.widgets.close
            local cx, cy = close:getPixelPosition()
            local w, h = close:getPixelSize()
            local rx, ry = katsa.mouse.getRealPosition()
            local px, py = katsa.mouse.getPosition()
            local wx, wy = katsa.window.getPosition()
            local sw, sh = katsa.window.getSize()
            print(
                ('PROBE %s f%d centre(%.1f,%.1f) real(%.1f,%.1f) sdl(%.1f,%.1f) win(%d,%d %dx%d)'):format(
                    step,
                    frame,
                    cx + w / 2,
                    cy + h / 2,
                    rx,
                    ry,
                    px,
                    py,
                    wx,
                    wy,
                    sw,
                    sh
                )
            )
        end
        katsa.graphics.present()
    end
    katsa.event.quit()
end

return Tests
