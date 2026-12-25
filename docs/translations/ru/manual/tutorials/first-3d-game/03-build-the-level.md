# Строим уровень

Уровень состоит из неподвижных коробок. Вы узнаете, из чего состоит физический объект, и опишете платформы таблицей.

**Вы узнаете**

- три узла твёрдого объекта: `Body3D`, `Collider3D`, `Mesh3D`,
- как добавить свет и включить небо и тени,
- как хранить данные уровня в таблице.

## У твёрдой коробки три части

| Узел | Задача |
| --- | --- |
| `Body3D` | физический объект: где он находится, двигается ли (`bodyType`) |
| `Collider3D` | его форма для столкновений; дочерний узел тела |
| `Mesh3D` | то, что видно; дочерний узел тела, поэтому следует за ним |

Один меш — только картинка: игрок провалится сквозь него. Один коллайдер твёрд, но невидим. Одинаковый размер коллайдера и меша вы задаёте сами, поэтому функция `box` ниже строит сразу все три узла. Третий аргумент `world:create` — родительский узел.

`bodyType = 'Static'` значит, что тело никогда не двигается — это верно для земли и платформ. Все свойства перечислены в [Body3D](../../classes/nodes/Body3D.md), [Collider3D](../../classes/nodes/Collider3D.md) и [Mesh3D](../../classes/nodes/Mesh3D.md).

## Замените level.lua

Список платформ — таблица `{ имя, позиция, размер, цвет }`. Позиции в метрах, ось Y вверх; цвета — красный, зелёный, синий от 0 до 1. Трасса поднимается от старта по мосту к золотому острову.

```lua title="scenes/start/scripts/level.lua"
-- The level: a sun, the sky and a course of platforms that climbs to an island.
local Level = { className = 'Level' }

-- Every platform is { name, position, size, color }: meters, Y up, colors from 0 to 1. Add a line
-- to add a platform.
local PLATFORMS = {
    { 'Ground', { 0, -1, 0 }, { 60, 2, 60 }, { 0.35, 0.6, 0.35 } },
    { 'StepOne', { 6, 0.5, 6 }, { 5, 1, 5 }, { 0.8, 0.55, 0.3 } },
    { 'StepTwo', { 12, 1.5, 9 }, { 4, 1, 4 }, { 0.5, 0.5, 0.85 } },
    { 'StepThree', { 12, 2.5, 16 }, { 4, 1, 4 }, { 0.85, 0.45, 0.55 } },
    { 'Bridge', { 4, 3.5, 18 }, { 9, 1, 2 }, { 0.6, 0.6, 0.6 } },
    { 'Island', { -6, 4.5, 18 }, { 7, 1, 7 }, { 0.9, 0.8, 0.4 } },
}

-- A box that does not move: a Body3D (the physical object) with a Collider3D (its shape) and a
-- Mesh3D (what you see). The collider and the mesh are children of the body, so they follow it.
local function box(world, name, position, size, color)
    local body = world:create('Body3D', { name = name, bodyType = 'Static', position = position })
    world:create('Collider3D', { name = name .. 'Collider', shape = 'Box', size = size }, body)
    world:create('Mesh3D', {
        name = name .. 'Mesh',
        shape = 'Box',
        size = size,
        color = color,
        castShadow = true,
        receiveShadow = true,
    }, body)
    return body
end

function Level.build(world)
    world:create('DirectionalLight3D', { name = 'Sun', rotation = { 50, 35, 0 }, brightness = 1.1 })
    local environment = world:find('Environment')
    environment.ambient = { 110, 120, 140 }
    environment.sky.enabled = true
    environment.shadows.enabled = true
    for _, platform in ipairs(PLATFORMS) do
        box(world, platform[1], platform[2], platform[3], platform[4])
    end
end

return Level
```

Запустите игру. Платформы поднимаются от старта лесенкой, поворачивают налево по серому мосту и заканчиваются островом. Игрок прыгает примерно на 3 метра вверх, поэтому каждая ступень берётся легко; чтобы перепрыгнуть широкий промежуток, бегите (Shift).

![Начало Coin Run: капсула на земле, впереди платформы](../../../images/manual/first-3d-game/level.png)

## Что делает остальная часть файла

- `DirectionalLight3D` — солнце. `rotation = { 50, 35, 0 }` наклоняет его вниз и поворачивает; `brightness` — его сила.
- `world:find('Environment')` возвращает узел `Environment`, который есть у каждого мира. `ambient` — свет, попадающий в тени, `sky.enabled` рисует небо, `shadows.enabled` включает тени. Меши подключаются к теням сами: `castShadow` и `receiveShadow`.

!!! tip
    Чтобы изменить уровень, правьте только `PLATFORMS`. Передвиньте платформу, увеличьте её, добавьте строку. Пока не попробовали, держите каждый прыжок ниже примерно 3 метров и короче примерно 6 метров.

**Дальше:** [Игрок и камера](04-the-player.md).
