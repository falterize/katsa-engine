# katsa.event

*Модуль API*

Опрос и отправка событий среды выполнения, таких как выход и изменение размера.

<!-- generated:begin -->
Low-level API `katsa.event`.

## `clear`

Source: source/katsa/core/input/event.lua:75

    function Event.clear()

Discards every queued event.

## `defer`

Source: source/katsa/core/input/event.lua:24

    function Event.defer(fn)

Runs `fn` at the start of the next pump (the next frame). Programmatic input uses it to
release what it pressed one frame later, so a press is visible for a whole frame.

## `poll`

Source: source/katsa/core/input/event.lua:52

    function Event.poll()

Iterator over queued events: for name, a, b, c in katsa.event.poll() do ... end

## `pump`

Source: source/katsa/core/input/event.lua:30

    function Event.pump()

Runs the calls queued with defer, then moves the pending OS events into the queue. Called by the
main loop once per frame.

## `push`

Source: source/katsa/core/input/event.lua:16

    function Event.push(name, ...)

Appends an event to the queue: a name and any arguments, delivered in order by poll. Built-in
names are the ones the window layer sends (keypressed, mousepressed, resize, quit ...); any other
name is allowed.

## `quit`

Source: source/katsa/core/input/event.lua:81

    function Event.quit(exitStatus)

Asks the program to quit. exitStatus becomes the process exit code (0 when nil). Scenes may
refuse through their quit callback.

## `setSource`

Source: source/katsa/core/input/event.lua:9

    function Event.setSource(iteratorFactory)

The platform registers the function that yields OS events as tables { name, ... }.

## `wait`

Source: source/katsa/core/input/event.lua:66

    function Event.wait()

Pumps pending work and returns the next event, or nil when the queue is empty. It does not block.
<!-- generated:end -->
