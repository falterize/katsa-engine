# Миры и камеры

Мир — узел, владеющий пространством. У сцены один `World3D`, а внутри него один `World2D`.

**Вы узнаете**

- для чего каждый мир,
- что такое узел `Environment`,
- как мир выбирает камеру.

## Два мира

- `World3D` — 3D-пространство: меши, тела, свет, небо, `Camera3D`.
- `World2D` — 2D-пространство, и это же **экран**: в его `content` лежат виджеты HUD. Он находится внутри `World3D` и рисуется поверх него. Чисто 2D-игра использует только `World2D` (см. 2D-урок); 3D-игра — только для HUD; смешанная — оба.

```lua
-- example
print(world.className, ui.className)
print(ui.parent == world, ui.currentCamera == nil)
```

У обоих есть свойства `timeScale` (0–100, независимые часы мира), `gravity` и `gravityDirection`, `currentCamera` и `transparency`.

## Environment

У каждого мира один узел `Environment`: рассеянный свет, небо, туман, тени, тональная коррекция, профиль качества и настройки отладки мира.

```lua
-- fragment
local environment = world:find('Environment')
environment.ambient = { 110, 120, 140 }
environment.sky.enabled = true
environment.shadows.enabled = true
environment.fog.enabled = true
environment:applyQualityProfile('Medium')
```

В Workspace (F2) те же настройки лежат в `World3D > Environment`.

## Текущая камера

Мир рисует через свою `currentCamera`. Движок камеру не создаёт: вы создаёте `Camera3D` (или `Camera2D`) и назначаете её. `World2D` без камеры рисует с единичным видом.

```lua
-- example
local camera = world:create('Camera3D', { position = { 0, 6, -14 }, rotation = { 20, 0, 0 }, fov = 70 })
world.currentCamera = camera
print(world.currentCamera == camera)
local view = ui:create('Camera2D', { position = { 640, 300 }, zoom = 1 })
ui:setCurrentCamera(view)
```

Камера следует за узлом через `followTarget` и `offset`. Смену 3D-камеры можно сгладить через `world:setCurrentCamera(camera, seconds)`.

## Больше одного мира

Виджет `ViewportFrame` может показать второй `World3D` внутри экрана (вращающийся предмет в меню, миникарта). У каждого мира свои часы, физика и окружение.

**Дальше:** [Преобразования](05-transforms.md).
