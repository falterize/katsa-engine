-- Scenes read keys through InputMap actions (no katsa.keyboard.isDown polling): voxelWorld walks
-- with `voxel*` actions and tileMapLab erases with `eraseModifier`.
local Application = require('game.runtime.application')
local Module = {}

function Module.run(self)
    local scene = Application.new(self.manager, 'voxelWorld')
    scene:load()
    local map, input = scene.input.map, scene.input
    local names = { 'voxelForward', 'voxelBack', 'voxelLeft', 'voxelRight', 'voxelJump' }
    local known = true
    for _, name in ipairs(names) do
        known = known and map:hasAction(name)
    end
    self:check(known, 'voxelWorld declares its movement as InputMap actions')
    input.captureWanted = true
    scene:keypressed('w')
    scene:keypressed('d')
    map:update()
    scene:update(1 / 60, 1 / 60)
    local walker = scene.state.walker
    self:check(
        walker.forward == 1 and walker.strafe == 1,
        'Holding W and D walks forward and to the right through the actions'
    )
    scene:keyreleased('w')
    scene:keyreleased('d')
    for _ = 1, 600 do
        scene:update(1 / 60, 1 / 60)
    end
    local startY = walker.y
    scene:keypressed('space')
    map:update()
    scene:update(1 / 60, 1 / 60)
    self:check(walker.jump == true, 'Holding space sets the walker jump flag through the action')
    for _ = 1, 10 do
        scene:update(1 / 60, 1 / 60)
    end
    self:check(
        (walker.y) > startY + 0.5,
        'Pressing space lifts a standing player'
    )
    scene:keyreleased('space')
    scene:release()
end

return Module
