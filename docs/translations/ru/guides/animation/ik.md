# Обратная кинематика (плагин `ik`)

Плагин `ik` добавляет модификаторы скелета для 3D-ригов. Модификатор выполняется один раз за вычисление позы,
после сэмплирования анимации и до пересборки матриц поз, поэтому он правит только что анимированную позу и
никогда не накапливается между кадрами. Анимация остаётся главной во всём, чего модификатор не касается;
`influence` смешивает их.

```lua
local IK = require('source.engine.plugins').require('ik')   -- scene settings: plugins = { ik = true }

local arm = IK.TwoBone.new({
    root = 'mixamorig:RightArm', mid = 'mixamorig:RightForeArm', tip = 'mixamorig:RightHand',
    target = crate,             -- a node, an {x, y, z} world point, or a function returning one
    pole = elbowHint,           -- optional: the bend points toward it
    softness = 2,
})
arm:attach(model.animator)      -- Animator:addModifier; arm:detach() removes it
arm.influence = 0.75            -- 0 = pure animation, 1 = full solve
arm.debug = true                -- draws the chain, target and pole with the bone debug overlay
```

Цели и полюса — это **мировые** позиции. Плагин преобразует их в пространство модели (преобразование
`model.root`, включая масштаб), так что риги можно свободно двигать, поворачивать и масштабировать.

## Узел `InverseKinematics3D`

Каждый решатель доступен и как один узел, поэтому риги можно настроить в инспекторе без кода.

### Как настроить

1. Сцена загружает плагин: `plugins = { ik = true }` в её `conf.lua`.
2. Модель создана (`Models.instantiate`) и имеет `Animator` (его имеет каждый анимированный glTF).
3. Создайте узел **в любом месте под корневым узлом модели**. Он поднимается по родителям до первого, несущего модель, и регистрируется у Animator этой модели. Создан до появления модели? Он продолжает искать каждый кадр, пока не найдёт.
4. Выберите `type`, затем кости (выпадающие списки перечисляют кости модели) и цель.

```lua
local ik = world:create('InverseKinematics3D', {
    type = 'TwoBone',
    rootBone = 'mixamorig:RightArm', tipBone = 'mixamorig:RightHand',   -- mid bone = the tip's parent
    target = ball, pole = elbowHint,
}, botRoot)
```

В Workspace: выберите корневой узел модели, добавьте `InverseKinematics3D`, выберите кости в выпадающих
списках и перетащите `Node3D` на `target` (и `pole`). Включите `debug`, чтобы увидеть цепочку.

### Типы

| `type` | Применение | Показываемые настройки |
| --- | --- | --- |
| `TwoBone` | руки, ноги | rootBone, midBone, tipBone, target, pole, softness |
| `CCD` | цепочки с пределами | rootBone, tipBone, target, iterations, tolerance, maxStep, jointLimit |
| `FABRIK` | длинные цепочки | rootBone, tipBone, target, pole, iterations, tolerance |
| `Jacobian` | плавные длинные цепочки (щупальца, краны) | rootBone, tipBone, target, iterations, tolerance, maxStep, jointLimit, damping |
| `Spline` | хвосты, позвоночники, верёвки | rootBone, tipBone, splineOffset; кривая проходит через потомков `Node3D` узла |
| `LookAt` | головы, глаза, турели | rootBone, tipBone, target, forward, maxAngle, smoothing |
| `FK` | поза по углам, без цели | rootBone, tipBone, rotation, falloff, fkMode |

Всегда показываются: `type`, `influence`, `priority`, `debug`. Поля, не относящиеся к выбранному типу,
скрыты. Сцена `ikLab` показывает обе руки, следующие за движущимся шаром с согнутыми локтями, и переключатель
решателя.

### Справочник свойств

