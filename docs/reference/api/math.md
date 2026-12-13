# katsa.math

Random numbers and math helpers.

seeded random generators and polygon triangulation. The generator is xorshift128+ seeded through SplitMix64, as in katsa; exact sequences differ.

## Functions

| Function | Description |
| --- | --- |
| `katsa.math.getRandomSeed()` | Returns the seed of the shared random generator: low, high. |
| `katsa.math.newRandomGenerator(low, high)` | Creates a separate random generator seeded with low (and optionally high). Its random and randomNormal do not disturb the shared sequence. |
| `katsa.math.random(a, b)` | Returns a number from the shared generator: random() in 0..1, random(n) an integer 1..n, random(min, max) an integer between them. |
| `katsa.math.randomNormal(stddev, mean)` | Returns a normally distributed number from the shared generator: standard deviation stddev (default 1) around mean (default 0). |
| `katsa.math.setRandomSeed(low, high)` | Seeds the shared random generator, so the same seed gives the same sequence. It is seeded from the clock at start. |
| `katsa.math.triangulate(...)` | Ear-clipping triangulation of a simple polygon given as x1, y1, x2, y2, ... or a flat table. |

## RandomGenerator

| Function | Description |
| --- | --- |
| `randomGenerator:getSeed()` | Returns the seed. |
| `randomGenerator:getState()` | Returns the state. |
| `randomGenerator:random(a, b)` | Returns a random number. |
| `randomGenerator:randomNormal(stddev, mean)` | Returns a normally distributed random number. |
| `randomGenerator:setSeed(low, high)` | Sets the seed. |
| `randomGenerator:setState(text)` | Sets the state. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 14 of 25

[← katsa.log](log.md) · [Contents](../../book/README.md) · [katsa.mouse →](mouse.md)
<!-- /book:nav -->
