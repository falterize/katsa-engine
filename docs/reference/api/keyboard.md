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
| `katsa.keyboard.getKeyFromScancode(scancode)` | Returns the key from scancode. |
| `katsa.keyboard.getScancodeFromKey(key)` | Returns the scancode from key. |
| `katsa.keyboard.hasKeyRepeat()` | Returns a boolean: has key repeat. |
| `katsa.keyboard.hasTextInput()` | Returns a boolean: has text input. |
| `katsa.keyboard.isDown(...)` | Keys and scancodes share names for the characters this layer maps, so one lookup serves both. |
| `katsa.keyboard.isScancodeDown(...)` | Returns a boolean: scancode down. |
| `katsa.keyboard.press(key)` | Programmatic input: the same events and the same isDown state as a real key, so the game cannot tell the difference. `key` is a key name such as 'space', 'return' or 'a'. |
| `katsa.keyboard.release(key)` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `katsa.keyboard.setKeyRepeat(enabled)` | Sets the key repeat. |
| `katsa.keyboard.setPlatform(p)` | Sets the platform. |
| `katsa.keyboard.setTextInput(enabled)` | Sets the text input. |
| `katsa.keyboard.tap(key)` | Presses the key now and releases it at the start of the next frame. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 12 of 25

[← katsa (root)](katsa.md) · [Contents](../../book/README.md) · [katsa.log →](log.md)
<!-- /book:nav -->
