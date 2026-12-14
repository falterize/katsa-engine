# conf.lua

У каждой игры, проекта и сцены есть один `conf.lua`. Это обычный файл Lua, который возвращает таблицу. На этой
странице перечислены все ключи. Всё необязательно, кроме `identity` у игры или проекта.

```lua
return {
    -- application (game or project; a scene run on its own may set these too)
    identity = 'my-game',          -- save folder name (Katsa/<identity>); never change it
    title = 'My Game',             -- window title
    version = '1.0.9a',            -- engine version it was made for; a mismatch only warns
    frameRateLimit = 0,            -- 0 = uncapped, otherwise frames per second
    console = true,                -- console window (Windows)
    externalStorage = true,        -- save to external storage (Android)
    window = {
        width = 1280, height = 720, minwidth = 320, minheight = 240,
        resizable = true, borderless = false,
        fullscreen = false, fullscreentype = 'desktop', display = 1,
        x = nil, y = nil,          -- nil: the system chooses
        vsync = false,             -- true, false or 'adaptive'
        msaa = 0, depth = 24, stencil = 8,
        highdpi = true, usedpiscale = true,
    },
    app = {                        -- about the application (see "Application info" below)
        product = 'My Game', company = 'My Studio', description = 'A small game',
        copyright = 'Copyright (c) 2026 My Studio', trademark = '',
        version = '1.0.9', informationalVersion = '1.0.9-beta+5',
        fileVersion = '1.0.9.0', assemblyVersion = '1.0.0.0',
        assemblyName = 'MyGame',   -- file name of the executable; default: identity
        packageId = 'com.mystudio.mygame', -- bundle / Android application id
        icon = 'icon.png',         -- PNG of the project; default: the engine's icon
    },
    audio = { mic = false, mixwithsystem = true },
    modules = { physics = true, video = false },

    -- project: scenes and assets
    startScene = 'game/scenes/menu',   -- scene folder or id; none: a message in the console
    scenes = 'game/scenes',            -- folder of scenes (default: scenes/)
    sharedAssets = { 'extra', '/abs/folder' },  -- more shared:// folders after the engine's

    -- scene (plugins above also work here)
    nodes = { 'vehicle' },             -- node types private to the scene
    plugins = { ik = true, pathfinding = false }, -- project: for every scene; scene: true adds,
                                       -- false removes a project plugin for this scene
    services = { Audio = { volume = 0.8 }, Hud = true }, -- see Services below
    server = 'server.main',            -- dedicated server entry (`--server`)
}
```

Данные меню (`id`, `category`, `tags`, `description`) лежат в `menu-settings.lua` сцены.

## Информация о приложении

Блок `app` описывает программу так же, как .NET описывает `Product`, `Company`, `AssemblyName` и
`FileVersion`. Каждое поле необязательно, а отсутствующее вычисляется:

| Поле | По умолчанию | Для чего |
| --- | --- | --- |
| `product` | `title` | название продукта (свойства файла в Windows, имя бандла macOS, подпись в Android) |
| `assemblyName` | `identity` | имя исполняемого файла (`MyGame.exe`, `MyGame.app`, `MyGame.apk`) |
| `company`, `description` | пусто | свойства файла в Windows, комментарий `.desktop` |
| `copyright`, `trademark` | пусто | Windows `LegalCopyright` / `LegalTrademarks`, строка авторских прав macOS |
| `version` | `1.0.0` | показываемая версия (Android `versionName`, короткая версия macOS) |
| `informationalVersion` | `version` | произвольный текст вроде `1.0.9-beta+5` |
| `fileVersion`, `assemblyVersion` | `version` в виде `a.b.c.d` | числовые версии Windows |
| `packageId` | `com.katsa.<identity>` | идентификатор бандла macOS, идентификатор приложения Android |
| `icon` | значок движка | значок окна и значок, который упаковщик записывает для каждой платформы |

