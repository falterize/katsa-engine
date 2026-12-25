# Текст на экране

Счёт должен быть на экране. Текст — это узел `Label` в 2D-мире, который лежит поверх 3D-вида.

**Вы узнаете**

- где живут виджеты экрана,
- как `position` и `size` размещают виджет,
- как менять надпись из игры.

## Экран — тоже мир

У каждого 3D-мира есть дочерний `World2D` — экран. Его узел `content` — место для ваших виджетов, и они рисуются поверх 3D-вида. `interface.lua` стартового проекта уже использует его для строки с подсказкой по управлению (а на телефоне — для сенсорного управления).

`position` и `size` — значения **UDim2**, четыре числа `{ scaleX, offsetX, scaleY, offsetY }`: доля экрана плюс смещение в единицах раскладки. `{ 0, 24, 0, 16 }` — 24 единицы от левого края и 16 от верхнего; `{ 1, -224, 0, 16 }` — 224 единицы левее правого края. Раскладка масштабируется вместе с окном, поэтому одни и те же числа работают на любом экране.

## Счётчик

Замените `interface.lua`. Небольшая функция `label` создаёт строку текста без фона; интерфейс хранит счётчик и меняет его текст в `setCoins`.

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

## Покажите счёт

В содержимом покажите `0 / 5` в начале и новый счёт при каждом подборе:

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

Запустите игру. В левом верхнем углу золотом написано **Coins: 0 / 5**, и число растёт, пока вы собираете монеты. Настройки текста — `fontSize`, `align`, `textColor` и другие — перечислены в [Label](../../classes/nodes/Label.md).

**Дальше:** [Победа, перезапуск и сохранение](07-win-restart-save.md).
