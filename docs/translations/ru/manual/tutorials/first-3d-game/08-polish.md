# Ваша первая 3D-игра: шлифовка

Игра готова. На этой странице — атмосфера двумя небольшими правками, а затем список того, что стоит попробовать самому.

**Вы узнаете**

- как туман и точечный свет меняют облик,
- где искать остальные настройки окружения.

## Туман и свет

Замените `level.lua` ещё раз. Добавлены строки тумана и `PointLight3D` — тёплый свет над островом с последней монетой.

```lua title="game/scenes/start/scripts/level.lua"
-- The level: a sun, the sky and the platforms to walk on.
local Level = {}

-- Every platform is { name, position, size, color }. Add a line to add a platform.
local PLATFORMS = {
    { 'Ground', { 0, -1, 0 }, { 60, 2, 60 }, { 0.35, 0.6, 0.35 } },
    { 'StepOne', { 6, 1.5, 4 }, { 6, 1, 6 }, { 0.8, 0.55, 0.3 } },
    { 'StepTwo', { 13, 3.5, 4 }, { 5, 1, 5 }, { 0.5, 0.5, 0.85 } },
    { 'StepThree', { 19, 5.5, 9 }, { 4, 1, 4 }, { 0.85, 0.45, 0.55 } },
    { 'Island', { 12, 7, 18 }, { 6, 1, 6 }, { 0.9, 0.8, 0.4 } },
}

-- A box that does not move: a Body3D with a Collider3D (its shape) and a Mesh3D (what you see).
local function box(world, name, position, size, color)
    local body = world:create('Body3D', {
        name = name,
        bodyType = 'Static',
        position = position,
        size = size,
    })
    body:addCollider({ name = name .. 'Collider', shape = 'Box', size = size })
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
    world:create('DirectionalLight3D', {
        name = 'Sun',
        rotation = { 50, 35, 0 },
        brightness = 1.1,
    })
    local environment = world:find('Environment')
    environment.ambient = { 110, 120, 140 }
    environment.sky.enabled = true
    environment.shadows.enabled = true
    -- A little haze makes far platforms fade into the sky.
    environment.fog.enabled = true
    environment.fog.density = 0.006

    -- The editor view draws lights as yellow wireframes; the game does not need them.
    environment.debug.gizmos.enabled = false

    -- A warm light over the island with the last coin.
    world:create('PointLight3D', {
        name = 'IslandLight',
        position = { 12, 11, 18 },
        color = { 255, 205, 115 },
        brightness = 2,
        range = 16,
    })

    for _, platform in ipairs(PLATFORMS) do
        box(world, platform[1], platform[2], platform[3], platform[4])
    end
end

return Level
```

- `environment.fog.enabled` и `fog.density` добавляют дымку; чем выше плотность, тем раньше скрываются дальние платформы.
- `environment.debug.gizmos.enabled = false` скрывает жёлтый каркас, который рисуется у света во время разработки. Это отладочная настройка, каркас — лишь помощник; включите его обратно, чтобы увидеть, где свет и как далеко он достаёт.
- `PointLight3D` освещает окрестности на расстояние `range`. Его `color` задаётся в диапазоне 0–255 (в отличие от 0–1 у цветов мешей); `brightness` — сила.

Запустите игру и дойдите до острова.

![Готовая игра: счётчик, платформы с монетами, туман и небо](../../../images/manual/first-3d-game/final.png)

!!! info "Реальное устройство"
    Как выглядят свет и туман, зависит от экрана и профиля качества. Урок проверен запуском игры с ними; посмотрите на результат и подберите числа по вкусу. `Environment:applyQualityProfile` снижает нагрузку на медленном компьютере, не убирая эффекты.

## Что попробовать

Каждый пункт мал и использует уже знакомое:

- Добавьте платформы в `PLATFORMS` и монеты в `COINS`; счётчик сам следует за `#COINS`.
- Поставьте `jumpSpeed` 12 и постройте башню.
- Дайте монете другой `color` или сделайте её больше через `size`.
- Добавьте второе действие `sprint` в `conf.lua` сцены и поднимайте `speed` персонажа, пока оно зажато.
- Добавьте `SpotLight3D` над стартом и сравните его с солнцем.

**Дальше:** [Поделитесь игрой](09-share-your-game.md).
