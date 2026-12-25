# Персонажи

Капсула, которая ходит, бегает, прыгает и скользит вдоль стен. Её собирает ваш проект из тела, коллайдера и лучей.

**Вы узнаете**

- как настроить тело персонажа,
- как найти землю лучами и двигать персонажа через скорость,
- как настроить ощущение: время койота и буфер прыжка.

В движке нет класса персонажа: персонаж — это ваш код, и каждая игра настраивает его по-своему. В проекте, который создаёт `createProject.py`, готовый персонаж лежит в `scenes/start/scripts/player/player.lua`; эта страница разбирает, как он устроен.

## Тело

Персонаж — обычный `Body3D` с коллайдером-капсулой. Три настройки заставляют его вести себя как человек, а не как катящаяся таблетка:

```lua
-- fragment
local body = world:create('Body3D', {
    name = 'Player',
    position = { 0, 2, 0 },
    rotationFactor = { 0, 0, 0 },   -- never tips over
    friction = 0,                   -- slides along walls instead of sticking to them
    autoSleep = false,              -- keeps reading input while it stands still
})
world:create('Collider3D', { shape = 'Capsule', size = { 0.8, 1.8, 0.8 } }, body)
local look = world:create('Mesh3D', { shape = 'Capsule', size = { 0.8, 1.8, 0.8 } }, body)
```

Само тело никогда не поворачивается; модель (`look`) — дочерний узел, который вы поворачиваете в сторону ходьбы.

## Один шаг физики

Двигайте персонажа один раз за фиксированный шаг физики, тогда он играется одинаково при любой частоте кадров. `beforeStep` физики вызывается перед каждым шагом:

```lua
-- fragment
physics.beforeStep = function(_, stepTime)
    player:step(stepTime)
end
```

Шаг находит землю, меняет скорость в сторону нужной и прыгает:

```lua
-- fragment
function Player:step(dt)
    local p, v = self.body.position, self.body.physics:getVelocity(self.velocity)
    -- Rising fast means a jump has just started: no ground then.
    self.grounded = v[2] < RISE_SPEED and self:groundBelow(p)
    self.sinceGrounded = self.grounded and 0 or self.sinceGrounded + dt
    local change = (self.grounded and ACCELERATION or AIR_ACCELERATION) * dt
    v[1] = approach(v[1], self.moveX * self.speed, change)
    v[3] = approach(v[3], self.moveZ * self.speed, change)
    if self.jumpTime > 0 and self.sinceGrounded <= COYOTE_TIME then
        v[2], self.jumpTime, self.sinceGrounded = JUMP_SPEED, 0, math.huge
    end
    self.jumpTime = math.max(0, self.jumpTime - dt)
    self.body.physics:setVelocity(v)
end
```

`approach` сдвигает число к цели не больше чем на заданную величину. Вертикальную скорость ведёт гравитация, кроме момента прыжка. Меньшее ускорение в воздухе даёт там меньше управления.

## Поиск земли

Короткие лучи вниз от ног говорят, стоит ли персонаж. Один луч из центра промахивается мимо земли на краю уступа, поэтому заготовка пускает пять: из центра и из четырёх точек вокруг. Попадание засчитывается, только если поверхность не слишком крутая:

```lua
-- fragment
local MIN_GROUND_NORMAL = math.cos(math.rad(50))   -- the steepest walkable slope

local solid = function(other)                    -- every solid body but the player's own
    return other ~= body.physics and other.canCollide
end

local hit = physics:raycast(from, to, solid)      -- from the feet to a little below them
local standing = hit ~= nil and hit.normal[2] >= MIN_GROUND_NORMAL
```

## Движение туда, куда смотрит камера

Ввод даёт направление на экране: x вправо, y вперёд. Поверните его на рыскание (yaw) камеры, чтобы получить направление в мире:

```lua
-- fragment
local cos, sin = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
moveX, moveZ = x * cos + y * sin, y * cos - x * sin
```

Персонаж под управлением ИИ пропускает этот шаг и ходит по осям мира. Камера заготовки (`playerCamera.lua`) облетает игрока, следует за его **отрисовываемой** позицией (`getRenderWorldPosition`: интерполированная поза, которую видно на экране, поэтому камера не дрожит) и выходит перед стенами по собственному лучу.

## Ощущение

| Значение в заготовке | Смысл |
| --- | --- |
| `WALK_SPEED`, `RUN_SPEED`, `JUMP_SPEED` | метры в секунду |
| `ACCELERATION`, `AIR_ACCELERATION` | как быстро меняется скорость на земле и в воздухе |
| `MAX_SLOPE` | самый крутой проходимый склон (50 градусов) |
| `GROUND_TOLERANCE` | насколько ниже ног ещё считается землёй |
| `COYOTE_TIME` | сколько секунд после схода с уступа прыжок ещё срабатывает (0.1) |
| `JUMP_BUFFER` | сколько секунд нажатие прыжка помнится до приземления (0.12) |

Время койота и буфер прыжка делают платформер прощающим: игрок прыгает через мгновение после того, как сбежал с края, и прыжок срабатывает, даже если нажат чуть раньше приземления.

## Стоять на движущемся

На движущейся платформе прибавьте к нужной скорости скорость платформы под ногами: попадание луча земли называет тело, в которое попало (`hit.node`), а `hit.node.physics:getPointVelocity(hit.position)` возвращает скорость этой точки, в том числе у вращающегося тела.

## Поворот и анимация

Поворачивайте модель по скорости (`look.rotation = { 0, yaw, 0 }`, где `yaw = atan2(vx, vz)` в градусах) и передавайте [дереву анимаций](../3d/12-animation-trees.md) `speed` и `grounded`, чтобы выбирать клипы ходьбы, бега и прыжка.

**Дальше:** [Транспорт](06-vehicles.md).
