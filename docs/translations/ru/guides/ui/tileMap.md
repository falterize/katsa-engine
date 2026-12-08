# TileMap

`TileMap` рисует сетку ячеек из набора тайлов. Каждая ячейка хранит идентификатор тайла, поэтому уровень — это данные,
которые можно рисовать, сохранять и опрашивать, а не груда спрайтов. Это узел интерфейса (`Frame`), поэтому он работает как HUD-элемент
или как визуал под 2D-телом.

## Набор тайлов

Набор тайлов — файл Lua, возвращающий таблицу (пример — `assets/tilesets/platformer.lua`):

```lua
return {
    image = 'shared://textures/examples/tileset.png',
    columns = 8, rows = 3,                         -- tile grid; ids are 0-based, row by row
    terrains = { ground = { tiles = ground, solid = true } },
    tiles = { [16] = { name = 'water', hazard = true }, [17] = { name = 'brick', solid = true } },
}
```

- `tiles[id]` хранит произвольные свойства (`solid`, `name`, `damage` ...). Читайте их через `map:tileProperty(x, y, 'damage')`.
- **Местность (terrain)** — это автотайл: 16 идентификаторов, по одному на маску соседних ячеек (N=1, E=2, S=4, W=8). Рисуйте через
  `map:setTerrain(x, y, 'ground')`, и краевые тайлы (трава сверху, границы с открытых сторон) подстроятся под
  соседей, в том числе когда вы стираете ячейку.

## Узел

```lua
local map = ui:create('TileMap', {
    tileSet = 'shared://tilesets/platformer.lua',
    cellSize = { 32, 32 },                         -- on-screen size of a cell
    size = { 0, 960, 0, 480 },
}, ui.content)
map:fillTerrain(0, 12, 29, 14, 'ground', 'Ground', ui)
map:setCell(10, 8, 20, 'Decor')                    -- plain id on another layer
local x, y = map:cellAt(px, py)                    -- cell under a point
```

Ячейки — целые `(x, y)`, `y` растёт вниз, а `(0, 0)` — левый верхний угол узла.
Слои именованы и рисуются в порядке создания (`getLayer`, `setLayerVisible`, `clear`). Рисуются только ячейки внутри
узла и на экране, поэтому большая карта стоит ровно столько, сколько показывает.

| Свойство | Значение |
| --- | --- |
| `tileSet` | файл набора тайлов (или таблица) |
| `mapFile` | файл Lua с ячейками, сохранёнными через `toData`, загружается при изменении |
| `cellSize` | размер одной ячейки, пиксели интерфейса |
| `pixelate` | чёткие пиксели (по умолчанию включено) |
| `interactable` | включено: сигнал `cellPointer(phase, x, y, id)` сообщает о нажатии, движении и отпускании над ячейками |

## Столкновения

`map:solidRects(layer)` объединяет сплошные ячейки в несколько прямоугольников; `map:buildColliders(ui, body, { origin = { x, y } })`
создаёт по `Collider2D` на прямоугольник под статическим `Body2D`. `origin` — положение левого верхнего угла карты
относительно тела (единицы физики, Y вверх). Вызовите его снова после правки, и старые коробки заменятся.
`map:isSolid(x, y)` отвечает для одной ячейки, например при построении `Grid` для поиска пути.

## Сохранение

`map:toData()` возвращает простые данные (слои с ячейками `{x, y, id}`), а `map:loadData(data)` восстанавливает их. Запишите
таблицу как файл Lua для `mapFile`.

Примеры: сцена `tileMapLab` (рисование, слои, оверлей столкновений, снимок) и земля в `abilityRunner2D`.
Тесты: `validation/tests/versions/v108_7/tileMap.lua`. Набор тайлов примера создаётся командой `python tools/import/makeTileset.py <проект с примерами>` (по умолчанию `../katsa-engine-examples`).
