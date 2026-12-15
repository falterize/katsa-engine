# Localization

Keep the text of the game in language files, so the game can speak other languages.

**You will learn**

- how a locale file looks,
- how to read a string and a plural,
- how UI text follows the language.

## Locale files

A locale file is a Lua file that returns a table. Put them in a folder, for example `scene://locales`: `en.lua`, `ru.lua`.

```lua
-- fragment
-- locales/en.lua
return {
    name = 'English',
    strings = {
        menu = { play = 'Play', quit = 'Quit' },
        coins = { one = '{count} coin', other = '{count} coins' },
    },
}
```

Strings are nested tables (read as dotted keys) or flat. A table with `other` is a *plural set* (`one`, `few`, `many`, `other`): the right form is chosen from `count` by the rules of the language.

## Reading

```lua
-- fragment
local Localization = require('source.engine.localization')
local L = Localization.get()
L:loadDirectory(scene.resources, 'scene://locales')
L:setLocale(L:detect())            -- the system language, else the fallback (en)

print(L:t('menu.play'))                       -- Play
print(L:t('coins', { count = 3 }))            -- 3 coins
L:onChange(function(locale) print(locale) end)
```

A key missing in the current language falls back to `en`, and then to the key itself; `L:getMissing()` lists the keys nobody found.

## In the UI

`Label` and `TextBox` have `textKey` and `textParams`. Set them and the text follows the language, even while the game runs.

```lua
-- example
local label = ui:create('Label', { textKey = 'menu.play', textParams = { count = 1 } }, ui.content)
print(label.textKey)
```

Choose a font per language yourself from `L:getMeta().font`: a font without Cyrillic or CJK glyphs shows empty boxes. The [localization guide](../../guides/development/localization.md) has the rest.

!!! note
    Localization is the one place where this manual still shows a `require` of an engine module: there is no global for it yet.

**Next:** [Time and pausing](13-time-and-pausing.md).
