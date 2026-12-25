# katsa.keyboard

*Модуль API*

Состояние клавиатуры и имена клавиш.

<!-- generated:begin -->
Low-level API `katsa.keyboard`.

## `acceptsRepeat`

Source: source/katsa/core/input/keyboard.lua:27

    function Keyboard.acceptsRepeat()

True when repeated key presses should be delivered (used by the event translator).

## `getKeyFromScancode`

Source: source/katsa/core/input/keyboard.lua:98

    function Keyboard.getKeyFromScancode(scancode)

Returns the key name for a scancode. This layer names keys and scancodes the same way, so the
value comes back unchanged.

## `getScancodeFromKey`

Source: source/katsa/core/input/keyboard.lua:87

    function Keyboard.getScancodeFromKey(key)

Returns the scancode of a key name. Keys and scancodes share names here, so the value comes back
unchanged.

## `hasKeyRepeat`

Source: source/katsa/core/input/keyboard.lua:22

    function Keyboard.hasKeyRepeat()

Returns true when key repeat is on, that is when a held key keeps sending keypressed events.

## `hasTextInput`

Source: source/katsa/core/input/keyboard.lua:111

    function Keyboard.hasTextInput()

Returns true while the on-screen or IME text input is active (see setTextInput).

## `isDown`

Source: source/katsa/core/input/keyboard.lua:32

    function Keyboard.isDown(...)

Keys and scancodes share names for the characters this layer maps, so one lookup serves both.

## `isKeyName`

Source: source/katsa/core/input/keyboard.lua:92

    function Keyboard.isKeyName(name)

Returns true when `name` is a key name that key events can report ('space', 'lctrl', 'a', 'f1').

## `isScancodeDown`

Source: source/katsa/core/input/keyboard.lua:47

    function Keyboard.isScancodeDown(...)

Returns true when any of the given scancodes is held, a real one or one pressed through
katsa.keyboard.press.

## `press`

Source: source/katsa/core/input/keyboard.lua:59

    function Keyboard.press(key)

Programmatic input: the same events and the same isDown state as a real key, so the game cannot
tell the difference. `key` is a key name such as 'space', 'return' or 'a'.

## `release`

Source: source/katsa/core/input/keyboard.lua:69

    function Keyboard.release(key)

Programmatic input: releases a key that press held and pushes the keyreleased event. Does nothing
for a key that is not held.

## `setKeyRepeat`

Source: source/katsa/core/input/keyboard.lua:17

    function Keyboard.setKeyRepeat(enabled)

Turns key repeat on or off. Off by default; text fields turn it on while they have focus.

## `setPlatform`

Source: source/katsa/core/input/keyboard.lua:12

    function Keyboard.setPlatform(p)

Connects the window layer that reads the real keyboard. Called once by the host at start; games
do not call it.

## `setTextInput`

Source: source/katsa/core/input/keyboard.lua:104

    function Keyboard.setTextInput(enabled)

Turns text input on or off. On shows the on-screen keyboard on phones and delivers textinput
events with typed characters.

## `tap`

Source: source/katsa/core/input/keyboard.lua:78

    function Keyboard.tap(key)

Presses the key now and releases it at the start of the next frame.
<!-- generated:end -->
