# Ленты

`Beam3D` и `Trail3D`: полоса между двумя узлами и полоса, следующая за движущимся узлом.

**Вы узнаете**

- про луч между двумя точками,
- про шлейф за движущимся объектом,
- про общие настройки вида.

## Beam3D

Текстурированная лента между двумя узлами, осевая линия которой — кубическая кривая Безье: лазер, верёвочный мост, молния.

```lua
-- example
local a = world:create('Attachment3D', { name = 'A', position = { 0, 2, 0 } })
local b = world:create('Attachment3D', { name = 'B', position = { 10, 2, 4 } })
local beam = world:create('Beam3D', {
    attachment0 = a,
    attachment1 = b,
    width0 = 0.4,
    width1 = 0.1,
    curveSize0 = 2,        -- расстояние контрольной точки вдоль оси X каждого узла
    curveSize1 = -2,
    segments = 24,
})
```

`attachment0` и `attachment1` принимают **любой `Node3D`**: кость или меш подойдут так же, как `Attachment3D`. Пока одного из них нет, ничего не рисуется. `curveSize` 0 у обоих даёт прямой луч. `segments` (от 1 до 128) — плавность; профили Low и Medium её уменьшают.

## Trail3D

Лента, запоминающая, где был узел.

```lua
-- example
local ball = world:create('Mesh3D', { name = 'Ball', shape = 'Sphere', size = { 1, 1, 1 }, position = { 0, 3, 0 } })
local trail = world:create('Trail3D', {
    lifetime = 0.8,
    width = 0.5,
    minLength = 0.1,
    maxPoints = 128,
}, ball)
```

`trailMode = 'Single'` использует один узел и держит ширину повёрнутой к камере. `'Dual'` использует `attachment0` и `attachment1` как верхний и нижний края полосы (лезвие меча); их расстояние — ширина. Скачок длиннее `breakDistance` очищает шлейф (телепорт). `lifetime` — сколько живёт точка; `minLength` — на сколько должен сдвинуться узел, чтобы записалась точка; `maxLength` обрезает путь за головой; `maxPoints` — жёсткий предел. `trail:clear()` убирает точки. Точки стареют по часам симуляции мира, поэтому действуют пауза и `timeScale`.

## Общий вид

- `texture`, `imageMode`, `pixelate`: как у любого узла с изображением. `textureMode` — `Stretch` (один раз вдоль полосы), `Wrap` (повтор каждые `textureLength`) или `Static`; `textureSpeed` прокручивает рисунок.
- Дочерний `RibbonRamp` хранит кривые `color`, `transparency` и `width` вдоль полосы (луч — от конца 0 к концу 1, шлейф — от головы к хвосту), поэтому шлейф может таять и сужаться.
- `lightEmission` от 0 до 1 смешивает обычную альфу с аддитивным свечением, `lightInfluence` — от неосвещённого к освещённому, `brightness` масштабирует результат.
- `castShadow`, `receiveShadow` и `shadowAlphaCutoff` работают как у частиц.

Пример `ribbonLab` показывает луч, одиночный и двойной шлейфы.

**Дальше:** [Постобработка](03-post-processing.md).
