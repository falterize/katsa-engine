# Частицы

Дым, искры, дождь и магия с помощью `ParticleEmitter3D`.

**Вы узнаете**

- про излучатель с формой, скоростью и временем жизни,
- как частицы меняются в течение жизни,
- про силы, столкновения и бюджеты.

## Излучатель

```lua
-- example
local pad = world:create('Attachment3D', { name = 'Exhaust', position = { 0, 2, 0 } })
local smoke = world:create('ParticleEmitter3D', {
    name = 'Smoke',
    rate = 30,                       -- рождений в секунду
    lifetime = { 2, 4 },             -- секунды, выбираются для каждой частицы
    speed = { 4, 10 },
    direction = { 0, 1, 0 },
    spread = 25,                     -- половина угла конуса в градусах
    startSize = { 5, 10 },
    gravityScale = 0,
    acceleration = { 0, 2, 0 },
    drag = 0.5,
    lifetimeBindings = {
        size = { { time = 0, value = 1 }, { time = 1, value = 3 } },
        transparency = { { time = 0, value = 0.2 }, { time = 1, value = 1 } },
        color = { { time = 0, value = { 0.5, 0.5, 0.5 } }, { time = 1, value = { 0.2, 0.2, 0.2 } } },
    },
}, pad)
smoke:emit(40)           -- вспышка; возвращает, сколько принято
```

У излучателя нет узла или физического тела на частицу: частицы — данные, рисуемые как квадраты, обращённые к камере, поэтому тысячи дёшевы. Делайте его ребёнком любого `Node3D`, `Attachment3D` или `Bone3D`.

## Рождение

| Свойство | Значение |
| --- | --- |
| `rate` | рождений в секунду (вспышка — `emit(count)`) |
| `lifetime`, `speed`, `startSize`, `startRotation`, `angularSpeed` | `{ min, max }`, выбираются при рождении |
| `shape`, `shapeSize`, `surfaceOnly` | где появляются: `Point`, `Box`, `Sphere`, `Disc`, `Cylinder`; полные размеры; только поверхность |
| `direction`, `spread` | основное направление и половина угла конуса (от 0 до 180) |
| `simulationSpace` | `World` (частицы остаются там, где родились, когда излучатель движется: шлейфы дыма) или `Local` (двигаются вместе с излучателем: аура щита) |
| `seed`, `setSeed(n)` | детерминированный поток случайных чисел: одинаковая вспышка дважды |

## В течение жизни

`lifetimeBindings` — кривые по нормированному возрасту от 0 до 1 для `size`, `transparency` и `color`. Частицы тают, растут и меняют цвет без кода.

## Силы

`acceleration` — в единицах в секунду в квадрате. `gravityScale` умножает гравитацию мира (0 — нет, 1 — полная, отрицательная — вверх). `drag` замедляет частицы до скорости ветра; `world.environment.particles.wind` задаёт ветер, а `windInfluence` масштабирует его у излучателя. `attractionEnabled` притягивает к точке (вихрь, искра подбираемого предмета).

## Вид

`texture`, `imageMode` (`Decal`, `Texture`, `Tiles`, `Atlas`, `XML`) и `pixelate` работают как у любого узла с изображением; с `atlasEnabled` на каждой частице проигрывается покадровая анимация. `blendMode` — `Alpha`, `Add` (огонь, магия) или `Multiply`; `orientation` — `Camera`, `Velocity` (штрихи) или `Axes`. `lightInfluence` освещает частицы, `castShadow` и `receiveShadow` добавляют тени.

## Столкновения

`collisionEnabled` заставляет частицы сталкиваться с миром как точки: они отскакивают или исчезают на поверхности. Жёсткого тела на частицу нет.

## Бюджеты

`maxParticles` (по умолчанию 512) ограничивает живые частицы на излучатель; `maxDistance` прекращает рисовать далёкие излучатели; `offscreenBehavior` — `Pause` (дёшево) или `Simulate`; `disabledBehavior` решает, что будет с живыми частицами при `enabled = false` (`Drain` даёт им закончить, `Clear` убирает). `liveCount` показывает текущее число. `emitter:clear()` убирает все.

!!! tip
    Для разового эффекта (взрыв) один раз создайте излучатель с `rate = 0` и вызывайте `emit(n)` каждый раз. Не создавайте и не уничтожайте излучатели в цикле.

**Дальше:** [Ленты](02-ribbons.md).
