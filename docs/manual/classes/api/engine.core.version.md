# engine.core.version

*API module*

The engine version string.

<!-- generated:begin -->
Engine module `source.engine.core.version`.

## `check`

Source: source/engine/core/version.lua:70

    function Version.check(declared, what, current)

Checks a declaration and warns in the console when it differs from this engine, naming `what`
("Project", "Scene menu"). Never blocks loading. Returns status, message like compatible().
A missing declaration is silent: declaring the version is optional.

## `compare`

Source: source/engine/core/version.lua:32

    function Version.compare(a, b)

-1 when a is older than b, 0 when equal, 1 when newer; nil if either is unreadable.
Within one number alpha < beta < rc < stable.

## `compatible`

Source: source/engine/core/version.lua:51

    function Version.compatible(declared, current)

Returns status, message. Status: 'same', 'older' (made for an earlier engine; usually fine),
'newer' (made for a later engine; may use features this one lacks), 'unknown' (no/invalid
declaration). `current` defaults to this engine's release.

## `parse`

Source: source/engine/core/version.lua:14

    function Version.parse(text)

"1.0.0a" -> { major, minor, patch, stage = 'a' }, or nil when unreadable. Minor and patch
may be omitted ("1", "1.2").
<!-- generated:end -->
