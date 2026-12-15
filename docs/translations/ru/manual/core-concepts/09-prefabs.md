# Префабы

Префаб — сцена как шаблон: построили один раз, делайте сколько угодно копий.

**Вы узнаете**

- как сцена становится префабом,
- как создать копию и изменить её,
- как работают пути ресурсов внутри префаба.

## Создание и использование

Префаб — сцена с функцией `build`. Положите её рядом со сценой-пользователем, в `assets/prefabs/<имя>/`:

```lua
-- fragment
-- assets/prefabs/crate/main.lua
local Prefab = {}

function Prefab.build(scene, context)   -- один раз: созданное и есть шаблон
    local world = scene.root:find({ className = 'World3D' })
    local crate = world:create('Mesh3D', { name = 'Crate', size = { 1, 1, 1 } })
    world:create('Mesh3D', { name = 'Lid', size = { 1, 0.1, 1 }, position = { 0, 0.55, 0 } }, crate)
end

return Prefab
```

```lua
-- fragment
local crate = world.prefabs:load('scene://prefabs/crate')   -- один раз, кэшируется в мире
local one = crate:instantiate({ name = 'CrateOne', position = { 0, 0, 5 } })
local two = crate:instantiate({
    name = 'CrateTwo',
    position = { 3, 0, 5 },
    overrides = { ['Crate/Lid'] = { color = { 1, 0, 0 } } },   -- изменить узел по пути
}, parentNode)
```

`instantiate(properties, parent)` строит свежую копию под новой обёрткой `Node3D`, чьи свойства — первая таблица. `overrides` меняет свойства узлов внутри копии по пути. `world.prefabs:instantiate(path, properties)` загружает и создаёт копию одним вызовом.

## Поведение каждой копии

У префаба могут быть и обычные функции сцены, и они работают для каждой копии: `create(scene, context)` (возвращает состояние копии), `update(state, dt)` и `destroy(state)`. Внутри них `scene.node` — корень копии, а `scene.node:create(...)` кладёт новые узлы под копию.

## Пути

`scene://x` в префабе — собственный ресурс сцены-префаба. `../scene://x` — ресурс сцены, загрузившей его. Так префаб приносит с собой свои модели, текстуры и звуки.

У префаба та же форма `Scene.create(scene, context)`, что у сцены, поэтому всё, что вы знаете о сценах, действует и здесь. Подробности (вложенные префабы, системы на копию, подмена `scene://`) — в [руководстве по префабам](../../guides/development/prefabs.md).

**Дальше:** [conf.lua](10-conf-lua.md).
