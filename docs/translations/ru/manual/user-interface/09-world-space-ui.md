# Интерфейс в мире

Виджеты не обязаны лежать на экране. `BillboardUI` висит над 3D-объектом и всегда повёрнут к камере; `SurfaceUI` нарисован на грани меша. Оба используют те же виджеты, раскладку, текст и сигналы указателя, что и экран.

**Вы узнаете**

- про таблички с именами и полоски здоровья через `BillboardUI`,
- про экраны и терминалы через `SurfaceUI`,
- как до них доходят клики.

## BillboardUI

```lua
-- example
local npc = world:create('Mesh3D', { name = 'Guide', shape = 'Capsule', size = { 0.8, 1.8, 0.8 }, position = { 0, 0.9, 5 } })
local tag = world:create('BillboardUI', {
    name = 'NameTag',
    adornee = npc,
    offset = { 0, 1.4, 0 },
    size = { 0, 160, 0, 40 },
    maxDistance = 30,
}, npc)
local label = tag:create('Label', { text = 'Guide', size = { 1, 0, 1, 0 }, textScaled = true }, tag)
```

`adornee` — узел, за которым следует табличка (по умолчанию её родитель); `offset` сдвигает её в экранном пространстве вида, а `extentsOffset` и `offsetWorldSpace` — в других пространствах. `sizeMode` — `'Screen'` (фиксированный размер в экранных единицах, как у HUD) или `'World3D'` (уменьшается с расстоянием). За пределами `maxDistance` (по умолчанию 500) панель скрывается. `onTop = true` рисует её поверх геометрии; по умолчанию учитывается глубина, и стена прячет табличку.

## SurfaceUI

```lua
-- example
local box = world:create('Mesh3D', { name = 'Terminal', shape = 'Box', size = { 2, 1, 0.2 }, position = { 0, 1, 3 } })
local panel = world:create('SurfaceUI', {
    name = 'TerminalScreen',
    face = 'Front',
    canvasSize = { 0, 512, 0, 256 },
}, box)
local button = panel.ui:labelButton({
    text = 'Activate',
    position = { 0.5, 0, 0.5, 0 },
    anchorPoint = { 0.5, 0.5 },
    size = { 0.8, 0, 0.4, 0 },
    textScaled = true,
}, panel)
button.click:connect(function() print('activated') end)
```

`face` — `Front`, `Back`, `Left`, `Right`, `Top` или `Bottom` бокса родителя (`Front` — сторона к **-Z**). `canvasSize` — картинка, которую рисует панель, в пикселях: сохраняйте её пропорции равными пропорциям грани, иначе глифы растянутся. `surfaceOffset` (по умолчанию 0.03) приподнимает панель над гранью против z-fighting. По умолчанию у панели нет обратной стороны (`doubleSided = false`), и геометрия её заслоняет.

## Клики

Луч указателя пускается в мир, и в месте попадания в панель превращается в позицию на её холсте. Панель затем получает `press`, `move`, `release` и `click`, как любой экранный виджет. Нажатие, начавшееся на панели, продолжается до отпускания, даже если указатель её покинул. Коллайдер не нужен. Экранный интерфейс поверх панели получает клик первым.

!!! note
    Интерфейс в мире **не освещается**: в тёмной комнате он не темнеет. Если его нужно приглушить, используйте `brightness` и `transparency` у панели.

**Дальше:** [Окна просмотра](10-viewport-frames.md).