Строки обрезаются до 250 символов. Значок окна устанавливается при запуске; упаковщик
(`tools/build/packageProject.py`) записывает те же значения в исполняемый файл, поэтому свойства файла,
панель задач и Диспетчер задач показывают их ещё до запуска игры.

### Изменение во время работы игры

То, что операционная система взяла из исполняемого файла (описание в Диспетчере задач, ресурсы версии),
фиксируется при сборке файла. Запущенная игра может менять следующее:

```lua
-- Window icon: an image path of the project or an ImageData
katsa.app.setIcon('icons/low-health.png')
katsa.app.setIcon(katsa.image.newImageData(32, 32))
katsa.app.setIcon()                     -- back to the configured icon

-- Window title (taskbar, alt-tab, and the window list of the Task Manager)
katsa.app.setTitle('My Game - level 3')

-- Process name (Linux: top, ps, system monitor; Windows and macOS return false)
katsa.app.setProcessName('mygame-lobby')

-- Read what conf.lua said
local info = katsa.app.get()
print(info.product, info.version, info.company)
```

Сцена `appShowcase` из примеров показывает всё это: окно сжимается из безрамочного окна
на весь экран, его заголовок, значок и имя процесса меняются каждые 0,12 с, оно прыгает, растягивается и тает,
а указатель подводится к кнопке закрытия, которая завершает работу (Escape или красная кнопка завершают её в любой
момент).

Обычно используют заголовок, следующий за состоянием игры, значок с тревогой или числом уведомлений и
имя, показывающее, в каком режиме работает выделенный сервер:

```lua
function scene:update(dt)
    if self.health < 0.25 and not self.warned then
        self.warned = true
        katsa.app.setIcon('icons/danger.png')
        katsa.app.setTitle('My Game - LOW HEALTH')
    end
end
```

## Какой conf учитывается

| Как запущено | Ключи окна и приложения | Сцены, плагины |
| --- | --- | --- |
| Проект (`conf.lua`, без `main.lua`) | проекта | проекта, затем каждой сцены |
| Сцена (`conf.lua` + `main.lua`) сама по себе | сцены (`identity`, `title`, `window`, `audio`, `modules`, `console`, `externalStorage`) | сцены |
| Сцена внутри проекта | проекта: окно существует до загрузки любой сцены | сцены поверх проекта |
| Игра (свой `main.lua`, своя копия движка) | собственные | собственные |

Собственный `conf.lua` движка — основа любого проекта и сцены, запущенных на нём, поэтому не названный `identity`
принимает значение `katsa-engine`.

## Плагины

`plugins = { name = true | false | { настройки } }` везде. Проект включает плагины для всех сцен; сцена
может добавить ещё, изменить настройки (её таблица накладывается на таблицу проекта) или выключить один для себя
значением `false`. Неизвестное имя плагина или настройка — ошибка.

## Сервисы

`services = { Имя = true | false | { настройки } }` так же, для модулей `className` из `scripts/`, которые
стартуют с программой или сценой: см. [Сервисы](../guides/development/services.md).

## Чего нет в conf.lua

Всё, что не является технической настройкой, — это код сцены, написанный там, где сцена строит свой мир:

| Раньше в conf | Теперь |
| --- | --- |
| `physics = { backend = 'jolt' }` | `scene:createPhysics3D({ backend = 'jolt' })` |
| `physics2D = { ... }` | `scene:createPhysics2D({ ... })` |
| `gravity`, `gravityDirection` | параметры `createPhysics2D` / `createPhysics3D` |
| `world = { sky = ..., ambient = ... }` | `world3D:configure({ sky = { enabled = false } })` |
| `assets = { stone = { path = ... } }` | `scene.resources:define('stone', { path = ... })` |
| `layoutVersion`, `catalog`, `enabled`, `gammacorrect` | убраны |

В conf сцены по-прежнему могут лежать её собственные константы (любые другие ключи); сцена читает их через
`scene.settings`. Удалённые ключи, перечисленные выше, сообщаются как ошибки, поэтому старые сцены падают громко.
