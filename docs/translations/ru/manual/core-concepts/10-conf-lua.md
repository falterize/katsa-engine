# conf.lua

У каждого проекта и каждой сцены есть `conf.lua`: Lua-файл, возвращающий таблицу. На странице — ключи, которыми вы будете пользоваться; в [полном списке](../../book/conf.md) остальные.

**Вы узнаете**

- ключи `conf.lua` проекта,
- ключи `conf.lua` сцены.

## Проект

```lua
-- fragment
return {
    identity = 'katsa-coin-run',     -- имя папки сохранений; после выпуска не меняйте
    title = 'Coin Run',              -- заголовок окна
    startScene = 'game/scenes/start',
    scenes = 'game/scenes',          -- где лежат сцены
    frameRateLimit = 0,              -- 0: без ограничения
    window = { width = 1280, height = 720, resizable = true, vsync = true },
    app = {                          -- о программе: свойства файла, пакет, название в Android
        company = 'My Studio',
        version = '1.0.0',
        icon = 'assets/icon.png',
    },
    sharedAssets = { 'extra' },      -- ещё папки shared://
    plugins = { ik = true },         -- для каждой сцены
    services = { Audio = { volume = 0.8 } },
}
```

`identity` — единственный обязательный ключ проекта. `startScene` называет сцену, которая запускается первой; без неё окно показывает сообщение, что запускать нечего.

## Сцена

`conf.lua` сцены хранит то, что нужно только ей:

```lua
-- fragment
return {
    input = {                                  -- действия ввода, которые читает эта сцена
        jump = { 'key:space', 'pad:a' },
        moveLeft = { 'key:a', 'key:left', 'axis:leftx.left' },
    },
    plugins = { pathfinding = true },          -- true добавляет, false убирает плагин проекта
    services = { Audio = { volume = 0.3 } },   -- другие настройки для этой сцены
    nodes = { 'vehicle' },                     -- собственные типы узлов этой сцены
}
```

Данные для меню (`id`, `title`, `category`, `tags`) лежат не в `conf.lua`, а в `menu-settings.lua`.

## Строки привязки ввода

`'key:a'` — клавиша клавиатуры; `'pad:a'` — кнопка геймпада; `'axis:leftx.left'` — направление стика. Игрок может переназначить их, и изменённая игроком привязка сохраняется, когда вы меняете значения по умолчанию.

**Дальше:** [Сохранение данных](11-saving-data.md).
