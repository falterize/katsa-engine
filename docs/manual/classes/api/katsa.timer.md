# katsa.timer

*API module*

Frame time, FPS and the clock.

<!-- generated:begin -->
Low-level API `katsa.timer`.

## `getAverageDelta`

Source: source/katsa/core/system/timer.lua:91

    function Timer.getAverageDelta()

Returns the average time of one frame in seconds (1 / getFPS()), or 0 before the first frame.

## `getDelta`

Source: source/katsa/core/system/timer.lua:81

    function Timer.getDelta()

Returns the time of the last frame in seconds.

## `getFPS`

Source: source/katsa/core/system/timer.lua:86

    function Timer.getFPS()

Returns the frames per second, measured over the last full second and rounded to a whole number.

## `getTime`

Source: source/katsa/core/system/timer.lua:43

    now = function()

Returns the seconds since the program started (a monotonic clock, not the date).

## `sleep`

Source: source/katsa/core/system/timer.lua:50

    sleep = function(seconds)

Pauses the program for that many seconds (fractions allowed).

## `step`

Source: source/katsa/core/system/timer.lua:68

    function Timer.step()

Advances the frame clock and returns the time since the previous step.
<!-- generated:end -->
