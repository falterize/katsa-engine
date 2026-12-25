# Игрок

Игрок — коробка, которая бегает и прыгает. Класса персонажа в движке нет: вы сами задаёте скорость, а луч говорит, стоит ли игрок на чём-то.

**Вы узнаете**

- как двигать `Body2D`, задавая ему скорость,
- как лучом узнать, стоит ли игрок на земле,
- как `Camera2D` следует за узлом.

## Движение тела

`body.physics` — живое физическое тело. `getVelocity(out)` записывает в `out` его скорость `{ x, y }`, а `setVelocity(v)` задаёт её — те же вызовы, что у 3D-тела. Каждый кадр игрок делает две вещи:

1. Задаёт горизонтальную скорость по вводу: `map:getAxis('moveLeft', 'moveRight')` равно -1, 0 или 1 (или любому значению между ними на стике), и скорость — это оно, умноженное на `SPEED`.
2. Оставляет вертикальную скорость, которую телу дала гравитация, кроме прыжка: тогда она равна `JUMP_SPEED`.

## Стоять на земле

Прыжок разрешён, только когда прямо под ногами что-то твёрдое. Код пускает луч из центра игрока вниз до точки на 3 единицы ниже ног: `physics:raycast(from, to, filter, hit)`. Функция `filter` пропускает самого игрока и триггеры (звёзды со следующей страницы); у попадания есть `normal`, показывающая, куда смотрит поверхность, и `normal[2] > 0.4` значит «пол, а не стена». Ещё `v[2] <= 1`: игрок, который ещё поднимается, не считается стоящим.

## Камера

`Camera2D` с `followTarget = body` держит игрока в кадре; она следует за отрисовываемой (интерполированной) позой, поэтому не дрожит. `offset = { 0, 120 }` сдвигает точку, на которую смотрит камера, на 120 единиц вверх, поэтому игрок оказывается в нижней половине экрана и видно платформы над ним.

## Замените player.lua

Замените `scripts/player/player.lua` на 2D-игрока. Имя класса остаётся `Player`.

```lua title="scenes/start/scripts/player/player.lua"
-- The player: a box that runs left and right and jumps, and a camera that follows it.
local Player = { className = 'Player' }
Player.__index = Player

local WIDTH, HEIGHT = 28, 40
local SPAWN = { 120, 40 } -- where the player starts and returns to after a fall
local SPEED = 220 -- horizontal speed, units per second
local JUMP_SPEED = 330 -- upward speed at the moment of the jump
local FALL_LIMIT = -300 -- below this height the player falls back to SPAWN

function Player.new(scene, world, physics)
    local body = world:create('Body2D', {
        name = 'Player',
        position = SPAWN,
        -- The player never tips over, and does not drag along walls or floors.
        fixedRotation = true,
        friction = 0,
        autoSleep = false,
    })
    local collider = world:create('Collider2D', {
        name = 'PlayerCollider',
        size = { WIDTH, HEIGHT },
    }, body)
    world:create('Frame', {
        name = 'PlayerVisual',
        size = { 1, 0, 1, 0 },
        backgroundColor = { 0.95, 0.35, 0.3 },
    }, collider)
    world:create('Camera2D', {
        name = 'Camera',
        followTarget = body,
        -- Look a little above the player, so there is more sky than ground on screen.
        offset = { 0, 120 },
    })
    local self = setmetatable({
        map = scene.input.map,
        physics = physics,
        body = body,
        velocity = {},
        rayStart = {},
        rayEnd = {},
        hit = {},
    }, Player)
    -- The ray sees every solid body but the player's own.
    self.solid = function(other)
        return other.node ~= body and other.node.isTrigger ~= true
    end
    return self
end

-- True when a solid surface is just under the player's feet and the player is not rising.
function Player:onGround()
    local p, v = self.body.position, self.body.physics:getVelocity(self.velocity)
    self.rayStart[1], self.rayStart[2] = p[1], p[2]
    self.rayEnd[1], self.rayEnd[2] = p[1], p[2] - HEIGHT / 2 - 3
    local hit = self.physics:raycast(self.rayStart, self.rayEnd, self.solid, self.hit)
    return hit ~= nil and hit.normal[2] > 0.4 and v[2] <= 1
end

function Player:update()
    local v = self.body.physics:getVelocity(self.velocity)
    if self.map:justPressed('jump') and self:onGround() then
        v[2] = JUMP_SPEED
    end
    v[1] = self.map:getAxis('moveLeft', 'moveRight') * SPEED
    self.body.physics:setVelocity(v)
    if self.body.position[2] < FALL_LIMIT then
        self:respawn()
    end
end

-- Puts the player back at the start, standing still.
function Player:respawn()
    self.body.physics:teleport(SPAWN, 0)
    self.body.physics:setVelocity({ 0, 0 })
end

return Player
```

## Добавьте его в сцену

Содержимое создаёт игрока (неподвижной камеры со страницы 1 больше нет: игрок создаёт свою), а симуляция вызывает `player:update()` до шага физики, чтобы новая скорость применилась сразу.

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: a 2D world with physics, the level and the player. `create` returns the scene
-- state that main.lua hands to the systems.
local Content = {}
Content.__index = Content

function Content.create(scene)
    local world = scene.root:find('World3D')
    -- The 2D world of the scene. `Fit` scales the whole picture to the window.
    local world2D = world:find('World2D')
    world2D.layoutMode = 'Fit'
    local self = setmetatable({
        scene = scene,
        world = world,
        world2D = world2D,
        -- Gravity is in 2D units per second squared; `{ 0, -1 }` points down (Y is up).
        physics = scene:createPhysics2D({
            unitsPerMeter = 64,
            gravity = 700,
            gravityDirection = { 0, -1 },
            interpolate = true,
        }),
    }, Content)
    Level.build(world2D)
    self.player = Player.new(scene, world2D, self.physics)
    return self
end

return Content
```

```lua title="scenes/start/systems/simulation.lua"
-- Runs the 2D world every focused frame, in a fixed order: the player reads the input and sets its
-- speed, the physics steps and the nodes update (the camera follows the player). `dt` is the 2D
-- world's time (see main.lua).
local Simulation = {}
Simulation.__index = Simulation

function Simulation.create(state)
    return setmetatable({ state = state }, Simulation)
end

function Simulation:update2D(dt)
    local state = self.state
    state.player:update()
    state.physics:update(dt)
    state.world2D:updateNodes(dt)
end

return Simulation
```

Запустите игру. Красная коробка падает на землю; бегите на **A D** или стрелки, прыгайте на **Пробел**, **W** или стрелку вверх. Камера следует за игроком. Упадите с края земли — когда игрок упадёт достаточно низко (`FALL_LIMIT`), он вернётся на старт.

!!! tip
    Поменяйте `SPEED` и `JUMP_SPEED` и посмотрите, как изменится игра. Высота прыжка — примерно `JUMP_SPEED² / (2 · 700)` единиц при гравитации с прошлой страницы: 330 даёт около 78 единиц, чуть меньше 80 между платформами. Платформы расставлены так, что прыжок едва достаёт до следующей.

**Дальше:** [Звёзды](03-stars.md).
