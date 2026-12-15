# engine.localization

*API module*

Translation tables and string lookup by language.

<!-- generated:begin -->
Engine module `source.engine.localization`.

## `addStrings`

Source: source/engine/localization/init.lua:63

    function Localization:addStrings(locale, strings, meta)

Adds (or replaces) the strings of a locale. `meta` is free data such as { name = ..., font = ... }.

## `detect`

Source: source/engine/localization/init.lua:150

    function Localization:detect()

Picks the locale the system asks for (LC_ALL / LANG), or the fallback when none is loaded.

## `exists`

Source: source/engine/localization/init.lua:197

    function Localization:exists(key, locale)

NO COMMENT

## `get`

Source: source/engine/localization/init.lua:51

    function Localization.get()

The service shared by the whole game (created on first use).

## `getLocale`

Source: source/engine/localization/init.lua:175

    function Localization:getLocale()

NO COMMENT

## `getMeta`

Source: source/engine/localization/init.lua:132

    function Localization:getMeta(locale)

NO COMMENT

## `getMissing`

Source: source/engine/localization/init.lua:231

    function Localization:getMissing()

Keys that were asked for and found nowhere (sorted).

## `hasLocale`

Source: source/engine/localization/init.lua:128

    function Localization:hasLocale(code)

NO COMMENT

## `loadDirectory`

Source: source/engine/localization/init.lua:85

    function Localization:loadDirectory(resources, directory)

Loads every <code>.lua of a folder. Returns the codes.

## `loadFile`

Source: source/engine/localization/init.lua:72

    function Localization:loadFile(resources, path, locale)

Reads one locale file through the scene resources; the file name (en.lua) is the locale code
unless `locale` is given.

## `locales`

Source: source/engine/localization/init.lua:119

    function Localization:locales()

NO COMMENT

## `match`

Source: source/engine/localization/init.lua:137

    function Localization:match(code)

Best loaded match for a code: "ru_RU.UTF-8" finds ru_RU, then ru.

## `new`

Source: source/engine/localization/init.lua:37

    function Localization.new(options)

NO COMMENT

## `onChange`

Source: source/engine/localization/init.lua:180

    function Localization:onChange(fn)

Calls fn(locale) after every switch or reload. Returns a function that removes the listener.

## `reload`

Source: source/engine/localization/init.lua:99

    function Localization:reload(locale)

Reads the file of a locale again (for hot-reload). Returns false when it was not loaded from a file.

## `reloadPath`

Source: source/engine/localization/init.lua:110

    function Localization:reloadPath(path)

Reloads the locale that was read from this file path (canonical, as the watcher sees it).

## `reset`

Source: source/engine/localization/init.lua:57

    function Localization.reset(service)

Replaces the shared service; tests and tools use it to start clean.

## `resolve`

Source: source/engine/localization/init.lua:242

    function Localization:resolve(node)

Text of a node with `textKey`: cached until the locale changes (nodes with `textParams` are
translated each time because the table may change in place).

## `setLocale`

Source: source/engine/localization/init.lua:163

    function Localization:setLocale(code)

Switches the language; returns false (and keeps the old one) when it is not loaded.

## `t`

Source: source/engine/localization/init.lua:212

    function Localization:translate(key, params)

Text for a key in the current locale. `params` fills {name} marks; `params.count` picks the
plural form.

## `translate`

Source: source/engine/localization/init.lua:212

    function Localization:translate(key, params)

Text for a key in the current locale. `params` fills {name} marks; `params.count` picks the
plural form.
<!-- generated:end -->
