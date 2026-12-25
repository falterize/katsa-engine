# The screen text

The count belongs on the screen. Text is a `Label` node in the 2D world that lies over the 3D view.

**You will learn**

- where the screen widgets live,
- how `position` and `size` place a widget,
- how to change a label from the game.

## The screen is a world too

Every 3D world has a `World2D` child: the screen. Its `content` node is where your widgets go, and they are drawn over the 3D view. The starter's `interface.lua` already uses it for the line that lists the controls (and, on a phone, for the touch controls).

`position` and `size` are **UDim2** values, four numbers `{ scaleX, offsetX, scaleY, offsetY }`: a fraction of the screen plus an offset in layout units. `{ 0, 24, 0, 16 }` is 24 units from the left and 16 from the top; `{ 1, -224, 0, 16 }` would be 224 units left of the right edge. The layout scales with the window, so the same numbers work on every screen.

## The counter

Replace `interface.lua`. A small `label` function makes a line of text with no background; the interface keeps the counter and sets its text in `setCoins`.

```lua title="scenes/start/scripts/ui/interface.lua"
-- The screen: the coin counter, a line that lists the controls, and on a phone or tablet the touch
-- controls.
local Interface = { className = 'Interface' }
Interface.__index = Interface

local CONTROLS = 'WASD / left stick: move    Mouse / right stick: look    Space / A: jump    '
    .. 'Shift / L3: run    Wheel / d-pad: zoom    Esc: free the mouse'

-- A line of text with no background. `position` and `size` are UDim2: { scaleX, offsetX, scaleY,
-- offsetY } of the screen, offsets in layout units.
local function label(ui, properties)
    properties.backgroundTransparency = 1
    properties.textColor = properties.textColor or { 1, 1, 1 }
    return ui:create('Label', properties, ui.content)
end

function Interface.new(state)
    local ui = state.world2D
    local self = setmetatable({ state = state }, Interface)
    if state.controls.touch then
        self.touch = TouchControls.new(state.scene, state.camera)
    else
        self.help = label(ui, {
            name = 'Controls',
            position = { 0, 16, 1, -40 },
            size = { 1, -32, 0, 28 },
            text = CONTROLS,
            fontSize = 16,
        })
    end
    self.coins = label(ui, {
        name = 'Coins',
        position = { 0, 24, 0, 16 },
        size = { 0, 260, 0, 44 },
        align = 'Left',
        fontSize = 30,
        textColor = { 1, 0.9, 0.3 },
    })
    return self
end

function Interface:setCoins(count, total)
    self.coins.text = ('Coins: %d / %d'):format(count, total)
end

return Interface
```

## Show the count

In the content, show `0 / 5` at the start and the new count on every pickup:

```lua title="scenes/start/scripts/content.lua"
-- What the scene is made of: physics, the level, the player, its camera and controls, the coins and
-- the screen. `create` returns the scene state that main.lua hands to the systems.
local Content = {}
Content.__index = Content

function Content.create(scene)
    local world = scene.root:find('World3D')
    local self = setmetatable({
        scene = scene,
        world = world,
        world2D = world:find('World2D'),
        -- One unit is one meter. `interpolate` draws moving bodies between the fixed physics
        -- steps, so motion is smooth at any frame rate.
        physics = scene:createPhysics3D({ unitsPerMeter = 1, interpolate = true }),
    }, Content)
    Level.build(world)
    self.player = Player.new(world, self.physics)
    self.camera = PlayerCamera.new(world, self.physics, self.player.body)
    self.controls = PlayerControls.new(scene, self.camera)
    self.interface = Interface.new(self)
    self.coins = Coins.new(world, self.player, function(count)
        self:collected(count)
    end)
    self.interface:setCoins(0, self.coins.total)
    return self
end

function Content:collected(count)
    self.interface:setCoins(count, self.coins.total)
end

-- Pointer events reach the scene state before the screen widgets (see "Pointers and picking" in
-- the manual): the controls take the mouse from here.
function Content:pointerpressed(id, x, y)
    self.controls:pointerpressed(id, x, y)
end

function Content:pointermoved(id, x, y, dx, dy)
    self.controls:pointermoved(id, dx, dy)
end

return Content
```

Run the game. **Coins: 0 / 5** is in the top left corner, in gold, and counts up as you collect. [Label](../../classes/nodes/Label.md) lists the text settings: `fontSize`, `align`, `textColor`, and more.

**Next:** [Win, restart, save](07-win-restart-save.md).
