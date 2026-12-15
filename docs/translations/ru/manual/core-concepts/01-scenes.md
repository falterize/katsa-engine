# Сцены

Сцена — папка с `main.lua`. Она строит узлы, обновляет их каждый кадр и убирает за собой. Проект — набор сцен; одна из них запускается первой.

**Вы узнаете**

- три функции сцены и что каждая получает,
- что даёт объект `scene`,
- как сцена загружает свои файлы и как сцены переключаются.

## Функции сцены

```lua
-- fragment
local Scene = {}

function Scene.create(scene, context)       -- один раз, при старте сцены
    return { score = 0 }                    -- то, что вернёте, станет `state`
end

function Scene.update(state, dt)            -- каждый кадр
end

function Scene.destroy(state)               -- один раз, при завершении сцены
end

return Scene
```

`focus(state, focused)` и `draw(state)` необязательны. `update` вызывается каждый кадр, **даже когда окно без фокуса**; то, что должно идти только с фокусом (физика, узлы), охраняет ваш код. Хороший `main.lua` лишь передаёт вызовы в `scripts/`, как в уроках.

## Объект scene

`scene` — запущенная сцена. Чаще всего нужны:

| Поле | Что это |
| --- | --- |
| `scene.root` | Корень дерева узлов: `scene.root:find('World3D')`, `scene.root:find('World3D/World2D')` |
| `scene.input.map` | Действия ввода из `conf.lua` сцены (`justPressed`, `getAxis`, ...) |
| `scene.time` | Время кадров: `delta`, `unscaledDelta`, `elapsed`, `scaled(world)` |
| `scene.data` | Сохранение: `scene.data:scope('name')` |
| `scene.resources` | Загруженные ресурсы: картинки, модели, звуки |
| `scene.systems` | Системы сцены (папка `systems/`) |
| `scene:createPhysics3D(options)` и `scene:createPhysics2D(options)` | Включают физику для мира |

## Загрузка своих файлов

`require('scene.scripts.level')` загружает `scripts/level.lua` этой сцены: префикс `scene.` означает «из папки этой сцены», в `main.lua` и в каждом файле, который грузит сцена. Модуль загружается один раз и кэшируется. `require('scripts.level')` без префикса ищет в движке, а не в вашей сцене. `context:require('scripts.level')` делает то же, что запись с префиксом, и нужен коду, у которого `context` под рукой; `scene://` — только для путей к ассетам, например картинкам и моделям.

```lua
-- fragment
local Level = require('scene.scripts.level')
Level.build(world)
```

`context.root` — путь к папке сцены, для вызовов `katsa.filesystem`.

## Переключение сцен

В проекте может быть много сцен (меню, уровни). Меняет их менеджер сцен:

```lua
-- fragment
manager:switch(sceneFactory)        -- заменить текущую сцену
manager:push(sceneFactory)          -- положить сцену сверху (нижняя ставится на паузу)
manager:pop()                       -- вернуться к нижней сцене
manager:requestSwitch(sceneFactory) -- то же, что switch, но в безопасный момент кадра
```

Используйте `requestSwitch` из колбэка столкновения или обработчика сигнала: мир нельзя уничтожать, пока работает его физика. Менеджер описан подробно в [руководстве по каркасу](../internals/01-architecture.md).

**Дальше:** [Узлы и дерево](02-nodes-and-the-tree.md).
