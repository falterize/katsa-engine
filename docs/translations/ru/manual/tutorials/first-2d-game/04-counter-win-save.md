# Счётчик, победа и сохранение

Игра получает текст на экране, конец и запоминание лучшего времени. Код тот же, что в 3D-игре, только с 2D-миром вместо 3D.

**Вы узнаете**

- чем экранные виджеты отличаются от пространственных 2D-узлов,
- те же шаги часов, победы, перезапуска и сохранения в 2D.

## Экранные виджеты и узлы мира

У 2D-мира два вида дочерних узлов:

- **Пространственные узлы** (`Body2D`, `Camera2D`, `Frame` внутри коллайдера) живут в координатах мира, двигаются вместе с камерой и используют Y вверх.
- **Экранные виджеты** (`Label`, кнопки) — дочерние узлы `world.content`, камера их не двигает. Они размещаются долями и единицами раскладки с Y вниз: `position = { scaleX, offsetX, scaleY, offsetY }`.

Поэтому счётчик в `{ 0, 24, 0, 16 }` остаётся в левом верхнем углу, пока игрок идёт по уровню.

## Интерфейс

Замените `scripts/ui/interface.lua`: счётчик звёзд, время и сообщение о конце забега. Щелчок или касание по сообщению начинает следующий забег.

```lua title="scenes/start/scripts/ui/interface.lua"
-- The screen: the star counter and the time, and the message at the end of a run.
local Interface = { className = 'Interface' }
Interface.__index = Interface

-- A line of text with no background. On the screen Y grows downward: `position` and `size` are
-- UDim2 values { scaleX, offsetX, scaleY, offsetY }.
local function label(ui, properties)
    properties.backgroundTransparency = 1
    properties.textColor = { 1, 1, 1 }
    return ui:create('Label', properties, ui.content)
end

function Interface.new(state)
    local ui = state.world2D
    local self = setmetatable({}, Interface)
    self.stars = label(ui, {
        name = 'Stars',
        position = { 0, 24, 0, 16 },
        size = { 0, 260, 0, 44 },
        align = 'Left',
        fontSize = 30,
    })
    self.time = label(ui, {
        name = 'Time',
        position = { 1, -224, 0, 16 },
        size = { 0, 200, 0, 44 },
        align = 'Right',
        fontSize = 30,
    })
    -- A click or a tap on the message starts the next run.
    self.message = label(ui, {
        name = 'Message',
        position = { 0.5, -320, 0.3, 0 },
        size = { 0, 640, 0, 120 },
        fontSize = 36,
        visible = false,
    })
    self.message.press:connect(function()
        state:restart()
    end)
    return self
end

function Interface:setStars(count, total)
    self.stars.text = ('Stars: %d / %d'):format(count, total)
end

function Interface:setTime(seconds)
    self.time.text = ('%.1f s'):format(seconds)
end

function Interface:showMessage(text)
    self.message.text = text .. '\nPress R or click here to play again'
    self.message.visible = true
end

function Interface:hideMessage()
    self.message.visible = false
end

return Interface
```

## Часы

Создайте `systems/run.lua`. Она считает время 2D-мира, пока идёт забег, и перезапускает игру по R:

```lua title="scenes/start/systems/run.lua"
-- The run: counts the time until every star is picked up and starts again on R (or Y on a gamepad).
local Run = {}
Run.__index = Run

function Run.create(state)
    return setmetatable({ state = state }, Run)
end

function Run:update2D(dt)
    local state = self.state
    if state.scene.input.map:justPressed('restart') then
        state:restart()
    end
    if not state.won then
        state.time = state.time + dt
        state.interface:setTime(state.time)
    end
end

return Run
```

и задайте ей порядок в `main.lua`, после симуляции:

```lua title="scenes/start/main.lua"
-- The scene's lifecycle. `scripts/content.lua` builds the scene; the systems in `systems/` run it
-- every frame, in the order of SYSTEMS (systems not listed run after them, by name).
local Scene = {}

local SYSTEMS = {
    simulation = { order = 10 },
    run = { order = 20 },
}

function Scene.create(scene, context)
    local state = require('scene.scripts.content').create(scene)
    scene.systems:discover(context, state, SYSTEMS)
    return state
end

function Scene.update(state, dt)
    local scene = state.scene
    scene.systems:update(dt)
    -- The worlds stand still while the window has no focus.
    if scene.focused then
        scene.systems:update3D(scene.time:scaled(state.world))
        scene.systems:update2D(scene.time:scaled(state.world2D))
    end
end

function Scene.destroy(state)
    state.scene.systems:release()
end

return Scene
```

## Решает содержимое

`content.lua` добавляет папку сохранений, проверку победы и перезапуск. Это шаги [3D-игры](../first-3d-game/07-win-restart-save.md): `scene.data:scope('starHop')` — именованная папка сохранений, `save:write` и `save:read` пишут и читают в ней файл, а `restart` возвращает игрока и звёзды.

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: a 2D world with physics, the level, the player, the stars and the
-- screen. `create` returns the scene state; it also decides when a run is won.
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
        -- A scope is a named folder in the game's save directory.
        save = scene.data:scope('starHop'),
        time = 0,
        won = false,
    }, Content)
    Level.build(world2D)
    self.player = Player.new(scene, world2D, self.physics)
    self.interface = Interface.new(self)
    self.stars = Stars.new(world2D, self.player, function(count)
        self:collected(count)
    end)
    self.interface:setStars(0, self.stars.total)
    return self
end

function Content:collected(count)
    self.interface:setStars(count, self.stars.total)
    if count == self.stars.total then
        self:win()
    end
end

-- Every star is picked up: stop the clock, keep the best time and say so.
function Content:win()
    self.won = true
    -- `read` returns nil (and the reason) while the file does not exist yet.
    local text = self.save:read('best.txt')
    local best = tonumber(text)
    if not best or self.time < best then
        best = self.time
        self.save:write('best.txt', tostring(best))
    end
    self.interface:showMessage(('You win!  %.1f s  (best %.1f s)'):format(self.time, best))
end

-- Back to the start: the player, every star and the clock.
function Content:restart()
    self.time, self.won = 0, false
    self.player:respawn()
    self.stars:reset()
    self.interface:setStars(0, self.stars.total)
    self.interface:hideMessage()
end

return Content
```

Запустите игру и соберите все пять звёзд. Сообщение покажет ваше время и лучшее. Нажмите **R** (или щёлкните по сообщению), чтобы сыграть снова.

![Star Hop: счётчик и время, игрок на земле, впереди звезда](../../../images/manual/first-2d-game/play.png)

!!! note "Где файл сохранения?"
    В папке сохранений с именем `identity` (`katsa-star-hop`), файл `saves/starHop/best.txt`. Удалите его, чтобы сбросить лучшее время.

**Дальше:** [Искры](05-sparks.md).
