# katsa.gamepad

*Модуль API*

Состояние геймпада, кнопки и оси.

<!-- generated:begin -->
Low-level API `katsa.gamepad`.

## `byIndex`

Source: source/katsa/core/input/gamepad.lua:67

    function Gamepad.byIndex(number)

The n-th connected pad (1-based, connection order), or nil. Allocation-free, for per-frame use.

## `first`

Source: source/katsa/core/input/gamepad.lua:61

    function Gamepad.first()

The pad that was connected first and still is, or nil. Allocation-free, for per-frame use.

## `forget`

Source: source/katsa/core/input/gamepad.lua:43

    function Gamepad.forget(id)

Forgets a removed pad; the object stays valid but reports isConnected() == false.

## `get`

Source: source/katsa/core/input/gamepad.lua:29

    function Gamepad.get(id)

The Pad object of an instance id (created on first use). Used by the event bridge.

## `getCount`

Source: source/katsa/core/input/gamepad.lua:73

    function Gamepad.getCount()

Returns how many gamepads are connected.

## `getGamepads`

Source: source/katsa/core/input/gamepad.lua:50

    function Gamepad.getGamepads()

Returns a list of every connected gamepad object.

## `setPlatform`

Source: source/katsa/core/input/gamepad.lua:20

    function Gamepad.setPlatform(p)

Connects the window layer that reads the gamepads. Called once by the host at start; games do not
call it.
<!-- generated:end -->
