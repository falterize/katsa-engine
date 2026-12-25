-- Only the reported Night Player camera paths; no broad benchmark suite.
local R = {}
R.__index = R

function R.new(manager)
    return setmetatable({ manager = manager, frame = 0, count = 0 }, R)
end

function R:check(ok, message)
    assert(ok, message)
    self.count = self.count + 1
    print('PASS v56 ' .. message)
end

local function eyeError(scene)
    local a, b = scene.camera:getWorldPosition(), scene.state.head:getWorldPosition()
    return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
end

function R:update()
    self.frame = self.frame + 1
    if self.frame == 1 then
        katsa.window.setMode(640, 360, { vsync = 0, depth = 24, stencil = 8 })
        local scene, err =
            self.manager:switch(require('game.runtime.application').new, 'nightPlayer')
        assert(scene, err)
        self.scene = scene
        self:check(eyeError(scene) < 0.001, 'First-person camera starts at Head world position')
        for i = 1, 180 do
            scene:update(1 / 60, 1 / 60)
        end
        self:check(
            eyeError(scene) < 0.01 and scene.camera:getWorldPosition()[2] > 15,
            'Parented first-person camera stays above ground without drift for three seconds'
        )
        local target = scene.state.third
        scene.world:setCamera(target, 0.25)
        self:check(
            target.right[1] ~= nil,
            'First third-person transition initializes the camera basis'
        )
        for i = 1, 30 do
            scene:update(1 / 60, 1 / 60)
        end
        self:check(
            scene.camera:getWorldPosition()[2] > 20 and target._controller.transition == nil,
            'Third-person transition completes above ground without a crash'
        )
    elseif self.frame == 2 then
        local scene = self.scene
        scene.state.thirdController:look(120, -40)
        scene:update(0.016, 0.016)

        scene.state.toolbar.visible = true -- the lab controls start collapsed
        local function press(text)
            for _, child in ipairs(scene.state.toolbar.children) do
                if child.text == text then
                    child:tap()
                    return
                end
            end
            error('Missing live camera button: ' .. text)
        end
        press('First person')
        for i = 1, 30 do
            scene:update(1 / 60, 1 / 60)
        end
        self:check(
            scene.camera == scene.state.first and eyeError(scene) < 0.01,
            'Live First person button returns the camera to Head'
        )
        local yaw = scene.state.firstController.yaw
        press('Third person')
        for i = 1, 30 do
            scene:update(1 / 60, 1 / 60)
        end
        self:check(
            math.abs(scene.state.thirdController.yaw - yaw) < 0.001,
            'Live camera buttons preserve look yaw'
        )
        for i = 1, 4 do
            press('First person')
            scene:update(0.016, 0.016)
            press('Third person')
            scene:update(0.016, 0.016)
        end
        for i = 1, 30 do
            scene:update(1 / 60, 1 / 60)
        end
        self:check(
            scene.camera:getWorldPosition()[2] > 20,
            'Rapid repeated camera switches remain finite and above ground'
        )
        local third = scene.state.third
        third._controller.pitch, third._controller.yaw = 0, 0
        local origin = scene.state.head:getWorldPosition()
        local wall = scene.world:create('Body3D', {
            name = 'CameraRegressionWall',
            bodyType = 'Static',
            position = { origin[1], origin[2] + 15, origin[3] - 30 },
        })
        scene.world:create('Collider3D', { shape = 'Box', size = { 60, 80, 4 } }, wall)
        scene.physics3D:update(1 / 60)
        third._controller:update(0, true)
        local p = third:getWorldPosition()
        self:check(
            p[3] > origin[3] - 28,
            'Third-person radius probes still stop in front of a wall'
        )
        wall:destroy()
        scene.state.firstController.pitch, scene.state.firstController.yaw = 0, 0
        scene.world:setCamera(scene.state.first, 0.25)
        for i = 1, 30 do
            scene:update(1 / 60, 1 / 60)
        end
        self.capture = 'first'
    elseif self.frame == 3 then
        self.scene.world:setCamera(self.scene.state.third, 0.25)
        for i = 1, 30 do
            self.scene:update(1 / 60, 1 / 60)
        end
        self.capture = 'third'
    elseif self.frame == 4 then
        self.scene.state.head.rotation = { 0, 35, 0 }
        self.scene.state.firstController:update(0, true)
        local rotation = self.scene.state.first:getWorldTransform().rotation
        self:check(
            math.abs(rotation[2] - self.scene.state.firstController.yaw) < 0.001,
            'Follow orientation stays in world coordinates under a rotated Attachment3D'
        )
        self:check(
            #self.manager.journal.entries == 0,
            'Night Player leaves the error journal empty'
        )
        print('PASSED ' .. self.count .. ' Night Player camera checks')
        katsa.event.quit()
    end
end

function R:draw()
    if not self.capture then
        return
    end
    local name = self.capture
    self.capture = nil
    katsa.graphics.captureScreenshot(function(image)
        image:encode('png', 'tmp/previews/v56/' .. name .. '.png')
        image:release()
    end)
end

return R
