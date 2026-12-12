# AnimationTree и ретаргетинг

`AnimationTree` смешивает клипы одного `Animator` с помощью графа, как AnimationTree в Godot.
Дерево решает только **веса и скорости**: каждый клип остаётся `AnimationTrack`, поэтому маски
костей, слои (`order`), маркеры и root motion продолжают работать.

## Настройка

```lua
local tree = world:create('AnimationTree', {
    definition = {
        type = 'StateMachine', start = 'Ground',
        states = {
            Ground = { type = 'Blend1D', param = 'speed', points = {
                { 0, 'Player_Idle' }, { 1, 'Player_Walk' }, { 2, 'Player_Run' } } },
            Air = { clip = 'Player_Fall' },
        },
        transitions = {
            { from = 'Ground', to = 'Air', when = function(p) return not p.grounded end, fade = 0.15 },
            { from = 'Air', to = 'Ground', when = 'grounded', fade = 0.1 },
        },
    },
}, modelRoot)                       -- or `animator = model.animator`
tree:set('speed', 1.4)
tree:set('grounded', true)
tree:trigger('jump')
tree:travel('Air')
tree:connect('stateChanged', function(machine, from, to) end)
```

Поместите узел под экземпляр модели (или задайте `animator`); он подключается, как только модель
появляется. Большие графы могут жить в Lua-файле, возвращающем таблицу определения: задайте
`definitionFile`. Инспектор показывает `active`, `animator`, `definitionFile` и текущее
`state` только для чтения.

## Узлы графа

| Тип | Что делает |
| --- | --- |
| `Animation` (`{ clip = 'Walk' }` или просто имя клипа) | воспроизводит один клип; `loop`, `speed`, `order`, `mask`, `playMode`, `loopMode`, `startTime`, `endTime`, `stretch` |
| `Blend` | смешивает `a` и `b` по `amount` (0..1); с `filter` смешиваются только эти кости |
| `Blend3` | `a`, `b`, `c` по `amount` от -1 до 1 |
| `Blend1D` | клипы по одной оси параметра (`points = { { value, clip } ... }`), соседи смешиваются |
| `Blend2D` | клипы на плоскости (`x`, `y`, `points = { { x, y, clip } ... }`), триангуляция Делоне |
| `Add2` | `base` плюс аддитивный клип `add`, масштабированный `amount` (0..1) |
| `Add3` | `base` плюс аддитивный `plus` (amount > 0) или `minus` (amount < 0) |
| `Sub2` | `base` минус разница `sub` относительно его опорной позы, масштабированная `amount` |
| `OneShot` | один раз проигрывает `shot` поверх `input` по запросу `request` |
| `Transition` | один из нескольких `inputs`, выбранный параметром, с перекрёстным затуханием |
| `TimeScale` | умножает скорость своего входа |
| `TimeSeek` | переводит клипы потомка на заданное время при установке `seek` |
| `StateMachine` | состояния, переходы (`when`, `onFinish`), `switch`, `advance`, `priority`, `travel`, `End` |

`Blend1D` и `Blend2D` держат свои клипы в такт (одна общая фаза, скорости клипов масштабируются по длине),
чтобы ходьба и бег не расходились. Передайте `sync = false`, чтобы отключить это.

### Узел Animation

`playMode = 'Backward'` проигрывает с конца; `loopMode` — `'None'`, `'Linear'` или `'PingPong'`
(заменяет `loop`); `startTime` / `endTime` проигрывают только эту часть клипа (секунды);
`stretch` умножает скорость части. Те же настройки — свойства
`AnimationTrack` (`startTime`, `endTime`, `loopMode`).

### Пространства смешивания

`Blend2D` триангулирует свои точки; три клипа треугольника вокруг выборки делят
вес, за пределами оболочки решает ближайшее ребро. Точки на одной прямой (или меньше трёх) используют
вместо этого веса градиентных полос. `mode` (есть и у `Blend1D`): `'Interpolated'` (по умолчанию),
`'Discrete'` (только ближайший клип) или `'Carry'` (дискретный, и новый клип стартует с фазы
старого).

### Аддитивные клипы и фильтры

Клипы под `Add2`/`Add3` (и `OneShot` с `mode = 'Add'`) — аддитивные дорожки: Animator
добавляет их разницу с опорной позой поверх смешанной позы (`reference = 'firstFrame'`,
по умолчанию, или `'rest'`). Повороты композируются, перемещения и масштабы складываются. Любой из этих узлов
и `Blend` принимают `filter` (имена костей или `{ Bone = weight }`) и `filterChildren = true`
(добавляет потомков); фильтр становится маской костей клипов ниже.

```lua
{ type = 'Add2', amount = 'lean', base = locomotion, add = 'Lean_Right', filter = { 'Spine_001' } }
```

