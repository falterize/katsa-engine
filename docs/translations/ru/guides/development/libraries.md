# Публичные библиотеки

source.engine экспортирует node, world, ui, physics, audio, camera, renderer, input, models, resources, sceneManager, time, material, cframe, vector2, vector3, udim2 и math3d. Библиотеки поддерживают и прямые пути require.

CFrame представляет жёсткое преобразование без масштаба. Он поддерживает перенос, углы Эйлера, ось–угол, построение по базису, lookAt, композицию, обращение, преобразование точек и направлений между локальным и мировым пространством, базисные векторы, экспорт матрицы и сферическую интерполяцию поворота. Vector3 поддерживает скалярную арифметику, dot, cross, magnitude, unit и lerp. Массивы совместимы с существующей математикой движка. Перед движка — +Z; углы CFrame в радианах, а node.rotation использует градусы. Node3D:setCFrame записывает его локальную позу, а getWorldCFrame возвращает жёсткий мировой фрейм; Node3D.size остаётся независимым.

Resources владеет изображениями, шрифтами, шейдерами и холстами. Освобождайте области явно. Material поддерживает внедрение мировых вершинных и пиксельных шейдеров, шейдеры UI и uniform-переменные; вершинный код теней следует за деформацией мировых вершин. Time масштабирует симуляцию, а UI использует реальное время.

Области Audio возвращают экземпляры Voice, поддерживают группы master/music/effects/ui, потоки, pause/resume, зацикливание и пространственные моно- и стереоисточники с минимальным и максимальным расстоянием. Прикрепление голоса к движущемуся объекту обновляет положение его источника. Музыка и мировые звуки следуют масштабу времени; UI может оставаться немасштабированным.

Vector2 и UDim2 — значения, совместимые с массивами, с именованными компонентами и арифметикой.
У UDim2 четыре компонента Scale/Offset. Скалярные длины UI используют Vector2 Scale/Offset;
AnchorPoint использует Vector2 X/Y. UI.udim2 передаёт в тот же конструктор UDim2.new.
См. [раскладку UI](../ui/uiLayout.md) об единицах, присваивании и редактировании в инспекторе.

## Глобальные имена

Проекты, сцены и префабы используют классы значений и `Signal` без `require`: `CFrame`, `Color`,
`UDim2`, `Vector2`, `Vector3` и `Signal`. Список — одна таблица в `source/engine/core/globals.lua`.
Глобальное имя, которое проект определил сам, не заменяется. Модули движка по-прежнему подключают
то, что используют, через `require`, поэтому загружаются сами по себе (инструменты, тесты, рабочие
потоки, где глобалов нет).

## Signal

`Signal.new()` создаёт список колбэков. Сигналы узлов — тот же класс.

```lua
local died = Signal.new()
local connection = died:connect(function(killer) print('killed by', killer) end)
died:once(function() print('first death only') end)
died:emit('lava')            -- колбэки вызываются в порядке подключения
connection:disconnect()      -- или died:disconnect(fn)
print(died:isConnected(fn), died:hasConnections())
died:clear()                 -- отключить всё
```

Колбэк, подключённый во время вызова, впервые срабатывает при следующем; отключение действует сразу;
колбэк может снова вызвать тот же сигнал. Ошибка в колбэке не останавливает остальные: первая
ошибка поднимается после того, как отработали все, вместе со стеком колбэка.

## Примеры

```lua
local a, b = Vector3.new(1, 0, 0), Vector3.new(0, 1, 0)
print(a:dot(b), a:cross(b), (a + b):unit(), a:lerp(b, 0.5))

local frame = CFrame.lookAt(Vector3.new(0, 5, 10), Vector3.new(0, 0, 0))
print(frame:pointToObjectSpace(Vector3.new(0, 0, 0)))   -- the origin as the camera sees it
local half = CFrame.new(0, 0, 0):lerp(frame, 0.5)

scene.audio:play('assets/audio/effects/click.wav', { group = 'ui', volume = 0.6 })
scene.audio:play('assets/audio/effects/hit.wav', { position = { 4, 0, 2 }, maxDistance = 60 })
```
