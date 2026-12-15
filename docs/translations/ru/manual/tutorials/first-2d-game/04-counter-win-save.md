# Ваша первая 2D-игра: счётчик, победа и сохранение

У игры появляются текст на экране, конец и запомненное лучшее время. Код — как в 3D-игре, только вместо 3D-мира 2D-мир.

**Вы узнаете**

- чем экранные лейблы отличаются от пространственных 2D-узлов,
- те же шаги победы, перезапуска и сохранения в 2D.

## Экранные виджеты и узлы мира

У 2D-мира два вида детей:

- **Пространственные узлы** (`Body2D`, `Camera2D`, `Frame` внутри коллайдера) живут в координатах мира, двигаются вместе с камерой и используют Y вверх.
- **Экранные виджеты** (`Label`, кнопки) — дети `world.content`, камера их не двигает. Они раскладываются пикселями и долями с Y вниз: `position = { xScale, xOffset, yScale, yOffset }`.

Поэтому счётчик в `{ 0, 20, 0, 16 }` остаётся в левом верхнем углу, пока игрок идёт по уровню.

## Модуль HUD

```lua title="game/scenes/start/scripts/hud.lua"
-- The screen text: the star counter and the message at the end of a run.
local Hud = {}
Hud.__index = Hud

function Hud.create(world)
    local self = setmetatable({}, Hud)
    -- On the screen, Y grows downward: { 0, 20, 0, 16 } is 20 px from the left, 16 px from the top.
    self.counter = world:create('Label', {
        name = 'Counter',
        position = { 0, 20, 0, 16 },
        size = { 0, 260, 0, 44 },
        text = '',
        fontSize = 30,
        textColor = { 1, 1, 1 },
        backgroundTransparency = 1,
    }, world.content)
    self.message = world:create('Label', {
        name = 'Message',
        position = { 0.5, -300, 0.4, 0 },
        size = { 0, 600, 0, 120 },
        text = '',
        fontSize = 36,
        textColor = { 1, 1, 1 },
        backgroundTransparency = 1,
        visible = false,
    }, world.content)
    return self
end

function Hud:setStars(count, total)
    self.counter.text = ('Stars: %d / %d'):format(count, total)
end

function Hud:showMessage(text)
    self.message.text = text
    self.message.visible = true
end

function Hud:hideMessage()
    self.message.visible = false
end

return Hud
```

## Решает игра

`game.lua` добавляет таймер, проверку победы и лучшее время. `scene.data:scope('starhop')` — именованная папка сохранений, `save:write` и `save:read` пишут и читают в ней файл, а `restart` (R) возвращает игрока и звёзды. Это шаги [3D-игры](../first-3d-game/07-win-restart-save.md).

```lua title="game/scenes/start/scripts/game.lua"
-- The game: builds the world, counts the time, decides when a run is won and saves the best time.
local Game = {}
Game.__index = Game

-- Where the stars float (world units; the ground's top edge is at y = 0).
local STARS = {
    { 260, 60 },
    { 420, 125 },
    { 640, 205 },
    { 880, 285 },
    { 1120, 205 },
}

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

    local self = setmetatable({ scene = scene, world = world, time = 0, won = false }, Game)
    -- A scope is a named folder in the save directory of the game.
    self.save = scene.data:scope('starhop')
    context:require('scripts.level').build(world)
    self.player = context:require('scripts.player').create(scene, world)
    self.hud = context:require('scripts.hud').create(world)
    self.stars = context:require('scripts.stars').create(world, STARS, function(count)
        self:onCollect(count)
    end)
    self.hud:setStars(0, #STARS)
    return self
end

function Game:onCollect(count)
    self.hud:setStars(count, #STARS)
    if count == #STARS then
        self:win()
    end
end

function Game:win()
    self.won = true
    -- `read` returns the content, or nothing when the file does not exist yet.
    local text = self.save:read('best.txt')
    local best = tonumber(text)
    if not best or self.time < best then
        best = self.time
        self.save:write('best.txt', tostring(best))
    end
    self.hud:showMessage(('You win!  %.1f s  (best %.1f s)\nPress R to play again'):format(self.time, best))
end

function Game:restart()
    self.time, self.won = 0, false
    self.player:respawn()
    self.stars:reset()
    self.hud:setStars(0, #STARS)
    self.hud:hideMessage()
end

function Game:update(dt)
    local dt2D = self.scene.time:scaled(self.world)
    if self.scene.input.map:justPressed('restart') then
        self:restart()
    end
    if not self.won then
        self.time = self.time + dt2D
    end
    self.player:update()
    self.world.physics:update(dt2D)
    self.world:updateNodes(dt2D)
    self.stars:update()
end

function Game:destroy() end

return Game
```

Запустите игру и соберите все пять звёзд. В сообщении — ваше время и лучшее. Нажмите **R**, чтобы сыграть ещё раз.

![Star Hop: счётчик в углу, игрок на платформе, впереди звёзды](../../../images/manual/first-2d-game/play.png)

!!! note "Где файл сохранения?"
    В папке сохранений с именем `identity` (`katsa-star-hop`), файл `saves/starhop/best.txt`. Удалите его, чтобы сбросить лучшее время.

**Дальше:** [Искры](05-sparks.md).
