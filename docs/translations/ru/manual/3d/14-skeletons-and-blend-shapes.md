# Скелеты и формы смешивания

Изгиб меша вручную: кости, которые вы позируете из кода, и морф-цели вроде улыбки.

**Вы узнаете**

- про `Bone3D` и крепление предметов к костям,
- про `Bone3D.transform`,
- про формы смешивания из ключей формы Blender,
- про рэгдоллы.

## Кости

Каждая кость скинированной модели — узел `Bone3D`. Чтобы двигать **то, что прикреплено** к кости, например оружие в руке, используйте ребёнка `Attachment3D`:

```lua
-- fragment
local hand = model.byNodeName['mixamorig:RightHand'].instance
local grip = world:create('Attachment3D', { name = 'WeaponGrip', position = { 0, 3, 0 } }, hand)
sword.parent = grip
```

`Position`, `Rotation` и `Scale` кости двигают узел и его детей, но не кожу: кожа следует за анимированным скелетом. Чтобы согнуть меш, задайте **`transform`** кости — смещение поверх анимированной позы в системе координат самой кости:

```lua
-- fragment
local head = model.byNodeName['mixamorig:Head'].instance
head.transform = CFrame.angles(0, math.rad(35), 0)    -- повернуть голову поверх анимации
head.transform = CFrame.new(0, 0, 0)                   -- обратно к чистой анимации
```

`transformPosition` (единицы модели) и `transformRotation` (градусы) — две части `transform`, они видны в инспекторе. Смещение применяется один раз за вычисление позы, до IK, поэтому не накапливается. Платят только кости с ненулевым смещением. `bone.cframe` и `bone.worldCFrame` возвращают позу с учётом смещения.

## Формы смешивания

Морф-цели glTF импортируются как формы смешивания. В Blender это **Shape Keys**; экспортируйте glTF 2.0 с включённым *Shape Keys*. Индексы с 1, форма задаётся именем или индексом.

```lua
-- fragment
local _, _, meshes = world:loadModel('scene://models/face.glb', { name = 'Face' })
local face = meshes[1]
print(face:getBlendShapeCount())            -- 0 для меша без форм
face:setBlendShapeValue('Smile', 0.7)       -- вес, обычно от 0 до 1
print(face:findBlendShapeByName('Smile'), face:getBlendShapeValue('Smile'))
```

Неизвестное имя — ошибка. Все отрисовки одного меша glTF делят веса, поэтому одна установка обновляет их все. Клип с каналом `weights` анимирует формы через `Animator`; форма, которую не анимирует ни одна дорожка, сохраняет заданное вами значение, поэтому клип и ваш скрипт могут вести разные формы одного лица.

Стоимость — `вершины x активные формы` на CPU плюс одна загрузка на изменённый меш за кадр; формы с весом 0 пропускаются. Дельты касательных игнорируются.

## Рэгдоллы

Плагин `ragdoll` (`plugins = { ragdoll = true }`) превращает скинированную гуманоидную модель в физические тела:

```lua
-- fragment
local ragdoll = world:create('Ragdoll3D', { name = 'PlayerRagdoll', source = playerBody }, model.root)
ragdoll.active = true          -- строит капсульное тело на сегмент, соединённые ограничениями
local pelvis = ragdoll:getBody('Hips')
```

Пока `active`, кости ведёт физика; выключите, и тела убираются, а анимация возвращается. `source` задаёт начальную скорость, `jointLimit` ограничивает размах в градусах, `status` говорит, почему модель не запустилась (нераспознанный скелет). Сегменты: `Hips`, `Chest`, `Head` и `UpperArm`, `Forearm`, `Hand`, `Thigh`, `Shin`, `Foot` с суффиксом `L` или `R`.

**Дальше:** [Качество рендера](15-render-quality.md).
