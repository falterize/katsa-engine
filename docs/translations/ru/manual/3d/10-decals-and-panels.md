# Декали и панели в мире

Картинки и интерфейс на гранях 3D-объектов.

**Вы узнаете**

- про грани меша,
- про `Decal3D` для картинок,
- про `SurfaceUI` и `BillboardUI` для интерфейса в мире.

## Грани

Декаль или панель лежит на одной из шести локальных граней ограничивающего бокса родителя. Внешняя нормаль и оси изображения:

| `face` | Нормаль | Изображение: вправо / вверх |
| --- | --- | --- |
| `Front` | -Z | +X / +Y |
| `Back` | +Z | -X / +Y |
| `Left` | -X | -Z / +Y |
| `Right` | +X | +Z / +Y |
| `Top` | +Y | +X / +Z |
| `Bottom` | -Y | +X / -Z |

Для `Mesh3D` грани берутся из границ геометрии на `size`, затем применяется мировая поза родителя, поэтому декаль поворачивается и двигается вместе с объектом. Это плоский прямоугольник, а не изогнутая проекция. `surfaceOffset` (по умолчанию 0,03) приподнимает его над гранью, чтобы не было z-fighting.

## Decal3D

```lua
-- fragment
local tile = world:create('Mesh3D', { name = 'Floor', shape = 'Box', size = { 30, 1, 30 } })
world:create('Decal3D', {
    face = 'Top',
    image = 'scene://textures/litter.png',
    imageMode = 'Decal',      -- одна картинка; Texture повторяет её, Tiles / Atlas / XML — как у любого узла с изображением
    lightInfluence = 1,       -- 0 (по умолчанию) — без освещения
    transparency = 0,
}, tile)
```

Прозрачные пиксели показывают родителя. `size` — `UDim2` грани, `imageRotation` поворачивает картинку, `color` тонирует её, `zIndex` упорядочивает перекрытия. Освещённая декаль (`lightInfluence` больше 0) получает свет, окружающий свет и тени; собственных теней декали не отбрасывают.

## SurfaceUI

`SurfaceUI` — настоящий интерфейс, нарисованный на грани: кнопки, на которые можно нажимать в 3D.

```lua
-- example
local box = world:create('Mesh3D', { name = 'Terminal', shape = 'Box', size = { 2, 1, 0.2 } })
local panel = world:create('SurfaceUI', {
    name = 'TerminalScreen',
    face = 'Front',
    canvasSize = { 0, 512, 0, 256 },
    interactable = true,
}, box)
local button = panel.ui:labelButton({
    position = { 0.5, 0, 0.5, 0 }, size = { 0.8, 0, 0.4, 0 }, anchorPoint = { 0.5, 0.5 },
    text = 'Activate', textScaled = true,
}, panel)
button.click:connect(function() print('Activated') end)
```

Держите соотношение сторон `canvasSize` равным физическому размеру грани, иначе буквы растянутся. Указатель пускается лучом на панель и переводится в пиксели холста, поэтому нажатие, движение, отпускание и наведение работают, а панель за стеной не отвечает (`onTop = true` это обходит). Коллайдер не нужен. Панели не освещаются.

## BillboardUI

`BillboardUI` — та же идея для панели, всегда повёрнутой к камере: имена над головами, полоски здоровья, метки. `sizeMode = 'Screen'` держит постоянный размер в пикселях на любом расстоянии, `'World3D'` — физический размер. Прикрепляйте к узлу через `adornee`. Подробнее в [UI в мире](../user-interface/09-world-space-ui.md).

**Дальше:** [Анимация](11-animation.md).
