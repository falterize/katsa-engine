# Ваша первая 3D-игра: игрок

В стартовом проекте уже есть ходящая капсула. На этой странице вы прочитаете, как она работает, настроите её и добавите возврат на старт.

**Вы узнаете**

- как *действия* ввода заменяют проверки клавиш,
- как персонаж движется через физику,
- как камера следует за узлом.

## Действия ввода

Игра никогда не спрашивает «нажата ли W?». Она спрашивает про *действие*. Действия перечислены в `conf.lua` сцены, у каждого — клавиши, кнопки и направления стика, которые его вызывают:

```lua
return {
    input = {
        moveLeft = { 'key:a', 'key:left', 'axis:leftx.left' },
        moveRight = { 'key:d', 'key:right', 'axis:leftx.right' },
        moveForward = { 'key:w', 'key:up', 'axis:lefty.up' },
        moveBack = { 'key:s', 'key:down', 'axis:lefty.down' },
        jump = { 'key:space', 'pad:a' },
    },
}
```

Поэтому одна и та же игра работает и с клавиатурой, и с геймпадом. Чтобы игрок мог пользоваться другой клавишей, добавьте имя в список. Код читает действия из `scene.input.map`:

```lua
-- fragment
local map = self.scene.input.map
local move = map:getWorldVector('moveLeft', 'moveRight', 'moveForward', 'moveBack')
if map:justPressed('jump') then
    self.character:jump()
end
```

`getWorldVector` объединяет четыре действия в пару чисел от -1 до 1. `justPressed` истинно в единственный кадр, когда действие началось.

## Персонаж

`player.lua` создаёт `Body3D` с именем `Player`, капсульный коллайдер и капсульный меш, а затем оборачивает тело в *контроллер персонажа*. Двигает он: разгоняется, останавливается на склонах, знает, стоит ли игрок на земле, и прыгает. Ваш код лишь говорит, куда идти:

- `character:setMove(x, z)` задаёт желаемое направление,
- `character:jump()` прыгает, если игрок стоит на земле.

Контроллер толкает тело раз за **шаг физики**, а не раз за кадр. Шаг физики имеет постоянную длину, поэтому игра идёт одинаково на быстром и медленном компьютере. Строка `scene.physics3D.beforeStep = ...` подключает его.

## Камера

`Camera3D` — глаз мира; мир рисует через свою `currentCamera`. `Player:follow()` каждый кадр ставит камеру на постоянное смещение от игрока. У камеры нет контроллера, поэтому слежение — обычное присваивание: просто, а движение точное.

## Замените player.lua

Эта версия чуть повышает скорость и прыжок, помнит стартовую позицию в `SPAWN` и добавляет `respawn()`, который нужен следующим страницам после победы.

```lua title="game/scenes/start/scripts/player.lua"
-- The player: a capsule body that walks with WASD or a stick and jumps with Space, and a camera
-- that follows it from behind.
local Character = require('source.engine.physics.3d.character')

local Player = {}
Player.__index = Player

local HEIGHT, RADIUS = 1.8, 0.4
local SPAWN = { 0, 2, 0 } -- where the player starts and returns to after a fall
local CAMERA_OFFSET = { 0, 5, -9 } -- behind and above the player (the player faces +Z)

function Player.create(scene, world)
    local body = world:create('Body3D', {
        name = 'Player',
        position = SPAWN,
        friction = 0.2,
    })
    body:addCollider({
        name = 'PlayerCollider',
        shape = 'Capsule',
        size = { RADIUS * 2, HEIGHT, RADIUS * 2 },
    })
    world:create('Mesh3D', {
        name = 'PlayerMesh',
        shape = 'Capsule',
        size = { RADIUS * 2, HEIGHT, RADIUS * 2 },
        color = { 0.95, 0.35, 0.3 },
        castShadow = true,
    }, body)

    local camera = world:create('Camera3D', { name = 'Camera' })
    world.currentCamera = camera

    local self = setmetatable({ scene = scene, body = body, camera = camera }, Player)
    body:update(0)
    self.character = Character.new(body.physics, nil, {
        radius = RADIUS,
        height = HEIGHT,
        speed = 7,
        jumpSpeed = 9,
        acceleration = 200,
        airAcceleration = 80,
        groundTolerance = 0.3,
    })
    -- The character pushes the body once per fixed physics step, not once per frame.
    scene.physics3D.beforeStep = function()
        self.character:step()
    end
    self:follow(0)
    return self
end

-- Reads the input actions and hands the move to the character before the physics step.
function Player:update()
    local map = self.scene.input.map
    local move = map:getWorldVector('moveLeft', 'moveRight', 'moveForward', 'moveBack')
    self.character:setMove(move[1], move[2])
    if map:justPressed('jump') then
        self.character:jump()
    end
    if self.body.position[2] < -20 then
        self.body.physics:teleport(SPAWN)
        self.body.physics:setVelocity({ 0, 0, 0 })
    end
end

function Player:follow()
    local p = self.body.position
    self.camera.position = {
        p[1] + CAMERA_OFFSET[1],
        p[2] + CAMERA_OFFSET[2],
        p[3] + CAMERA_OFFSET[3],
    }
    self.camera.rotation = { -25, 0, 0 }
end

-- Puts the player back at the start, standing still.
function Player:respawn()
    self.body.physics:teleport(SPAWN)
    self.body.physics:setVelocity({ 0, 0, 0 })
end

function Player:destroy() end

return Player
```

Запустите игру. Капсула стала быстрее и прыгает выше. Сойдите с земли — после падения ниже -20 метров вы снова окажетесь на старте.

!!! note
    Имя `Player` важно: монеты на следующей странице ищут именно его. Имя узла не обязано быть уникальным, но код, который ищет узел по имени, хочет одно.

**Дальше:** [Монеты](05-coins.md).
