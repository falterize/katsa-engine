# Соединения

Ограничения связывают два тела: дверь на петле, верёвка, пружина, колесо машины.

**Вы узнаете**

- как соединить два тела через точки крепления,
- какие бывают 2D-ограничения,
- про пределы, моторы и разрыв.

## Точки крепления и ограничение

Каждый конец ограничения — `Attachment2D`: точка на теле. Создайте по одному под каждым телом, затем ограничение, называющее оба:

```lua
-- example
local anchor = ui:create('Body2D', { name = 'Anchor', bodyType = 'Static', position = { 0, 300 } })
local ball = ui:create('Body2D', { name = 'Ball', position = { 150, 300 } })
ui:create('Collider2D', { shape = 'Circle', size = { 30, 30 } }, ball)

local a = ui:create('Attachment2D', { position = { 0, 0 } }, anchor)
local b = ui:create('Attachment2D', { position = { 0, 0 } }, ball)
local rope = ui:create('RopeConstraint2D', {
    attachment0 = a,
    attachment1 = b,
    maxLength = 150,
    allowCollision = false,
}, ui)
print(rope.status)
```

Оба тела должны быть в одном мире, и обе точки крепления должны быть заданы: пока нет, `status` говорит `Waiting for attachments`. Ограничение — узел: уничтожьте его, и соединения нет. `enabled = false` освобождает соединение, `true` строит заново.

## Виды

| Узел | Что делает |
| --- | --- |
| `HingeConstraint2D` | вращается вокруг точки; `limitsEnabled`, `lowerLimit`, `upperLimit` в градусах, `motorEnabled`, `motorSpeed`, `motorForce` (наибольший момент) |
| `BallSocketConstraint2D` | шарнир со свободным вращением по умолчанию |
| `PrismaticConstraint2D` | скользит вдоль оси X у `attachment0`, с линейными пределами и мотором |
| `WeldConstraint2D` | склеивает два тела; `frequency` и `dampingRatio` смягчают сварку |
| `RopeConstraint2D` | максимальное расстояние (`maxLength`) |
| `DistanceConstraint2D` | фиксированное расстояние (`length`) |
| `SpringConstraint2D` | пружина расстояния: `length`, `frequency` (жёсткость в герцах), `dampingRatio` (от 0 до 1) |
| `WheelConstraint2D` | подвеска вдоль оси X у `attachment0` и необязательный мотор |
| `PulleyConstraint2D` | два тела на верёвке через неподвижные `groundAnchor0` и `groundAnchor1`, с `ratio` |
| `GearConstraint2D` | связывает два шарнира или поступательных соединения (`joint0`, `joint1`) через `ratio` |
| `MotorConstraint2D` | приводит относительное движение с `maxForce` и `maxTorque` |
| `FrictionConstraint2D` | «трение» вида сверху с `maxForce` и `maxTorque` |
| `MouseConstraint2D` | тянет `attachment1` к цели в мире: так тело перетаскивают мышью |

## Дверь и подъёмный мост

```lua
-- fragment
local hinge = ui:create('HingeConstraint2D', {
    attachment0 = frameAttachment,
    attachment1 = doorAttachment,
    limitsEnabled = true,
    lowerLimit = -90,
    upperLimit = 0,
}, ui)
```

## Разрыв

`breakForce` и `breakTorque` задают предел, выше которого ограничение рвётся (0 — не рвётся никогда). `constraint.isBroken` сообщает об этом; `constraint:repair()` соединяет заново. Слушайте сигнал `broken`, чтобы в момент разрыва проиграть звук или выпустить частицы.

!!! tip
    Для неподвижной опоры в мире используйте статическое тело: прикрепите соединение к нему и держите там, где должен висеть механизм.

**Дальше:** [2D-эффекты](06-2d-effects.md).
