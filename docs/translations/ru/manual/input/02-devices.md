# Устройства

Клавиатура, мышь, сенсорный экран и геймпады питают одни и те же действия. Страница показывает особенности каждого и как добраться до самого устройства, когда это нужно.

**Вы узнаете**

- как каждое устройство попадает в действия,
- API геймпада: вибрация и датчики движения,
- как управлять вводом из кода (сенсорные кнопки, тесты).

## Клавиатура и мышь

Используйте привязки `key:` и `mouse:`. Положение указателя — не действие, его спрашивают у мыши:

```lua
-- fragment
local x, y = katsa.mouse.getPosition()   -- логические пиксели окна
katsa.mouse.setCursor(katsa.mouse.getSystemCursor('hand'))
```

Системные курсоры: `arrow`, `ibeam`, `wait`, `crosshair`, `sizewe`, `sizens`, `sizeall`, `no`, `hand` и ещё несколько. `katsa.mouse.getRelativeMode()` сообщает, скрыт ли курсор и приходит ли только движение (камера от первого лица).

## Касания

Палец — это *указатель* со своим id. Касание всегда действует как нажатие на виджет под пальцем, и палец может прокручивать `ScrollFrame` (мышь делает это только при `dragWithMouse`). Для касаний действия не нужны: используйте кнопки и сигналы указателя ([Указатели и выбор](03-pointers-and-picking.md)). Игре, которой нужны экранный стик и кнопки, пример даёт стартовый проект из `createProject.py`, файл `scripts/ui/touchControls.lua`: стик на левой половине, взгляд перетаскиванием на правой и кнопка Jump. Он появляется при первом касании и нажимает действия из кода (ниже).

## Геймпады

Xbox, PlayStation, Switch и обычные геймпады имеют одну раскладку. В привязках пишите `pad:a`, `axis:leftx.left`, `axis:triggerleft`; второй геймпад — `@2`. Первый геймпад к тому же ходит и смотрит в стандартном вводе сцены.

```lua
-- fragment
local pad = katsa.gamepad.first()           -- самый старый подключённый, или nil
if pad then
    pad:isDown('a')                         -- или несколько: pad:isDown('a', 'b')
    pad:getAxis('leftx')                    -- стики от -1 до 1, курки от 0 до 1
    pad:setVibration(0.5, 1, 0.3)           -- слабый мотор, сильный мотор, секунды
    if pad:hasSensor('gyro') then
        pad:setSensorEnabled('gyro', true)
        local x, y, z = pad:getSensor('gyro') -- рад/с
    end
end
katsa.gamepad.byIndex(2)                    -- второй геймпад
```

- Кнопки: `a b x y back guide start leftstick rightstick leftshoulder rightshoulder dpup dpdown dpleft dpright`, а также `misc1`, `paddle1`–`paddle4`, `touchpad`, где они есть.
- `setVibration` возвращает `false`, если геймпад не умеет вибрировать; `setVibration(0, 0)` останавливает. Новый вызов заменяет текущий.
- Обратные вызовы сцены: `gamepadadded`, `gamepadremoved`, `gamepadpressed(pad, button)`, `gamepadreleased`, `gamepadaxis(pad, axis, value)`.

## Ввод из кода

Всё, что может игрок, может и код. Так работают экранные кнопки и тесты.

```lua
-- fragment
local map = scene.input.map
map:pressAction('sprint')                  -- удерживать действие
map:releaseAction('sprint')
map:triggerAction('jump')                  -- нажать и сразу отпустить
map:pressVector('left', 'right', 'forward', 'back', { -0.3, -0.5 }) -- стик вектором
map:setEventStrength('key:space', 1)       -- подделать событие устройства
```

`pressVector` разбивает вектор на четыре действия так, как это делает настоящий стик, поэтому `getVector` читает его обратно. Экранный стик, таким образом, управляет тем же кодом, что и геймпад.

!!! note
    Вибрацию, датчики движения, настоящую мультитач-работу и приостановку/возобновление проверяют только на реальных устройствах. В песочнице их нет.

**Дальше:** [Указатели и выбор](03-pointers-and-picking.md).
