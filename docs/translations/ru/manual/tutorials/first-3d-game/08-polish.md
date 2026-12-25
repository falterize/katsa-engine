# Шлифовка

Игра готова. Эта страница добавляет атмосферы двумя небольшими изменениями и предлагает, что попробовать самостоятельно.

**Вы узнаете**

- как туман и точечный свет меняют картинку,
- где найти остальные настройки окружения.

## Туман и свет

Замените `level.lua` ещё раз. Добавлены строки тумана и `PointLight3D` — тёплый свет над островом.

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
    -- Haze from 10 meters on makes the far platforms fade into the sky.
    environment.fog.offset = 10
    environment.fog.density = 0.03
    -- The editor view draws lights as yellow wireframes; the game does not need them.
    environment.debug.gizmos.enabled = false
    -- A warm light over the island with the last coin.
    world:create('PointLight3D', {
        name = 'IslandLight',
        position = { -6, 8, 18 },
        color = { 255, 205, 115 },
        brightness = 2,
        range = 14,
    })
    for _, platform in ipairs(PLATFORMS) do
        box(world, platform[1], platform[2], platform[3], platform[4])
    end
end

return Level
```

- Туман включён по умолчанию и очень слабый. `fog.offset` — где он начинается, в метрах от камеры, а `fog.density` — как быстро густеет: дальние платформы теперь растворяются в небе.
- `environment.debug.gizmos.enabled = false` скрывает жёлтый каркас, который рисуется для источника света во время разработки. Включите его обратно, чтобы увидеть, где свет и докуда он достаёт.
- `PointLight3D` освещает всё вокруг на расстоянии `range`. Его `color` задаётся от 0 до 255 (в отличие от 0–1 у цветов мешей); `brightness` — его сила.

Запустите игру и дойдите до острова.

![Готовая игра: счётчик и время, платформы с монетами, дымка и небо](../../../images/manual/first-3d-game/final.png)

!!! info "Реальное устройство"
    Как выглядят свет и туман, зависит от экрана и профиля качества. Урок проверен запуском игры с ними; посмотрите на результат и подберите числа на свой вкус. `Environment:applyQualityProfile` снижает нагрузку на медленном компьютере, не убирая эффекты.

## Что попробовать

Каждое — небольшое и использует уже знакомое:

- Добавьте платформы в `PLATFORMS` и монеты в `POSITIONS` в `coins.lua`; счётчик сам следует за числом монет.
- Повесьте монету повыше и увеличьте `JUMP_SPEED` в `player.lua`, чтобы до неё допрыгнуть.
- Дайте монетам другой `color` или увеличьте их через `size` (триггер оставьте больше диска).
- Заставьте платформу двигаться: дайте ей `bodyType = 'Kinematic'` и задавайте скорость каждый кадр в новой системе.
- Добавьте `SpotLight3D` над стартом и сравните его с солнцем.

**Дальше:** [Поделитесь игрой](09-share-your-game.md).
