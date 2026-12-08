# Геймпады, вибрация и гироскоп

`katsa.gamepad` оборачивает API игровых контроллеров SDL. Геймпады Xbox, PlayStation, Switch и обычные
делят одну раскладку, поэтому скрипты видят только перечисленные ниже имена.

```lua
local pad = katsa.gamepad.first()           -- oldest connected pad, or nil
if pad then
    pad:isDown('a')                         -- any of several buttons: pad:isDown('a', 'b')
    pad:getAxis('leftx')                    -- sticks -1..1 (up/left negative), triggers 0..1
    pad:setVibration(0.5, 1, 0.3)           -- low motor, high motor, seconds
    pad:setSensorEnabled('gyro', true)
    local x, y, z = pad:getSensor('gyro')   -- rad/s; nil while off or missing
end
```

- Кнопки: `a b x y back guide start leftstick rightstick leftshoulder rightshoulder dpup dpdown
  dpleft dpright misc1 paddle1..paddle4 touchpad`.
- Оси: `leftx lefty rightx righty triggerleft triggerright`.
- События (обратные вызовы сцены, каждый получает объект геймпада): `gamepadadded`, `gamepadremoved`,
  `gamepadpressed(pad, button)`, `gamepadreleased(pad, button)`, `gamepadaxis(pad, axis, value)`.
- `setVibration(low, high, seconds)` возвращает false, когда геймпад не умеет вибрировать; новый вызов заменяет
  текущий, а `setVibration(0, 0)` останавливает его. `setTriggerVibration` управляет импульсными
  курками геймпадов Xbox One и Series.
- Датчики: `'gyro'` и `'accel'`; сначала проверьте `pad:hasSensor(kind)`.

## Ввод сцены

Первый геймпад управляет вводом сцены: левый стик ходит, правый стик смотрит (радиальная мёртвая зона
0.2), а кнопки питают именованные действия через привязки `gamepad = '<button>'` (`Jump` — это `a`,
`Interact` — `x`). Start открывает меню паузы. Остальные геймпады читаются через `katsa.gamepad`.

Геймпады также работают как привязки именованных действий (`pad:a`, `axis:leftx.left`, `pad:a@2` для второго геймпада):

```lua
local map = scene.input.map
map:addAction('jump', { 'key:space', 'pad:a' })
map:addAction('left', { 'key:a', { 'axis:leftx.left', deadzone = 0.3 } })
local move = map:getVector('left', 'right', 'up', 'down')     -- Vector2, Y down
katsa.gamepad.byIndex(2):setVibration(0.4, 0.4, 0.2)          -- second pad rumbles
```

## Требования

Вибрация требует SDL 2.0.9, а датчики — SDL 2.0.14. С более старой `SDL2.dll` эти вызовы возвращают
false или nil, а не падают.
