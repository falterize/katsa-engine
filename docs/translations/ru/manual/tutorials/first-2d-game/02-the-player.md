# Ваша первая 2D-игра: игрок

Игрок — коробка, которая бегает и прыгает. Готового контроллера персонажа в 2D нет: вы сами задаёте скорость, а луч сообщает, стоит ли игрок на чём-то.

**Вы узнаете**

- как двигать `Body2D`, задавая скорость,
- как луч определяет, стоит ли игрок на земле,
- как `Camera2D` следует за узлом.

## Движение тела

`body.physics` — живое физическое тело. `getLinearVelocity()` возвращает скорость двумя числами, `setLinearVelocity(x, y)` задаёт её. Каждый кадр игрок делает два дела:

1. Задаёт горизонтальную скорость по вводу: `map:getAxis('moveLeft', 'moveRight')` равно -1, 0 или 1 (или промежуточному значению на стике), скорость — это число, умноженное на `SPEED`.
2. Сохраняет вертикальную скорость, которую дала телу гравитация, если игрок не прыгает: тогда она равна `JUMP_SPEED`.

## Стоять на земле

Прыжок разрешён, только когда под ногами что-то твёрдое. Код пускает луч из центра игрока вниз до точки на 3 единицы ниже ступней: `world.physics:raycast(start, finish, filter, hit)`. Функция `filter` пропускает самого игрока и триггеры (звёзды на следующей странице); у попадания есть `normal`, показывающая, куда смотрит поверхность, а `normal[2] > 0.4` означает «пол, а не стена». Ещё `vy <= 1`: игрок, который ещё поднимается, не считается стоящим.

## Камера

`Camera2D` с `followTarget = body` держит игрока в кадре. `offset = { 0, 120 }` сдвигает точку, на которую смотрит камера, на 120 единиц вверх: игрок оказывается в нижней половине экрана, и видно платформы выше.

## Замените player.lua

```lua title="game/scenes/start/scripts/player.lua"
-- The player: a box that runs left and right and jumps, and a camera that follows it.
local Player = {}
Player.__index = Player

local WIDTH, HEIGHT = 28, 40
local SPAWN = { 120, 40 } -- where the player starts and returns to after a fall
local SPEED = 220 -- horizontal speed, units per second
local JUMP_SPEED = 330 -- upward speed at the moment of the jump

function Player.create(scene, world)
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

    local self = setmetatable({ scene = scene, world = world, body = body }, Player)
    -- A ray that points down from the player's center finds the floor under its feet.
    self.start, self.finish, self.hit = {}, {}, {}
    self.filter = function(other)
        return other.node ~= body and other.node.isTrigger ~= true
    end
    return self
end

-- True when a solid surface is just under the player's feet and the player is not rising.
function Player:onGround()
    local x, y = self.body.physics:getPosition()
    local vx, vy = self.body.physics:getLinearVelocity()
    self.start[1], self.start[2] = x, y
    self.finish[1], self.finish[2] = x, y - HEIGHT / 2 - 3
    local hit = self.world.physics:raycast(self.start, self.finish, self.filter, self.hit)
    return hit ~= nil and hit.normal[2] > 0.4 and vy <= 1
end

function Player:update()
    local map = self.scene.input.map
    local physics = self.body.physics
    local _, vy = physics:getLinearVelocity()
    if map:justPressed('jump') and self:onGround() then
        vy = JUMP_SPEED
    end
    local move = map:getAxis('moveLeft', 'moveRight')
    physics:setLinearVelocity(move * SPEED, vy)
    if self.body.position[2] < -300 then
        self:respawn()
    end
end

-- Puts the player back at the start, standing still.
function Player:respawn()
    self.body.physics:teleport(SPAWN, 0)
    self.body.physics:setLinearVelocity(0, 0)
end

return Player
```

## Обновите game.lua

Теперь `game.lua` создаёт игрока и каждый кадр вызывает `self.player:update()` (до шага физики, чтобы новая скорость применилась сразу). Неподвижная `Camera2D` предыдущей страницы переехала в игрока, поэтому из `game.lua` она убрана.

```lua title="game/scenes/start/scripts/game.lua"
-- The game: a 2D world with physics, a camera and a level. Everything below `create` runs
-- every frame.
local Game = {}
Game.__index = Game

function Game.create(scene, context)
    -- The 2D world of the scene. `Fit` scales the whole picture to the window.
    local world = scene.root:find('World3D/World2D')
    world.layoutMode = 'Fit'
    -- Gravity is in 2D units per second squared; `{ 0, -1 }` points down (Y is up).
    scene:createPhysics2D({
        unitsPerMeter = 64,
        gravity = 700,
        gravityDirection = { 0, -1 },
        fixedDelta = 1 / 60,
        interpolate = true,
    })

    local self = setmetatable({ scene = scene, world = world }, Game)
    context:require('scripts.level').build(world)
    self.player = context:require('scripts.player').create(scene, world)
    return self
end

function Game:update(dt)
    local dt2D = self.scene.time:scaled(self.world)
    self.player:update()
    self.world.physics:update(dt2D)
    self.world:updateNodes(dt2D)
end

function Game:destroy() end

return Game
```

Запустите игру. Красная коробка падает на землю; бегайте на **A D** или стрелках, прыгайте на **Пробел**, **W** или стрелку вверх. Камера следует. Упадите за край земли — игрок вернётся на старт, когда упадёт достаточно далеко (`y < -300`).

!!! tip
    Меняйте `SPEED` и `JUMP_SPEED` и смотрите, как меняется ощущение. Высота прыжка при гравитации предыдущей страницы около `JUMP_SPEED² / (2 · 700)` единиц: 330 даёт около 78, чуть меньше 80 между платформами. Платформы расставлены так, что прыжок едва достаёт до следующей.

**Дальше:** [Звёзды](03-stars.md).
