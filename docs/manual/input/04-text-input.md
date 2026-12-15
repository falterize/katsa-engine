# Text input

Typing is not an action: the player types letters, and the game needs the text. Use a `TextBox`.

**You will learn**

- how to create a text field and read what was typed,
- the signals of a `TextBox`,
- how focus keeps typing away from gameplay.

## A text field

```lua
-- example
local name = ui:create('TextBox', {
    name = 'PlayerName',
    text = '',
    placeholderText = 'Your name',
    position = { 0, 20, 0, 20 },
    size = { 0, 300, 0, 36 },
    fontSize = 16,
    maxLength = 24,
    backgroundColor = { 0.1, 0.14, 0.2 },
    backgroundTransparency = 0,
}, ui.content)

name.textChanged:connect(function(node, text) print('now:', text) end)
name.submitted:connect(function(node, text) print('submitted:', text) end)
name.text = 'Ann'          -- set from code
print(name.text)           -- Ann
name:focus(true)           -- give it the keyboard
name:blur()                -- take it back
```

`text` always holds the current value. The signals are `textChanged(node, text)`, `submitted(node, text)` (Enter), `focused(node)` and `focusLost(node)`.

## Options

| Property | Effect |
| --- | --- |
| `multiline` | Enter inserts a line, Ctrl+Enter submits; long lines scroll sideways, they do not wrap |
| `readOnly` | the text can be selected and copied but not changed |
| `maxLength` | at most this many characters (UTF-8 characters, not bytes); 0 is unlimited |
| `placeholderText` | shown while the field is empty |

The field edits like a normal one: caret by click, drag or Shift+click to select, double-click to select a word, arrows, Ctrl+arrows by words, Home and End, Ctrl+A, C, X, V, Ctrl+Z to undo and Ctrl+Y to redo. Text is UTF-8, so Cyrillic and other scripts work if the font has the glyphs.

## Focus

Only one text field has the keyboard at a time, in the whole application. While a field has focus the game does not see the typed keys: movement and shortcuts are suspended, and Escape or a click elsewhere gives the keyboard back. A destroyed field releases its focus. So a chat box needs no special code: create the field, call `focus(true)` when the player presses Enter, and read `submitted`.

!!! warning
    Do not use a `TextBox` for a hotkey. A key that must work during typing (Escape to close a menu) can be an action with a higher `priority`; one that must not fire while typing is already blocked by the focus.

The same field works in `BillboardUI` and `SurfaceUI`, so a terminal on a wall in the 3D world takes typing too.

The next section, [User interface](../user-interface/01-layout.md), explains how to place and style what you create.
