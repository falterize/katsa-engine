# katsa.math

Случайные числа и математические помощники.

генераторы случайных чисел с seed и триангуляция многоугольников. Генератор — xorshift128+ с инициализацией через SplitMix64, как в katsa; точные последовательности отличаются.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.math.getRandomSeed()` | Возвращает seed общего генератора случайных чисел: low, high. |
| `katsa.math.newRandomGenerator(low, high)` | Создаёт отдельный генератор случайных чисел с seed low (и необязательно high). Его random и randomNormal не нарушают общую последовательность. |
| `katsa.math.random(a, b)` | Возвращает число из общего генератора: random() в 0..1, random(n) — целое 1..n, random(min, max) — целое между ними. |
| `katsa.math.randomNormal(stddev, mean)` | Возвращает нормально распределённое число из общего генератора: стандартное отклонение stddev (по умолчанию 1) вокруг mean (по умолчанию 0). |
| `katsa.math.setRandomSeed(low, high)` | Задаёт seed общего генератора, так что один seed даёт одну последовательность. При старте он инициализируется по часам. |
| `katsa.math.triangulate(...)` | Триангуляция простого многоугольника методом отсечения ушей; многоугольник задаётся как x1, y1, x2, y2, ... или плоская таблица. |

## RandomGenerator

| Функция | Описание |
| --- | --- |
| `randomGenerator:getSeed()` | Возвращает seed. |
| `randomGenerator:getState()` | Возвращает состояние. |
| `randomGenerator:random(a, b)` | Возвращает случайное число. |
| `randomGenerator:randomNormal(stddev, mean)` | Возвращает нормально распределённое случайное число. |
| `randomGenerator:setSeed(low, high)` | Задаёт seed. |
| `randomGenerator:setState(text)` | Задаёт состояние. |
