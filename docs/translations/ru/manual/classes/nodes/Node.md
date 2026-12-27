# Node

*Класс узла*

Основа каждого объекта сцены: имя, родитель, дети, теги, атрибуты, сигналы и хуки жизненного цикла. Все остальные классы наследуют его.

```lua
-- fragment
local group = world:create('Node3D', { name = 'Enemies' })
local child = world:create('Mesh3D', { name = 'Enemy1' }, group)
group:addTag('hostile')
child:setAttribute('hp', 3)
child:destroy()
```

<!-- generated:begin -->
Цепочка базовых классов: —

## Свойства (4)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |

## Собственные методы

- `addTag` — source/engine/nodes/core/hierarchy.lua:249
- `attachment` — source/engine/nodes/core/baseNode.lua:268
- `attributeView` — source/engine/nodes/core/attributes.lua:155
- `clone` — source/engine/nodes/core/baseNode.lua:239
- `create` — source/engine/nodes/core/baseNode.lua:246
- `destroy` — source/engine/nodes/core/lifecycle.lua:58
- `find` — source/engine/nodes/core/hierarchy.lua:97
- `findAll` — source/engine/nodes/core/hierarchy.lua:41
- `findAncestor` — source/engine/nodes/core/hierarchy.lua:147
- `getAttribute` — source/engine/nodes/core/attributes.lua:101
- `getAttributeNames` — source/engine/nodes/core/attributes.lua:125
- `getAttributeSignal` — source/engine/nodes/core/attributes.lua:147
- `getAttributes` — source/engine/nodes/core/attributes.lua:113
- `getChildren` — source/engine/nodes/core/hierarchy.lua:10
- `getDescendants` — source/engine/nodes/core/hierarchy.lua:19
- `getFullName` — source/engine/nodes/core/hierarchy.lua:175
- `getPropertySignal` — source/engine/nodes/core/baseNode.lua:230
- `getTags` — source/engine/nodes/core/hierarchy.lua:285
- `hasTag` — source/engine/nodes/core/hierarchy.lua:280
- `isA` — source/engine/nodes/core/baseNode.lua:201
- `isAttributeReference` — source/engine/nodes/core/attributes.lua:140
- `isDescendantOf` — source/engine/nodes/core/hierarchy.lua:162
- `isStored` — source/engine/nodes/core/baseNode.lua:71
- `onDestroy` — source/engine/nodes/core/lifecycle.lua:9
- `own` — source/engine/nodes/core/lifecycle.lua:41
- `removeTag` — source/engine/nodes/core/hierarchy.lua:271
- `setAttribute` — source/engine/nodes/core/attributes.lua:49
- `setAttributeReference` — source/engine/nodes/core/attributes.lua:81
- `setParent` — source/engine/nodes/core/baseNode.lua:162
- `setProcess` — source/engine/nodes/core/baseNode.lua:84
- `trackConnection` — source/engine/nodes/core/lifecycle.lua:24
- `waitFor` — source/engine/nodes/core/hierarchy.lua:200
<!-- generated:end -->
