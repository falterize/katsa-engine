# Миры и камеры

**Мир** — корень всего, что симулируется и рисуется вместе. Миры бывают двух видов:

| | `World3D` | `World2D` |
| --- | --- | --- |
| Содержит | дерево `Node3D`, 3D-физику, свет, звук | дерево `UINode`/`Node2D`, необязательную физику Box2D |
| Камера | `Camera3D` | `Camera2D` (нужна лишь для пространственного 2D-содержимого) |
| Настройки | один обязательный `Environment` (небо, туман, тени, качество) | один обязательный `Environment` (отладка, частицы, коррекция) |
| Создавать через | `world:create('Mesh3D', props, parent)` | `ui:create('Frame', props, parent)` |

Обычно у сцены один `World3D` и под ним один `World2D`, несущий экранный UI и HUD. Найдите их один раз в
`create` и храните ссылки: `scene.root:find('World3D')` и `world3D:find('World2D')`. Без аргумента parent новый
узел попадает в корень своего мира. Мир можно вложить в другой (`ViewportFrame` показывает мир внутри
UI-узла, [ViewportFrame](../ui/viewportFrame.md)); у вложенного мира своя камера, часы и окружение.

## Камеры

Мир рисует через **текущую камеру**. Движок её не создаёт: сцена, показывающая 3D, делает камеру как любой узел
и выбирает её.

```lua
-- example
local camera = world:create('Camera3D', {
    position = { 0, 6, -14 },
    rotation = { 20, 0, 0 },
    fov = 70,
})
world.currentCamera = camera

local view = ui:create('Camera2D', { position = { 640, 360 }, zoom = 2 })
ui:setCurrentCamera(view)
```

`world:setCurrentCamera(camera, seconds)` у `World3D` плавно переходит от прежней камеры за `seconds`, если у
камеры есть контроллер. Для обоих измерений используйте `currentCamera` и `setCurrentCamera`.

**Camera3D** имеет `projectionMode` (`'Perspective'` с `fov`, `near` и `far` или `'Orthographic'` с `orthoSize`,
`zoom` и `orthoNear`), `drawDistance` и стиль следования (`followMode`, `followTarget`, `followDistance`,
`followSmooth`). Проецируйте, выбирайте и отсекайте только через `camera:project`, `camera:screenRay`,
`camera:viewToScreen` и `camera:pixelsPerUnitAt`, а эффективную ближнюю плоскость читайте из `camera.nearClip`
([Проекция Camera3D](../rendering/camera3D.md)).

**Camera2D** даёт мгновенные преобразования без сглаживания: `position`, `zoom`, `fov`, `offset` и `followTarget`.
`referenceHeight` — высота в пикселях, соответствующая `zoom = 1`. Она следует интерполированной позе цели, а не
сырой позе физики. `camera:screenToWorld(x, y, w, h)` и `camera:project(point)` переводят между экраном и миром, а
`ui:screenToWorld2D(x, y)` делает это через текущую камеру. Пространственный 2D направлен осью **Y вверх**;
раскладка экранного UI идёт вниз по Y, и преобразование выполняется на этой границе. Сам экранный UI не зависит
от камеры.

## Часы и гравитация

У каждого мира свой `timeScale` (от 0 до 100; 0 — пауза) и своя гравитация (`gravity` как величина,
`gravityDirection` как направление: `{ 0, -1, 0 }` — вниз в 3D и `{ 0, -1 }` в 2D). Часы мира применяются один
раз; не умножайте масштаб родителя на масштаб потомка. Как сцена шагает мирами — в [Цикле кадра](frameLoop.md).

## Миры, которыми никто не шагает

У мира внутри билборда, окна или интерфейсной сцены нет сцены, которая им шагает. Вызовите `world:advance(dt)`:
он выполнит обновление по настенному времени, затем физику, узлы и камеры по собственному `timeScale`. Собственными
мирами сцены шагает сама сцена (`world3D:updateNodes(dt)`, `ui:update(realDt, dt)`), а не движок.

## Изменение размера

При изменении размера окна вызовите `ui:fit(width, height)` у экранного `World2D`: он применит безопасную область и
режим раскладки и пометит раскладку устаревшей. 3D-вид следует плотности рендеринга и качеству из Environment
([Качество рендеринга](../rendering/renderQuality.md)).
