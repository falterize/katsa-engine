-- Diagnostic (not pass/fail): a scene in a window whose content is scaled. Run with the examples:
--   KATSA_SCENE=menu KATSA_SHOT=tmp/content xvfb-run -a luajit tools/dev/katsa.lua ../katsa-engine-examples --test-v109.content
-- It writes the picture the scene drew (content.png, the content size) and a shot of the window.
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
    local window = assert(katsa.window.create(800, 600, { title = 'Probe', id = 'Probe' }))
    window:setContentScale({
        width = 256,
        height = 320,
        mode = 'Viewport',
        aspect = 'Keep',
        scaleMode = 'Integer',
    })
    local host = window:runScene(os.getenv('KATSA_SCENE') or 'menu', { fps = 60 })
    for _ = 1, 12 do
        host:step(0.05)
    end
    local canvas = window:call(katsa.graphics.getRootCanvas)
    local data = canvas:newImageData()
    local dir = os.getenv('KATSA_SHOT') or 'tmp/content'
    katsa.filesystem.createDirectory(dir)
    data:encode('png', dir .. '/content.png')
    print('content', data:getWidth(), data:getHeight(), window:getContentSize())
    window:close()
    katsa.event.quit()
end

return Tests
