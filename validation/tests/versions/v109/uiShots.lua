-- Diagnostic (not pass/fail): a screenshot of every example scene (or the ids in KATSA_SCENES,
-- comma separated) at the window size it runs in, to check UI placement at other sizes:
--   KATSA_SHOT=/tmp/shots xvfb-run -a -s "-screen 0 1920x1080x24" luajit tools/dev/katsa.lua \
--     ../katsa-engine-examples --test-v109.uishots --window-size 1920x1080
local Previous = require('validation.tests.versions.v107.physics2D')
local Tests = setmetatable({}, { __index = Previous })
Tests.__index = Tests

local SETTLE = 8 -- frames a scene runs before its picture is taken

function Tests.new(manager)
    local self = setmetatable(Previous.new(manager), Tests)
    local list = os.getenv('KATSA_SCENES')
    self.ids = {}
    if list then
        for id in list:gmatch('[^,]+') do
            self.ids[#self.ids + 1] = id
        end
    else
        for _, entry in ipairs(require('source.engine.scenes.package.catalog').entries) do
            self.ids[#self.ids + 1] = entry.id
        end
    end
    self.index, self.frame = 1, 0
    return self
end

function Tests:update() end

function Tests:draw()
    local id = self.ids[self.index]
    if not id then
        katsa.event.quit()
        return
    end
    self.frame = self.frame + 1
    if self.frame == 1 then
        local ok, scene = pcall(require('game.runtime.application').new, self.manager, id)
        if ok then
            ok, scene = pcall(function()
                scene:load()
                return scene
            end)
        end
        self.scene = ok and scene or nil
        if not ok then
            print('UISHOTS load failed', id, scene)
        end
    end
    local scene = self.scene
    if scene then
        scene:update(1 / 60, 1 / 60)
        scene:draw()
    end
    if self.frame == SETTLE and scene and os.getenv('KATSA_LISTTEXT') then
        -- Lists text nodes that are neither scaled nor given a font size (diagnostic).
        local function visit(node, path)
            for _, child in ipairs(node.children or {}) do
                local name = path .. '/' .. tostring(child.name)
                if child.text and not child.textScaled then
                    print(
                        ('UNSCALED %s %s %s %s %q'):format(
                            id,
                            child.className or '?',
                            name,
                            tostring(child.fontSize),
                            child.text
                        )
                    )
                end
                visit(child, name)
            end
        end
        visit(scene._ui, '')
    end
    if self.frame == SETTLE and scene then
        local width, height = katsa.graphics.getDimensions()
        katsa.graphics.captureScreenshot(
            ('%s/%s_%dx%d.png'):format(os.getenv('KATSA_SHOT') or '/tmp', id, width, height)
        )
    elseif self.frame > SETTLE then
        if scene then
            scene:release()
        end
        self.scene, self.frame, self.index = nil, 0, self.index + 1
    end
end

return Tests
