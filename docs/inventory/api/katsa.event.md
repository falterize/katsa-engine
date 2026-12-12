# katsa.event

Low-level API `katsa.event`.

## `clear`

Source: source/katsa/core/input/event.lua:68

    function Event.clear()

NO COMMENT

## `defer`

Source: source/katsa/core/input/event.lua:21

    function Event.defer(fn)

Runs `fn` at the start of the next pump (the next frame). Programmatic input uses it to
release what it pressed one frame later, so a press is visible for a whole frame.

## `poll`

Source: source/katsa/core/input/event.lua:47

    function Event.poll()

Iterator over queued events: for name, a, b, c in katsa.event.poll() do ... end

## `pump`

Source: source/katsa/core/input/event.lua:25

    function Event.pump()

NO COMMENT

## `push`

Source: source/katsa/core/input/event.lua:13

    function Event.push(name, ...)

NO COMMENT

## `quit`

Source: source/katsa/core/input/event.lua:72

    function Event.quit(exitStatus)

NO COMMENT

## `setSource`

Source: source/katsa/core/input/event.lua:9

    function Event.setSource(iteratorFactory)

The platform registers the function that yields OS events as tables { name, ... }.

## `wait`

Source: source/katsa/core/input/event.lua:60

    function Event.wait()

NO COMMENT
