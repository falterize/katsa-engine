# Плагины

Необязательные возможности, которые ядро никогда не подключает, и как написать свой.

**Вы узнаете**

- какие плагины поставляются и как их включить,
- что может дать манифест,
- как сделать собственный.

## Включение плагина

Плагин лежит в `source/plugins/<group>/<name>/` (группы — просто папки). Назовите его в `conf.lua` сцены:

```lua
-- fragment
return {
    id = 'myScene',
    plugins = { pathfinding = true, ik = true, uiStyler = true },
    -- или с настройками: plugins = { pathfinding = { cellSize = 2 } },
}
```

Сцена, не перечисляющая плагин, не видит его типов узлов, отладочных разделов и записей редактора. `plugins = { devTools = false }` убирает панель инструментов из одной сцены. Из кода `require('source.engine.plugins').require('name')` загружает Lua-API, а `Plugins.names()` перечисляет плагины сборки.

## Поставляемые плагины

| Плагин | Добавляет |
| --- | --- |
| `pathfinding` | A* по сеткам, графам и этажам, запечённую навигационную сетку, `NavMap3D`, `NavAgent3D`, `NavObstacle3D`: [Поиск пути](03-pathfinding.md) |
| `uiStyler` | таблицы стилей и темы для интерфейса: [UI styler](02-ui-styler.md) |
| `lod` | `LODGroup` ([LOD](../3d/09-lod-and-instancing.md)) |
| `ik` | `InverseKinematics3D` ([IK](../3d/13-inverse-kinematics.md)) |
| `ragdoll` | `Ragdoll3D` ([рэгдоллы](../3d/14-skeletons-and-blend-shapes.md)) |
| `mediaDevices` | микрофоны и веб-камеры ([голос](../networking/03-remotes-and-voice.md)) |
| `ffmpeg` | больше видеоформатов для `VideoFrame` (в Windows входит; в Linux и macOS нужен системный FFmpeg; на Android нет) |
| `ads` | вознаграждаемое видео через провайдера (ключи API берутся из конфигурации) |
| `devTools`, `imgui`, `profiler` | инструменты разработчика: [Инструменты разработчика](04-developer-tools.md) |

Плагин, что-то добавляющий в сцены, виден как **узлы со свойствами** в инспекторе, как `InverseKinematics3D`. Без узлов остаются только чистые провайдеры вроде `ads`.

## Создание своего

```text
source/plugins/<group>/myPlugin/
  plugin.lua    манифест
  init.lua      точка входа; возвращает API плагина
  nodes/        один модуль на тип узла
  extensions/   настройки и методы, добавляемые существующим классам узлов
```

```lua
-- fragment
-- plugin.lua: имя должно совпадать с именем папки
return {
    name = 'myPlugin', title = 'My plugin', version = '1.0.0',
    description = 'What it adds.', requires = {},
    options = { speed = 1 },                                   -- имя = значение по умолчанию; неверный тип — ошибка

    nodes = { Spinner3D = './nodes.spinner3D' },               -- новые типы узлов
    extend = { Body3D = './extensions.body3D' },               -- настройки и методы существующих классов
    quality = { Low = { myCost = 0.5 }, High = { myCost = 1 } },  -- значения по профилям качества
    debug = { key = 'myPlugin', title = 'My plugin',
              defaults = { enabled = false }, draw = './debug' },  -- Environment.debug.myPlugin
    services = { profiler = './profiler' },                    -- заменить нулевой сервис
    sceneModules = { './toolbar' },
    extensions = { propertyHints = './hints' },                -- необязательные файлы для других плагинов                            -- модули, устанавливаемые на хост сцены
}
```

Определение узла регистрируется как `world:registerNodeType`: `base`, `properties` (дескрипторы с `type`, `default`, `min`, `max`, `options`, `visibleWhen`), `initialize` и `update`. Ровно эти имена `world:create` принимает для узла: неизвестное имя — ошибка, в которой названо ближайшее подходящее. Плагин может требовать другие плагины (`requires`), и они загружаются первыми. Ядро никогда не должно подключать плагин.

## Взаимодействие плагинов

Плагин может предложить необязательный файл, который читают другие плагины, и при этом ни один из них не подключает другой. Манифест указывает файл в `extensions` под именем вида (kind); читающий плагин запрашивает все модули этого вида:

```lua
-- fragment
-- манифест плагина, у которого есть файл
extensions = { propertyHints = './hints' },

-- плагин, который читает такие файлы
local Extensions = require('source.engine.plugins.extensions')
for _, entry in ipairs(Extensions.modules('propertyHints')) do
    print(entry.plugin, entry.module.classes)
end
```

В списке только плагины, включённые сценой, а модуль загружается при первом запросе. Поэтому файлы выключенных плагинов, как и файлы, которые никто не читает, не загружаются вообще. Длинная форма `extensions = { kind = { name = { module = './x', ... } } }` добавляет именованные записи с дополнительными полями.

Так устроены описания, которые показывают инспектор и справочник узлов: это текст редактора, поэтому в движке их нет. Плагин devTools приносит описания классов движка (`source/plugins/tools/devTools/hints/`), а каждый плагин — свои, в файле `hints.lua`:

```lua
-- fragment
-- hints.lua плагина
return {
    classes = { Spinner3D = { speed = 'Degrees per second.' } },
}
```

!!! tip
    Скопируйте самый маленький плагин, похожий на ваш (`ik` для узла с решателем, `lod` для узла, управляющего детьми), и переименуйте его.

**Дальше:** [UI styler](02-ui-styler.md).
