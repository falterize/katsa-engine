# Beam3D и Trail3D

Два эффекта-ленты в `source/engine/nodes/effects`, оба рисуются через `source/engine/ribbons`:

- **Beam3D** — текстурированная лента между двумя узлами (как `Beam` в Roblox). Центральная линия — кубическая кривая Безье.
- **Trail3D** — лента, следующая за движущимся узлом и хранящая свою историю (как `Trail` в Roblox).

Оба — обычные узлы со свойствами в инспекторе, живут под `Effects` и рисуются одним потоковым мешем на узел
через шейдер спрайтов частиц, поэтому делят с частицами освещение, тени, слои шейдеров и группы слоёв. Есть
демо-сцена `ribbonLab`.

## Два конца: любой Node3D

`attachment0` / `attachment1` принимают **любой Node3D** (подойдёт и `Attachment3D`). Поэтому модели не нужно
дополнительное крепление: используйте одну из её костей или мешей. `curveSize` использует ось X узла, плоская
полоса использует его ось Y как нормаль грани.

## Beam3D

| Свойство | Значение |
| --- | --- |
| `attachment0`, `attachment1` | Начальный и конечный узел. Пока одного нет, ничего не рисуется. |
| `width0`, `width1` | Ширина на каждом конце. |
| `curveSize0`, `curveSize1` | Расстояние контрольной точки Безье вдоль оси X каждого узла. 0 даёт прямой луч. |
| `segments` | Прямые отрезки кривой (1-128). Профили качества `Low` / `Medium` масштабируют их на 0.5 / 0.75. |

## Trail3D

`trailMode` выбирает, как задаётся ширина:

- **Single**: один узел (`attachment0` или сам Trail3D, когда он пуст) — центр. След всегда поворачивает свою ширину к камере; `width` задаёт ширину. Поместите Trail3D под объект, и он работает.
- **Dual**: `attachment0` и `attachment1` отмечают верхний и нижний край. Их расстояние — ширина, а `faceCamera` выбирает между лентой, обращённой к камере, и плоской, сохраняющей ориентацию узлов.

| Свойство | Значение |
| --- | --- |
| `lifetime` | Сколько секунд живёт точка. |
| `minLength` | Расстояние, которое узел должен пройти, прежде чем сохранится точка. |
| `maxLength` | Самый длинный сохраняемый путь позади головы (0 = без ограничения). |
| `maxPoints` | Жёсткий предел числа сохраняемых точек (2-1024). |
| `breakDistance` | Скачок длиннее этого очищает след (телепорт). 0 отключает. |
| `width` | Ширина в режиме Single. |

`Trail3D:clear()` удаляет все точки. Точки берутся из интерполированной позы рендера один раз за
отрисованный кадр и стареют по времени симуляции мира, поэтому `timeScale` и пауза применяются.

## Общий внешний вид

- **Изображение**: `texture` — обычный путь к изображению (`scene://textures/trail.png`, `shared://...`); `imageMode` — `Decal` (статичный), `Texture`, `Tiles`, `Atlas` или `XML`, со свойствами `pixelate`, `tileSize`, `tileOffset`, `textureSize`, `atlasGrid`, `atlasFrame`, `atlasEnabled`/`atlasFPS`/`atlasLoop` и `xml` — та же конфигурация, что у любого другого узла с изображением. Отсутствующий файл показывает диагностическую шахматку.
- **Наложение текстуры** (режим `Decal`): `textureMode` — `Stretch` (один раз на всю ленту), `Wrap` (повторяется каждые `textureLength` единиц и движется вместе с лентой) или `Static` (повторяется в мировом пространстве). `textureSpeed` прокручивает вдоль ленты в повторах в секунду. Остальные режимы изображения используют собственное наложение.
- **Ramp**: дочерний узел `RibbonRamp` хранит кривые `color`, `transparency` и `width` по координате ленты (Beam: 0 у `attachment0` до 1 у `attachment1`; Trail: возраст точки, делённый на `lifetime`). `color` умножается на него, `transparency` Node3D растворяет всю ленту.
- **Свет**: `lightEmission` 0..1 смешивает обычную альфу с аддитивным свечением; `lightInfluence` 0..1 (по умолчанию 0) смешивает от безосвещённого до полностью освещённого (общий `components/illumination/lighting.lua`, используемый Mesh3D, Decal3D, частицами и лентами); `brightness` масштабирует результат. `zOffset` смещает сортировку прозрачности.
- **Тени**: те же четыре опции, что у частиц, из одного общего компонента (`components/illumination/shadowing.lua`): `castShadow`, `receiveShadow`, `shadowGroup` и `shadowAlphaCutoff`. `castShadow` записывает ленту в карты теней как полосу с альфа-тестом, `receiveShadow` затемняет её тенями (виден только при `lightInfluence` выше 0). `shadowAlphaCutoff` — порог только для прохода теней: текселы прозрачнее него тень не отбрасывают. Это не `alphaCutoff` Mesh3D, который является режимом материала и также меняет способ отрисовки меша. `ParticleEmitter3D` добавляет `shadowMaxParticles`. Оба производителя используют `graphics/shadows/casterProxy.lua`.
- **Слои**: `layerGroup` работает как у любого Node3D; слои шейдеров применяются через узлы `Shader3D` точно так же, как для частиц; `maxDistance` отсекает далёкие ленты.

## Устройство кода

`ribbons/geometry.lua` (чистый построитель полосы и Безье), `source.lua` (кривая Beam и история Trail),
`lifetime.lua` (ramp), `renderer.lua`, `shadows.lua`, `system.lua` (реестр на мир, `world.ribbons`).
`nodes/effects/ribbon.lua` хранит общие свойства; `beam3D.lua` и `trail3D.lua` добавляют свои.

Известные ограничения: освещение лент использует нормаль, обращённую к камере, как у частиц; тени
отбрасываются геометрией полосы в текущем кадре, поэтому очень тонкие ленты дают тонкие тени; `Wrap` и
`Static` требуют режима `Decal`.

## Пример

```lua
local Mesh = require('source.engine.world.builders.mesh')
local ball = Mesh.create(world, { shape = 'Sphere', size = { 1, 1, 1 }, position = { -6, 2, 0 } })
world:create('Trail3D', {          -- Single: put it under the moving node
    trailMode = 'Single',
    texture = 'scene://textures/trail.png',
    width = 0.9,
    lifetime = 1.4,
}, ball)

local a = world:create('Node3D', { position = { -8, 4, -6 } })
local b = world:create('Node3D', { position = { 8, 4, -6 } })
world:create('Beam3D', {
    attachment0 = a,
    attachment1 = b,
    width0 = 0.6,
    width1 = 1.4,
    curveSize0 = 7,
    curveSize1 = 7,
    texture = 'scene://textures/beam.png',
})
```
