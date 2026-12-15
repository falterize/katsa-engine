# UI styler

Style sheets and themes for the interface, like CSS.

**You will learn**

- selectors and specificity,
- theme tokens and switching a theme,
- style files.

## A sheet and a theme

Enable `plugins = { uiStyler = true }`. A styler works on one UI world:

```lua
-- fragment
local ui = scene.root:find('World3D/World2D')
local UIStyler = require('source.engine.plugins').require('uiStyler')
local styler = UIStyler.new(ui)

styler:defineTheme('dark', UIStyler.themes.dark)       -- tokens: one plain table per theme
styler:defineTheme('light', UIStyler.themes.light)
styler:sheet({
    { 'Frame.toolbar', { backgroundColor = '$toolbar', stroke = { color = '$border', thickness = 1 } } },
    { 'Button2D', { textColor = '$text', corner = '$corner' } },
    { 'Label.primary', { backgroundColor = '$accent' } },
    { '#Search', { textColor = '$muted' } },
})
styler:setTheme('dark')
styler:apply(ui.content)            -- also call it for subtrees created later
node:addTag('primary')              -- tags choose rules; apply again after tagging
styler:setTheme('light')            -- every applied root is restyled at once
```

## Selectors

| Selector | Matches | Specificity |
| --- | --- | --- |
| `*` | every node | 0 |
| `Label` | a class (inheritance counts: `Frame` also matches labels) | 1 |
| `.primary` | a tag | 10 |
| `Label.primary` | class and tag | 11 |
| `#Search` | the node name | 100 |
| `uicorner` | a bare lowercase word is a tag | 10 |

The higher specificity wins; on a tie the later rule wins.

## Values

- A plain value, a table (strings inside are resolved recursively), or `function(tokens, node)`.
- `'$name'` reads a token of the active theme; an unknown token or theme is an error.
- `corner = n` (and `cornerScale`) adds one `UICorner`; `stroke = { color, thickness, transparency }` adds one `UIStroke`. They are updated in place and removed when no rule asks for them.
- A property the styler set is restored to its authored value when no rule sets it any more, so a style never "sticks".

## Style files

A scene keeps styles as Lua files in `assets/styles/` and loads them in one call:

```lua
-- fragment
styler:loadStyles(context.root .. '/assets/styles')
```

```lua
-- fragment
-- assets/styles/launcher.lua: a map of style name to values, or a list of { selector, values }
return {
    uicorner = { corner = 10, cornerScale = 0.1, backgroundColor = '$panel' },
    primary = { extends = 'uicorner', backgroundColor = '$accent' },
}
```

One style sets many values at once. `extends = 'other'` (or a list) merges earlier styles. `styler:style(selector, values)` does the same from code, `styler:sheet(list)` replaces all rules, `setTheme` restyles every applied root.

The `launcherShowcase` example scene is the reference: a launcher window styled only by a sheet and two theme files.

**Next:** [Pathfinding](03-pathfinding.md).
