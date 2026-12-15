# Ваша первая 3D-игра: текст на экране

Счётчик монет — это текст на экране. Экран — тоже мир: `World2D`, лежащий внутри 3D-мира.

**Вы узнаете**

- как виджеты экрана раскладываются пикселями и долями,
- как создать и менять `Label`,
- как скрыть и показать узел.

## Экран — это World2D

`scene.root:find('World3D/World2D')` — это экран. Виджеты кладут в его слой `content`. Раскладка задаётся четырьмя числами: `position = { xScale, xOffset, yScale, yOffset }`. *Scale* — доля родителя (0.5 — середина), *offset* — пиксели. Значит, `{ 0, 20, 0, 16 }` — 20 пикселей от левого края и 16 от верхнего, а `{ 0.5, -300, 0.4, 0 }` при ширине 600 пикселей центрирует по горизонтали и опускает на 40% высоты.

## Небольшой модуль HUD

`hud.lua` создаёт два лейбла — счётчик, который виден всегда, и сообщение, скрытое вначале, — и даёт три функции. Больше ничто в игре лейблов не трогает.

```lua title="game/scenes/start/scripts/hud.lua"
-- The screen text: the coin counter and the message at the end of a run.
local Hud = {}
Hud.__index = Hud

function Hud.create(scene)
    -- The 2D world inside the 3D world is the screen; `content` is the layer for your widgets.
    local ui = scene.root:find('World3D/World2D')
    local self = setmetatable({}, Hud)
    self.counter = ui:create('Label', {
        name = 'Counter',
        position = { 0, 20, 0, 16 },
        size = { 0, 260, 0, 44 },
        text = '',
        fontSize = 30,
        textColor = { 1, 0.9, 0.3 },
        backgroundTransparency = 1,
    }, ui.content)
    self.message = ui:create('Label', {
        name = 'Message',
        position = { 0.5, -300, 0.4, 0 },
        size = { 0, 600, 0, 120 },
        text = '',
        fontSize = 36,
        textColor = { 1, 1, 1 },
        backgroundTransparency = 1,
        visible = false,
    }, ui.content)
    return self
end

function Hud:setCoins(count, total)
    self.counter.text = ('Coins: %d / %d'):format(count, total)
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

У `Label` есть `text`, `fontSize` и `textColor`, а фон прозрачен при `backgroundTransparency = 1`. Смена `text` перерисовывает его.

## Используйте его в игре

Замените `game.lua`. Колбэк монет теперь обновляет счётчик, а не печатает.

```lua title="game/scenes/start/scripts/game.lua"
-- The game: puts the level, the player and the coins into the world and steps them each frame.
local Game = {}
Game.__index = Game

local COINS = {
    { 6, 3, 4 },
    { 13, 5, 4 },
    { 19, 7, 9 },
    { 12, 8.5, 18 },
    { -6, 1, 6 },
}

function Game.create(scene, context)
    local world = scene.root:find('World3D')
    scene:createPhysics3D({ unitsPerMeter = 1, interpolate = true })
    world.physics = scene.physics3D

    local self = setmetatable({ scene = scene, world = world }, Game)
    context:require('scripts.level').build(world)
    self.player = context:require('scripts.player').create(scene, world)
    self.hud = context:require('scripts.hud').create(scene)
    self.coins = context:require('scripts.coins').create(world, COINS, function(total)
        self.hud:setCoins(total, #COINS)
    end)
    self.hud:setCoins(0, #COINS)
    return self
end

function Game:update(dt)
    local scene = self.scene
    local dt3D = scene.time:scaled(self.world)
    self.player:update(dt3D)
    scene.physics3D:update(dt3D)
    self.world:updateNodes(dt3D)
    self.coins:update(dt3D)
    self.player:follow(dt3D)
end

function Game:destroy()
    self.player:destroy()
end

return Game
```

Запустите игру: `Coins: 0 / 5` в левом верхнем углу, растущее по мере сбора. Скрытое сообщение пригодится на следующей странице.

!!! tip
    Нажмите **F2**, чтобы открыть панель редактора. Она показывает работающее дерево узлов и свойства выбранного узла: найдите `Counter` под `World2D`, чтобы увидеть заданные вами значения.

**Дальше:** [Победа, перезапуск и сохранение](07-win-restart-save.md).
