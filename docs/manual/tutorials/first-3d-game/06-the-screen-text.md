# Your first 3D game: the screen text

The coin counter is text on the screen. The screen is itself a world: a `World2D` that sits inside the 3D world.

**You will learn**

- how screen widgets are laid out with pixels and fractions,
- how to create and change a `Label`,
- how to hide and show a node.

## The screen is a World2D

`scene.root:find('World3D/World2D')` is the screen. Widgets go into its `content` layer. Their layout uses four numbers per axis pair: `position = { xScale, xOffset, yScale, yOffset }`. *Scale* is a fraction of the parent (0.5 is the middle), *offset* is pixels. So `{ 0, 20, 0, 16 }` is 20 pixels from the left and 16 from the top, and `{ 0.5, -300, 0.4, 0 }` with a width of 600 pixels is centered horizontally and 40% down the screen.

## A small HUD module

`hud.lua` creates two labels, a counter that is always shown and a message that starts hidden, and offers three functions. Nothing else in the game touches the labels.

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

`Label` has `text`, `fontSize` and `textColor`, and a transparent background when `backgroundTransparency = 1`. Changing `text` redraws it.

## Use it in the game

Replace `game.lua`. The coin callback now updates the counter instead of printing.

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

Run the game: `Coins: 0 / 5` in the top left corner, counting up as you collect. The hidden message is used on the next page.

!!! tip
    Press **F2** to open the editor panel. It shows the running node tree and the properties of the selected node: find `Counter` under the `World2D` to see the values you set.

**Next:** [Winning, restarting and saving](07-win-restart-save.md).
