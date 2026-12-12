# katsa.gamepad

Low-level API `katsa.gamepad`.

## `byIndex`

Source: source/katsa/core/input/gamepad.lua:64

    function Gamepad.byIndex(number)

The n-th connected pad (1-based, connection order), or nil. Allocation-free, for per-frame use.

## `first`

Source: source/katsa/core/input/gamepad.lua:58

    function Gamepad.first()

The pad that was connected first and still is, or nil. Allocation-free, for per-frame use.

## `forget`

Source: source/katsa/core/input/gamepad.lua:41

    function Gamepad.forget(id)

Forgets a removed pad; the object stays valid but reports isConnected() == false.

## `get`

Source: source/katsa/core/input/gamepad.lua:27

    function Gamepad.get(id)

The Pad object of an instance id (created on first use). Used by the event bridge.

## `getCount`

Source: source/katsa/core/input/gamepad.lua:69

    function Gamepad.getCount()

NO COMMENT

## `getGamepads`

Source: source/katsa/core/input/gamepad.lua:47

    function Gamepad.getGamepads()

NO COMMENT

## `setPlatform`

Source: source/katsa/core/input/gamepad.lua:18

    function Gamepad.setPlatform(p)

NO COMMENT
