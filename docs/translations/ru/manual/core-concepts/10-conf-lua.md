# conf.lua

У каждого проекта и каждой сцены есть `conf.lua`: Lua-файл, возвращающий таблицу. Примеры показывают самые нужные ключи; таблицы в конце перечисляют все.

**Вы узнаете**

- ключи `conf.lua` проекта,
- ключи `conf.lua` сцены,
- все ключи и их значения по умолчанию.

## Проект

```lua
-- fragment
return {
    identity = 'katsa-coin-run',     -- имя папки сохранений; после выпуска не меняйте
    title = 'Coin Run',              -- заголовок окна
    startScene = 'scenes/start',
    scenes = 'scenes',               -- где лежат сцены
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

Всегда задавайте `identity`: проект без него наследует `katsa-engine` от движка и делит эту папку сохранений со всеми такими проектами. `startScene` называет сцену, которая запускается первой; без неё окно показывает сообщение, что запускать нечего.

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

## Все ключи проекта

| Ключ | По умолчанию | Значение |
| --- | --- | --- |
| `identity` | `katsa-engine` (из conf движка) | папка сохранений `Katsa/<identity>`; задайте свой, иначе проекты делят одну папку |
| `title` | `Katsa Game` | заголовок окна и имя программы |
| `startScene` | нет | сцена, которая запускается первой и на которую возвращает кнопка меню |
| `scenes` | `scenes` | папка, подпапки которой с `main.lua` — сцены |
| `sharedAssets` | нет | дополнительные папки `shared://` (абсолютные пути монтируются) |
| `frameRateLimit` | `0` (без ограничения) | ограничение частоты кадров; своё значение сцены заменяет его |
| `console` | `true` | системная консоль для каждого окна со сценой (никогда на Android) |
| `version` | версия движка | версия движка, для которой сделан проект; другая только предупреждает |
| `plugins`, `services` | нет | `{ name = true \| false \| { settings } }` для всех сцен |
| `startup` | нет | модуль, возвращающий `{ createScene, beforeLoad }`, вместо стандартного запуска |
| `window` | см. ниже | системное окно |
| `app` | см. ниже | данные программы и значок |

Ключи `window`: `width`, `height` (1280 x 720 с учётом DPI системы), `minwidth`, `minheight` (320 x 240), `title`, `resizable` (`true`), `borderless`, `fullscreen`, `fullscreentype` (`desktop` или `exclusive`), `vsync` (`true`, `false` или `adaptive`; на Android включён по умолчанию), `msaa`, `depth` (24), `stencil` (8), `highdpi` (`true`), `x`, `y` (по центру) и `content` для масштабирования содержимого (`width`, `height`, `mode` = `Disabled`/`CanvasItems`/`Viewport`, `aspect`, `scaleMode`, `factor`, `filter`, `displayScale`, `layoutScale`).

## Данные приложения { #application-info }

Каждое поле `app` — необязательная строка; их читают упаковщики (свойства файла Windows, пакет macOS, файл `.desktop` Linux, подпись Android) и `katsa.app`:

| Ключ | По умолчанию | Для чего |
| --- | --- | --- |
| `product` | `title` | имя программы |
| `assemblyName` | `identity` | имя файла собранной программы |
| `company`, `description`, `copyright`, `trademark` | пусто | свойства файла |
| `version` | `1.0.0` | версия игры (`katsa.app.getVersion()`) |
| `informationalVersion` | `version` | текст версии продукта |
| `fileVersion`, `assemblyVersion` | `version` из четырёх чисел | числовые версии (и код версии Android) |
| `packageId` | `com.katsa.<identity>` | идентификатор пакета и приложения Android |
| `icon` | значок движка | значок окна, программы и ярлыка |
| `orientation` | `Any` | куда телефон может поворачивать игру: `Any`, `Landscape` (обе альбомные стороны) или `Portrait` (обе портретные); манифест APK и подсказка ориентации SDL |

## Все ключи сцены

| Ключ | Значение |
| --- | --- |
| `input` | действия ввода сцены |
| `plugins`, `services` | накладываются на проектные (`false` убирает, таблица сливается) |
| `nodes` | собственные типы узлов сцены |
| `modules` | модули сцены (по умолчанию модули плагинов и оверлей консоли) |
| `frameRateLimit`, `console` | заменяют значение проекта, пока сцена работает |
| `server` | модуль жизненного цикла вместо `main` при `--server` |
| `version` | версия движка, для которой сделана сцена |
| `presentation` | `{ navigation = false }` скрывает панель devTools и меню отладки |

Сцена, запущенная сама по себе, берёт для программы ещё `identity`, `title`, `window` и `console`. `id`, `category`, `tags` и `description` относятся к `menu-settings.lua` и здесь — ошибка, как и удалённые ключи вроде `gravity`, `physics` и `world` (теперь это код).

**Дальше:** [Сохранение данных](11-saving-data.md).
