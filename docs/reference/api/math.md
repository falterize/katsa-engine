# katsa.math

Random numbers and math helpers.

seeded random generators and polygon triangulation. The generator is xorshift128+ seeded through SplitMix64, as in katsa; exact sequences differ.

## Functions

| Function | Description |
| --- | --- |
| `katsa.math.getRandomSeed()` | Returns the random seed. |
| `katsa.math.newRandomGenerator(low, high)` | Creates a new random generator. |
| `katsa.math.random(a, b)` | Returns a random number. |
| `katsa.math.randomNormal(stddev, mean)` | Returns a normally distributed random number. |
| `katsa.math.setRandomSeed(low, high)` | Sets the random seed. |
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
