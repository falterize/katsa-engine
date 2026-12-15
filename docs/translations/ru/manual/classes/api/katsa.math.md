# katsa.math

*Модуль API*

Математические помощники: случайные числа, шум, триангуляция и преобразования.

<!-- generated:begin -->
Low-level API `katsa.math`.

## `getRandomSeed`

Source: source/katsa/core/system/math.lua:117

    function KMath.getRandomSeed()

Returns the seed of the shared random generator: low, high.

## `newRandomGenerator`

Source: source/katsa/core/system/math.lua:102

    function KMath.newRandomGenerator(low, high)

Creates a separate random generator seeded with low (and optionally high). Its random and
randomNormal do not disturb the shared sequence.

## `random`

Source: source/katsa/core/system/math.lua:123

    function KMath.random(a, b)

Returns a number from the shared generator: random() in 0..1, random(n) an integer 1..n,
random(min, max) an integer between them.

## `randomNormal`

Source: source/katsa/core/system/math.lua:129

    function KMath.randomNormal(stddev, mean)

Returns a normally distributed number from the shared generator: standard deviation stddev
(default 1) around mean (default 0).

## `setRandomSeed`

Source: source/katsa/core/system/math.lua:112

    function KMath.setRandomSeed(low, high)

Seeds the shared random generator, so the same seed gives the same sequence. It is seeded from
the clock at start.

## `triangulate`

Source: source/katsa/core/system/math.lua:134

    function KMath.triangulate(...)

Ear-clipping triangulation of a simple polygon given as x1, y1, x2, y2, ... or a flat table.
<!-- generated:end -->