| Свойство | По умолчанию | Типы | Значение |
| --- | --- | --- | --- |
| `type` | `TwoBone` | все | решатель (таблица выше) |
| `influence` | 1 | все | смешивание 0..1 между анимированной (0) и решённой (1) позой |
| `priority` | 0 | все | порядок среди модификаторов одной модели; меньший выполняется первым, а последующие видят его результат |
| `debug` | false | все | рисовать цепочку, цель и полюс поверх 3D-вида |
| `enabled` | true | все | выключить узел, не удаляя его |
| `tipBone` | | все | **обязательно**: последняя кость цепочки (кисть, стопа, голова, конечный эффектор) |
| `rootBone` | | все | первая кость цепочки. Пусто: TwoBone использует «деда» кончика, остальные типы — цепочку из одного кончика |
| `midBone` | | TwoBone | локоть или колено. Пусто: родитель кончика |
| `target` | нет | TwoBone, CCD, FABRIK, Jacobian, LookAt | `Node3D`, к которому тянется или на который смотрит кончик; без него решение пропускается |
| `pole` | нет | TwoBone, FABRIK | `Node3D`, в сторону которого сгибается локоть или колено; без него сохраняется анимированное направление сгиба |
| `softness` | 0 | TwoBone | единицы модели, на которых конечность плавно входит в полное разгибание (избегает резкого выпрямления) |
| `iterations` | 10 | CCD, FABRIK, Jacobian | проходы решателя на вычисление позы (1..64) |
| `tolerance` | 0.001 | CCD, FABRIK, Jacobian | остановка, когда кончик так близко к цели (единицы модели) |
| `maxStep` | 20 | CCD, Jacobian | наибольший поворот одного сустава за итерацию в градусах (0 = без ограничения для CCD) |
| `jointLimit` | 0 | CCD, Jacobian | насколько далеко сустав может уйти от анимированной позы в градусах (0 = без ограничения) |
| `damping` | 0.2 | Jacobian | затухание относительно длины цепочки; больше — устойчивее, но медленнее достигает |
| `splineOffset` | 0 | Spline | сдвигает цепочку вдоль кривой (единицы модели) |
| `forward` | `{0, 0, 1}` | LookAt | локальная ось кости, которая должна смотреть на цель |
| `maxAngle` | 0 | LookAt | наибольший поворот от анимированного направления в градусах (0 = без ограничения) |
| `smoothing` | 0 | LookAt | скорость следования в 1/секунду (0 поворачивает мгновенно) |
| `rotation` | `{0, 0, 0}` | FK | углы Эйлера в градусах, применяются Z·Y·X в локальном пространстве каждой кости |
| `falloff` | 1 | FK | умножает поворот на сустав вдоль цепочки (0.8 сгибает палец) |
| `fkMode` | `Additive` | FK | `Additive` поворачивает анимированную позу; `FromRest` игнорирует анимацию |

### Изменение настроек во время работы

Любое свойство можно менять в любой момент, из кода или инспектора; следующее вычисление позы использует новые
значения. Смена `type` сохраняет состояние предыдущего решателя, поэтому возврат мгновенный. Чтобы двигать цель,
двигайте узел цели; чтобы плавно включить или выключить IK, анимируйте `influence`.

### Когда ничего не происходит

| Симптом | Проверьте |
| --- | --- |
| Кости не двигаются | узел находится под корневым узлом модели; у модели есть Animator (анимированный glTF); задан `tipBone`; задан `target` (не для Spline и FK); `influence` > 0 |
| Ошибка `Bone X is not an ancestor of Y` | `rootBone` должна быть выше `tipBone` в той же ветви скелета |
| Ошибка `InverseKinematics3D needs tipBone` | выберите `tipBone` в выпадающем списке |
| Локоть гнётся не в ту сторону | добавьте узел `pole` перед локтем (или позади него) |
| Конечность резко выпрямляется на полном вылете | повысьте `softness` |
| Голова поворачивается слишком далеко | задайте `maxAngle`; добавьте `smoothing` для более медленного следования |
| Цепочка дрожит | уменьшите `maxStep`, повысьте `damping` (Jacobian) или `iterations` |
| Выпадающие списки пусты | узел ещё не под моделью; поместите его под корневой узел модели |

## Решатели

<!-- diagram:ik -->
<p align="center"><picture>
<source media="(prefers-color-scheme: dark)" srcset="../../images/diagrams/ik-dark.png">
<img alt="A two-bone limb reaching a target: the joint bends toward the pole, and an unreachable target straightens the limb." src="../../images/diagrams/ik-light.png" width="900">
</picture></p>
<!-- /diagram:ik -->

