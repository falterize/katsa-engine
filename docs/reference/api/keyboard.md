# katsa.keyboard

Key state and text input.

key state and text input.

```lua
if katsa.keyboard.isDown('space') then
    jump()
end
```

## Functions

| Function | Description |
| --- | --- |
| `katsa.keyboard.acceptsRepeat()` | True when repeated key presses should be delivered (used by the event translator). |
| `katsa.keyboard.getKeyFromScancode(scancode)` | Returns the key name for a scancode. This layer names keys and scancodes the same way, so the value comes back unchanged. |
| `katsa.keyboard.getScancodeFromKey(key)` | Returns the scancode of a key name. Keys and scancodes share names here, so the value comes back unchanged. |
| `katsa.keyboard.hasKeyRepeat()` | Returns true when key repeat is on, that is when a held key keeps sending keypressed events. |
| `katsa.keyboard.hasTextInput()` | Returns true while the on-screen or IME text input is active (see setTextInput). |
| `katsa.keyboard.isDown(...)` | Keys and scancodes share names for the characters this layer maps, so one lookup serves both. |
| `katsa.keyboard.isScancodeDown(...)` | Returns true when any of the given scancodes is held, a real one or one pressed through katsa.keyboard.press. |
| `katsa.keyboard.press(key)` | Programmatic input: the same events and the same isDown state as a real key, so the game cannot tell the difference. `key` is a key name such as 'space', 'return' or 'a'. |
| `katsa.keyboard.release(key)` | Programmatic input: releases a key that press held and pushes the keyreleased event. Does nothing for a key that is not held. |
| `katsa.keyboard.setKeyRepeat(enabled)` | Turns key repeat on or off. Off by default; text fields turn it on while they have focus. |
| `katsa.keyboard.setPlatform(p)` | Connects the window layer that reads the real keyboard. Called once by the host at start; games do not call it. |
| `katsa.keyboard.setTextInput(enabled)` | Turns text input on or off. On shows the on-screen keyboard on phones and delivers textinput events with typed characters. |
| `katsa.keyboard.tap(key)` | Presses the key now and releases it at the start of the next frame. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 12 of 25

[← katsa (root)](katsa.md) · [Contents](../../book/README.md) · [katsa.log →](log.md)
<!-- /book:nav -->
