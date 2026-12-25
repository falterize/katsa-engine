-- TileMap cells are whole numbers: fill floors its corners like setCell, and a layer refuses a
-- fractional cell (it could never be read back).
local Layer = require('source.engine.tilemap.layer')

local Module = {}

function Module.run(self)
    local world = require('source.engine.world.world').new(self.manager.resources:scope())
    local ui = world:create('World2D', { width = 64, height = 64 })
    local map = ui:create('TileMap', { cellSize = { 16, 16 } }, ui.content)
    map:fill(0.5, 0.5, 1.5, 1.5, 3)
    self:check(
        map:getCell(0, 0) == 3 and map:getCell(1, 1) == 3 and map:getCell(2, 2) == nil,
        'fill with fractional corners fills the cells they fall in'
    )
    self:check(
        not pcall(Layer.set, Layer.new('Ground'), 0.5, 0, 1),
        'A layer refuses a fractional cell'
    )
    world:release()
end

return Module
