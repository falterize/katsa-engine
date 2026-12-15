# Tile maps

A level made of a grid of cells, as data you can paint, save and query.

**You will learn**

- a tileset,
- painting cells and terrains,
- making colliders from solid cells.

## A tileset

A tileset is a Lua file that returns a table:

```lua
-- fragment
-- assets/tilesets/platformer.lua
return {
    image = 'scene://textures/tiles.png',
    columns = 8, rows = 3,                 -- the tile grid; ids start at 0, row by row
    tiles = {
        [16] = { name = 'water', hazard = true },
        [17] = { name = 'brick', solid = true },
    },
}
```

`tiles[id]` holds free properties (`solid`, `name`, `damage`, anything you need). Read one with `map:tileProperty(x, y, 'damage')`. A **terrain** is an autotile: 16 ids, one for each combination of neighbours; paint it with `map:setTerrain` and the edges follow the neighbours, also when you erase a cell.

## The node

```lua
-- example
local map = ui:create('TileMap', {
    tileSet = { image = 'scene://textures/tiles.png', columns = 8, rows = 3, tiles = { [17] = { solid = true } } },
    cellSize = { 32, 32 },
    size = { 0, 960, 0, 480 },
}, ui.content)
map:setCell(3, 5, 17, 'Ground')      -- cell x = 3, y = 5, tile 17, layer 'Ground'
map:setCell(4, 5, 17, 'Ground')
print(map:isSolid(3, 5))             -- true
ui:layout()                          -- cellAt needs the resolved layout
local x, y = map:cellAt(100, 170)    -- the cell under a point
```

Cells are integers `(x, y)`; **Y grows down** and `(0, 0)` is the top-left corner of the node. Layers are named and drawn in the order they were created; `setLayerVisible` and `clear` work on one. Only the cells that are inside the node and on screen are drawn, so a huge map costs what you see.

| Property | Meaning |
| --- | --- |
| `tileSet` | the tileset file or a table |
| `mapFile` | a Lua file with the cells saved by `toData`; loaded when it changes |
| `cellSize` | the size of a cell, in units |
| `pixelate` | crisp pixels, on by default |
| `interactable` | when on, the signal `cellPointer(phase, x, y, id)` reports press, move and release over cells |

`cellPointer` is how a level editor paints: connect to it and call `setCell` under the pointer.

## Collision

```lua
-- fragment
map:buildColliders(ui, body, { origin = { 0, 0 } })
```

`solidRects` merges solid cells into few rectangles and `buildColliders` makes one `Collider2D` box for each under a static `Body2D`. `origin` is where the top-left corner of the map is, relative to the body, in physics units with Y up. Call it again after editing, and the old boxes are replaced. For pathfinding, `map:isSolid(x, y)` answers for one cell.

## Saving

`map:toData()` returns plain data (layers with `{ x, y, id }` cells) and `map:loadData(data)` restores it. Write the table as a Lua file and point `mapFile` at it, or keep it in the save folder for a player-made level.

!!! tip
    Draw the picture of a level with a `TileMap` and keep the physical truth in the same cells: the collider comes from `solid`, a hazard from `hazard`. One map then holds the picture, the physics and the rules.

**Next:** [2D physics](04-physics-2d.md).
