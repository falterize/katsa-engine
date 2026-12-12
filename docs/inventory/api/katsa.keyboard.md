# katsa.keyboard

Low-level API `katsa.keyboard`.

## `acceptsRepeat`

Source: source/katsa/core/input/keyboard.lua:23

    function Keyboard.acceptsRepeat()

True when repeated key presses should be delivered (used by the event translator).

## `getKeyFromScancode`

Source: source/katsa/core/input/keyboard.lua:81

    function Keyboard.getKeyFromScancode(scancode)

NO COMMENT

## `getScancodeFromKey`

Source: source/katsa/core/input/keyboard.lua:77

    function Keyboard.getScancodeFromKey(key)

NO COMMENT

## `hasKeyRepeat`

Source: source/katsa/core/input/keyboard.lua:18

    function Keyboard.hasKeyRepeat()

NO COMMENT

## `hasTextInput`

Source: source/katsa/core/input/keyboard.lua:91

    function Keyboard.hasTextInput()

NO COMMENT

## `isDown`

Source: source/katsa/core/input/keyboard.lua:28

    function Keyboard.isDown(...)

Keys and scancodes share names for the characters this layer maps, so one lookup serves both.

## `isScancodeDown`

Source: source/katsa/core/input/keyboard.lua:41

    function Keyboard.isScancodeDown(...)

NO COMMENT

## `press`

Source: source/katsa/core/input/keyboard.lua:53

    function Keyboard.press(key)

Programmatic input: the same events and the same isDown state as a real key, so the game cannot
tell the difference. `key` is a key name such as 'space', 'return' or 'a'.

## `release`

Source: source/katsa/core/input/keyboard.lua:61

    function Keyboard.release(key)

NO COMMENT

## `setKeyRepeat`

Source: source/katsa/core/input/keyboard.lua:14

    function Keyboard.setKeyRepeat(enabled)

NO COMMENT

## `setPlatform`

Source: source/katsa/core/input/keyboard.lua:10

    function Keyboard.setPlatform(p)

NO COMMENT

## `setTextInput`

Source: source/katsa/core/input/keyboard.lua:85

    function Keyboard.setTextInput(enabled)

NO COMMENT

## `tap`

Source: source/katsa/core/input/keyboard.lua:70

    function Keyboard.tap(key)

Presses the key now and releases it at the start of the next frame.
