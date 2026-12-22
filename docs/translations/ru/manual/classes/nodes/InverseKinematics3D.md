# InverseKinematics3D

*Класс узла*

Решает цепочку костей к цели (двухкостный, look-at, FABRIK, CCD, Якоби, сплайн или FK). Требует плагин `ik`.

```lua
-- fragment
-- needs plugins = { ik = true }
world:create('InverseKinematics3D', { type = 'TwoBone', target = hand })
```

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (13)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| debug | boolean | false | — | — |  |  | Рисовать цепь, цель и полюс поверх 3D-вида. |
| influence | number | 1 | 0 | 1 |  |  | Смешивание между анимацией (0) и решённой позой (1). |
| midBone | string | '' | — | — |  | type in TwoBone | Средняя кость (локоть, колено). Пусто — родитель концевой кости. |
| pole | nil | — | — | — |  | type in TwoBone/FABRIK | Узел, в сторону которого сгибается локоть / колено. |
| priority | number | 0 | — | — |  |  | Порядок среди модификаторов одной модели; меньше — раньше. |
| rootBone | string | '' | — | — |  |  | Первая кость цепи (TwoBone: плечо или бедро). |
| softness | number | 0 | 0 | — |  | type in TwoBone | Единицы модели, на которых конечность плавно выпрямляется до полного разгиба. |
| target | nil | — | — | — |  | type in TwoBone/CCD/FABRIK/Jacobian/LookAt | Узел, к которому тянется или на который смотрит конец цепи. |
| tipBone | string | '' | — | — |  |  | Последняя кость цепи: кисть, стопа, голова или конечный эффектор. |
| type | string | 'TwoBone' | — | — | TwoBone, CCD, FABRIK, Jacobian, Spline, LookAt, FK |  | TwoBone: рука или нога. CCD / FABRIK / Jacobian: цепи. Spline: цепь следует кривой. LookAt: наводит кости на цель. FK: выставляет кости углами. |

## Собственные методы

- `drawDebug` — source/plugins/animation/ik/nodes/inverseKinematics3D.lua:263
- `initialize` — source/engine/nodes/core/specialNode.lua:56
- `process` — source/plugins/animation/ik/nodes/inverseKinematics3D.lua:240
- `scriptUpdate` — source/plugins/animation/ik/nodes/inverseKinematics3D.lua:234
- `update` — source/plugins/animation/ik/nodes/inverseKinematics3D.lua:234
<!-- generated:end -->
