# UIStyler plugin

Style sheets for UI nodes with themes that switch at runtime. Enable it per scene with
`plugins = { uiStyler = true }` in `conf.lua`; the *Launcher UI* scene (`launcherShowcase`) is the
reference: a launcher window (toolbar with icons, grouped list, action panel, status bar) styled
only by `scripts/styles/sheet.lua` and the theme token files.

```lua
local ui = scene.root:find('World3D/World2D')
local UIStyler = require('source.engine.plugins').require('uiStyler')
local styler = UIStyler.new(ui)
styler:defineTheme('dark', UIStyler.themes.dark)     -- tokens: plugins/uiStyler/themes/dark.lua
styler:defineTheme('light', UIStyler.themes.light)
styler:sheet({
    { 'Frame.toolbar', { backgroundColor = '$toolbar', stroke = { color = '$border', thickness = 1 } } },
    { 'Label.button', { textColor = '$text', corner = '$corner' } },
    { 'Label.primary', { backgroundColor = '$accent' } },
    { '#Search', { textColor = '$muted' } },
})
styler:setTheme('dark')
styler:apply(ui.content)       -- also call it for subtrees created later
node:addTag('primary')               -- tags choose rules; restyle with styler:apply(root)
styler:setTheme('light')             -- every applied root is restyled
```

## Selectors

| Selector | Matches | Specificity |
| --- | --- | --- |
| `*` | every node | 0 |
| `Label` | a class (inheritance counts, `Frame` also matches labels) | 1 |
| `.primary` | a tag | 10 |
| `Label.primary` | class and tag | 11 |
| `#Search` | the node name | 100 |

Higher specificity wins; equal specificity: the later rule wins.

## Values

- A plain value, a table (strings inside are resolved recursively) or `function(tokens, node)`.
- `'$name'` reads the theme token `name`; unknown tokens or themes raise an error.
- `corner = n` adds one `UICorner`; `stroke = { color, thickness, transparency }` adds one border `UIStroke`.
  Both are updated in place on later passes and removed when no rule asks for them.
- A property the styler set is restored to its authored value when no rule sets it any more.

Theme token files are plain tables (one file per theme), so a new theme is one file with the same keys.

## Style files (assets/styles)

A scene keeps its styles as Lua files in `assets/styles/` and loads them in one call:

```lua
styler:loadStyles(context.root .. '/assets/styles')
```

A file returns a map (or a list of `{ selector, values }`). One style sets many values at once; a bare lowercase word is a tag selector:

```lua
return {
    uicorner = { corner = 10, cornerScale = 0.1, backgroundColor = '$panel' },
    card = { extends = 'uicorner', backgroundTransparency = 0.2 },
}
```

Give a node the tag (`node:addTag('uicorner')`) and it receives every value. `extends` merges other styles first (a name or a list); own values win. `styler:style(selector, values)` registers the same thing from code.

## UIStyler node

The plugin also provides a `UIStyler` node (`world:create('UIStyler', { theme = 'dark', stylesFolder = 'scene://styles' })`). `theme` is a dropdown of the built-in themes, `stylesFolder` is loaded as style files, `node:bind(ui, scene.resources)` applies the styles to a UI root and `node:setTheme(name)` switches the theme at runtime.

<!-- book:nav -->
---
**Katsa book** · chapter 3, User interface · page 7 of 9

[← UI modifiers](uiModifiers.md) · [Contents](../../book/README.md) · [Independent worlds and ViewportFrame →](viewportFrame.md)
<!-- /book:nav -->