### OneShot

```lua
{ type = 'OneShot', input = locomotion, shot = 'Wave', request = 'wave', fadeIn = 0.1, fadeOut = 0.2,
  filter = { 'Upper_Arm_R' }, filterChildren = true, abort = 'stopWave', restart = false }
tree:trigger('wave')
```

Выстрел проигрывается один раз слоем над `input` (`input` продолжает работать под ним), плавно появляется и
исчезает и заканчивается вместе с самым длинным клипом. `restart = true` перезапускает его при повторном запросе;
`abort` называет триггер, который досрочно гасит его.

### Transition

```lua
{ type = 'Transition', param = 'stance', fade = 0.25, curve = 'smooth',
  inputs = { { 'Stand', stand }, { 'Crouch', crouch } } }
tree:set('stance', 'Crouch')   -- an input name or its 1-based index
```

`curve`: `'linear'`, `'smooth'`, `'easeIn'`, `'easeOut'` или функция от 0..1. `reset = false`
оставляет выбранный вход там, где он был. Смена во время затухания продолжается с достигнутых весов.

### StateMachine

Переходы перебираются по `priority` (меньше — раньше, затем в порядке перечисления). Условия: `when` (имя параметра или
триггера либо функция), `expression` (текст над параметрами, например
`'speed > 0.5 and not grounded'`; функции `math` работают) или `onFinish`. У каждого перехода: `fade`,
`curve`, `switch` (`'Immediate'`, `'Sync'` переносит фазу, `'AtEnd'` ждёт, пока клип почти
закончится), `advance` (`'Auto'` или `'Disabled'` для использования только через `travel`), `reset`. Состоянием может быть
другая `StateMachine`; переход в состояние `'End'` завершает машину, поэтому срабатывает переход родителя
`onFinish`. `tree:travel('Target')` идёт по кратчайшей цепочке переходов и учитывает каждый
`switch`; без цепочки прыгает напрямую. `tree:state()` — состояние первой машины состояний.

```lua
{ type = 'TimeSeek', seek = 'rewind', child = clip }
tree:set('rewind', 0)   -- seeks to second 0, then the parameter clears itself
```

### Графы как узлы

Тот же граф может быть узлами в Workspace. Положите потомков `AnimationGraphNode` под
`AnimationTree` (первый — корень); потомки узла графа — его входы по порядку
(Blend: a, b; Add2: base, add; OneShot: input, shot ...). `type` выбирает вид, а инспектор
показывает только свойства этого вида (свойство клипа перечисляет клипы модели). Имена важны
для входов Transition и состояний StateMachine; `pointX`/`pointY` размещают вход в пространстве смешивания;
потомки `AnimationTransition` описывают переходы узла StateMachine. Числа, которые
граф-таблица задала бы именем параметра, — это `param` (имя) или `value` (фиксированное).

```lua
local tree = world:create('AnimationTree', {}, modelRoot)
local mix = world:create('AnimationGraphNode', { type = 'Blend1D', param = 'speed' }, tree)
world:create('AnimationGraphNode', { type = 'Animation', clip = 'Idle', pointX = 0 }, mix)
world:create('AnimationGraphNode', { type = 'Animation', clip = 'Walk', pointX = 1 }, mix)
```

С `liveEdit` (по умолчанию) дерево замечает правки узлов и перестраивается, сохраняя
параметры; `tree:rebuild()` делает это по требованию. `definition` или `definitionFile` важнее узлов.

Демо: сцена `animationTreeLab` строит граф из узлов (`game/characters/heroTree.lua`, общий с replicationLab): стойка
Transition, приседание Add2, взмах руки OneShot, приземление AtEnd.

## Ретаргетинг

Раньше `Animator` отказывался принимать клип с другого скелета. Теперь `animator:load(clip, { retarget = true })`
(по умолчанию для клипов чужой модели) преобразует клип в позу покоя модели:

- кости сопоставляются по имени; регистр, пунктуация и префиксы вроде `mixamorig:` игнорируются;
- `boneMap = { SourceBone = 'TargetBone' }` переопределяет пары вручную;
- поворот = (targetRest · sourceRest⁻¹) · key, перемещение = targetRest + (key − sourceRest) · boneLengthRatio,
  масштаб = targetRest · key / sourceRest (касательные кубического сплайна следуют);
- клип, сохранивший меньше половины каналов, отклоняется со списком отсутствующих костей.

Оба рига должны разделять соглашения об ориентации костей (T-поза против A-позы допустима, риг с
перевёрнутыми осями костей — нет). Не включено: аддитивное смешивание и ретаргетинг с учётом IK; используйте
узел `InverseKinematics3D` сверху для постановки стоп.

Тесты: `validation/tests/versions/v108_7/animationTree.lua`.
