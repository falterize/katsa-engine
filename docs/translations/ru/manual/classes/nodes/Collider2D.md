# Collider2D

*Класс узла*

Форма `Body2D`: дочерний узел тела. Без коллайдера у тела нет формы.

```lua
-- example
local body = ui:create('Body2D', { position = { 200, 100 } })
ui:create('Collider2D', { shape = 'Circle', size = { 30, 30 } }, body)
ui:create('Collider2D', {
    shape = 'Polygon',
    size = { 60, 60 },
    points = { { -30, -30 }, { 30, -30 }, { 0, 30 } },
}, body)
```

`shape`: `'Box'` (по умолчанию), `'Circle'`, `'Polygon'` (с `points`) или `'Image'` (форма по непрозрачным пикселям `image`, см. `collisionLevel` и `imageResolution`). `size` — ширина и высота в единицах мира. У тела может быть несколько коллайдеров; масса считается по ним и `density`.

<!-- generated:begin -->
Цепочка базовых классов: Node2D → Node

## Свойства (21)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: тело игнорирует этот коллайдер (ни столкновений, ни запросов, ни триггера). |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | number | 0 | — | — |  |  | Поворот в градусах. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| scale | userdata | Vector2(1, 1) | 1e-06 | — |  |  | Масштаб по каждой оси. |
| image | nil | — | — | — |  |  | Путь к изображению. |
| collisionLevel | string | 'Simple' | — | — | Simple, Convex, Detailed |  | Качество формы по изображению. Simple: один контур непрозрачной области; Convex: выпуклые части; Detailed: сохраняет прозрачные дыры в пределах maxFixtures. |
| imageResolution | number | 128 | 1 | 2048 |  |  | Форма по изображению: перед построением контура изображение сэмплируется на сетке не более чем с таким числом пикселей по длинной стороне. |
| alphaThreshold | number | 0.5 | 0 | 1 |  |  | Форма по изображению: пиксели с альфой выше этого значения считаются твёрдыми (0..1). |
| maxFixtures | number | 1024 | 1 | 16384 |  |  | Верхняя граница числа фикстур Box2D, которые может создать одно изображение или многоугольник. |
| points | nil | — | — | — |  |  | Точки многоугольника в локальных координатах. |
| vertices | nil | — | — | — |  |  | Формы Polygon, Edge и Chain: локальные точки {x, y} в мировых единицах, для многоугольника — против часовой стрелки. |
| shape | string | 'Box' | — | — | Box, Circle, Polygon, Image, Edge, Chain |  | Форма коллайдера или эмиттера. |
| radius | nil | — | 0.001 | — |  |  | Радиус формы Circle в мировых единицах. |
| loop | nil | — | — | — |  |  | Форма Chain: соединить последнюю вершину с первой, чтобы цепь была замкнутой. |
| density | nil | — | 0 | — |  |  | Масса на площадь (2D) или объём (3D). |
| friction | nil | — | 0 | — |  |  | Коэффициент трения. |
| restitution | nil | — | 0 | — |  |  | Коэффициент отскока (безразмерный, >=0). Обычно 0..1; >1 добавляет энергию. Пример: 0.7 для прыгающего мяча. В контакте учитываются оба материала. |
| isTrigger | nil | — | — | — |  |  | Сообщает о перекрытиях, но не сталкивается. |

## Собственные методы

- `descriptor` — source/engine/nodes/physics/2d/collider2D.lua:49
- `initialize` — source/engine/nodes/physics/2d/collider2D.lua:32
- `mount` — source/engine/nodes/physics/2d/collider2D.lua:40
- `setPoints` — source/engine/nodes/physics/2d/collider2D.lua:74
<!-- generated:end -->
