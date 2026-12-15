# Your first 2D game: counter, win and save

The game gets its screen text, an end and a remembered best time. The code is the 3D game's, with the 2D world in place of the 3D one.

**You will learn**

- how screen labels differ from spatial 2D nodes,
- the same win, restart and save steps in 2D.

## Screen widgets and world nodes

A 2D world has two kinds of children:

- **Spatial nodes** (`Body2D`, `Camera2D`, a `Frame` inside a collider) live in world coordinates, move with the camera and use Y up.
- **Screen widgets** (`Label`, buttons) are children of `world.content` and are not moved by the camera. They are laid out in pixels and fractions with Y down: `position = { xScale, xOffset, yScale, yOffset }`.

So the counter at `{ 0, 20, 0, 16 }` stays in the top left corner while the player moves through the level.

## The HUD module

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

## The game decides

`game.lua` adds the timer, the win check and the best time. `scene.data:scope('starhop')` is a named save folder, `save:write` and `save:read` write and read a file in it, and `restart` (R) puts the player and the stars back. These are the steps of [the 3D game](../first-3d-game/07-win-restart-save.md).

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

Run the game and collect all five stars. The message shows your time and the best. Press **R** to play again.

![Star Hop: the counter in the corner, the player on a platform, stars ahead](../../../images/manual/first-2d-game/play.png)

!!! note "Where is the save file?"
    In the save folder named after `identity` (`katsa-star-hop`), file `saves/starhop/best.txt`. Delete it to reset the best time.

**Next:** [Sparks](05-sparks.md).