- **`IK.TwoBone`** (`root`, `mid`, `tip`, `softness`): аналитическая рука или нога. Длины костей сохраняются; недостижимые цели выпрямляют конечность в сторону цели; `softness` (единицы модели) смягчает последний отрезок, чтобы сустав не выпрямлялся резко. Без полюса конечность сохраняет направление сгиба анимации.
- **`IK.LookAt`** (`bone` или `bones`, `weights`, `forward`, `maxAngle`, `speed`): наводит локальную ось кости `forward` на цель. Цепочка (позвоночник, шея, голова) делит поворот по `weights`; `maxAngle` ограничивает поворот от анимированного направления (градусы); `speed` сглаживает смену цели (1/секунду).
- **`IK.Fabrik`** (`bones`, `iterations`, `tolerance`, `pole`): цепочка любой длины, корень закреплён, последняя кость тянется к цели. `pole` скручивает внутренние суставы вокруг оси корень–кончик.
- **`IK.Ccd`** (`bones`, `iterations`, `tolerance`, `maxStep`, `limits`): циклический покоординатный спуск. `maxStep` ограничивает поворот на сустав за итерацию, а `limits` (градусы, по имени кости) ограничивают, насколько локальный поворот сустава может уйти от анимированной позы.

- **`IK.Jacobian`** (`bones`, `iterations`, `tolerance`, `damping`, `maxStep`, `limit`): метод наименьших квадратов с затуханием по трём осям вращения на сустав. Все суставы двигаются вместе, что выглядит плавно на длинных цепочках и справляется с целями вблизи прямых поз.
- **`IK.Spline`** (`bones`, `points`, `offset`): цепочка следует кривой Катмулла–Рома через `points` (узлы, `{x, y, z}` или функция, возвращающая список). Первая кость остаётся; кости сохраняют длины; `offset` сдвигает цепочку вдоль кривой.
- **`IK.FK`** (`bones`, `rotation`, `falloff`, `mode`, либо `pose = { Bone = {x, y, z} }`): ставит кости по углам Эйлера (градусы, Z·Y·X), а не тянется к цели.

Используйте TwoBone для конечностей, LookAt для голов и турелей, FABRIK или Jacobian для длинных цепочек, CCD,
когда суставам нужны пределы, Spline для хвостов и верёвок и FK для процедурных поз.

## Доступ к позам костей

`IK.Skeleton.new(model)` оборачивает созданную модель. Позиции и повороты — в пространстве модели; повороты —
кватернионы `{x, y, z, w}` (помощники есть в `IK.Quat`).

```lua
local skeleton = IK.Skeleton.new(model)
local x, y, z = skeleton:getPosition('mixamorig:Head')   -- model space
local wx, wy, wz = skeleton:toWorld(x, y, z)
skeleton:getRotation(bone)                               -- global rotation (shared table)
skeleton:getLocalRotation(bone)                          -- copy of the local rotation
skeleton:setRotation(bone, q)                            -- global
skeleton:setLocalRotation(bone, q)
skeleton:rotate(bone, delta)                             -- apply a global delta rotation
skeleton:aim(bone, child, x, y, z)                       -- turn bone so `child` points at (x, y, z)
```

Глобальные преобразования выводятся из текущих локальных поз, поэтому правка видна следующему запросу сразу.
Кости, заданные матрицами (не TRS), управляться не могут.

## Написание решателя

```lua
local Modifier = require('source.engine.plugins').require('ik').SkeletonModifier
local MyIK = Modifier.extend()
function MyIK.new(settings) local self = setmetatable({}, MyIK); self:configure(settings); return self end
function MyIK:bones() return { 'Bone1', 'Bone2' } end      -- every bone solve() may rotate
function MyIK:solve(skeleton, dt)
    local x, y, z = self:modelPoint(skeleton, self.target)   -- target in model space
    if x then skeleton:aim('Bone1', 'Bone2', x, y, z) end
end
```

`bones()` позволяет базовому классу смешивать по `influence` и рисовать отладочный оверлей. Чтобы предложить
новый решатель и как тип узла, добавьте его в `TYPES` и `SOLVERS` в `nodes/inverseKinematics3D.lua`, покажите его
настройки через `visibleWhen = only('MyType')` и добавьте тест рядом с `v108_5/ikNode.lua`. Сцена `ikLab`
показывает решатели на XBot с переключателями influence и debug.
