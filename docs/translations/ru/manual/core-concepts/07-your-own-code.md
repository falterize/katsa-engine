# Ваш собственный код

Как разбить игру на файлы и как делить класс между ними, не прописывая пути в `require`.

**Вы узнаете**

- шаблон модуля, которым пользуются уроки,
- классы по `className`, доступные везде как глобальные,
- какие глобальные имена даёт движок.

## Модули

Файл в `scripts/` возвращает таблицу. Другой файл загружает её через `require('scene.…')`, где `scene.` — папка сцены:

```lua
-- fragment
-- scripts/coins.lua
local Coins = {}
Coins.__index = Coins

function Coins.new(world, positions) ... end
function Coins:update(dt) ... end

return Coins
```

```lua
-- fragment
-- scripts/content.lua
local coins = require('scene.scripts.coins').new(world, POSITIONS)
```

Группируйте скрипты по ответственности (`builders`, `behaviors`, `ui`, `data`), один файл — одна идея. `main.lua` сцены остаётся списком из трёх функций.

## Классы по имени

Класс, нужный многим файлам, утомительно подключать через `require` везде. Дайте ему `className`:

```lua
-- fragment
-- scripts/inventory.lua
local Inventory = { className = 'Inventory' }
Inventory.__index = Inventory

function Inventory.new() return setmetatable({ items = {} }, Inventory) end
function Inventory:add(name) self.items[#self.items + 1] = name end

return Inventory
```

Теперь любой скрипт проекта или сцены может писать `Inventory.new()` без `require`: модуль загружается при первом обращении к имени.

- Класс **проекта** (в `scripts/` проекта) — глобальный везде. Класс **сцены** существует только внутри этой сцены.
- Имя класса — PascalCase, уникальное и никогда не совпадает с глобальными именами движка.
- `--smoke-test` загружает каждый класс один раз, поэтому класс с ошибкой падает уже при старте.
- `python tools/project/writeLuarc.py` пишет `.luarc.json`, чтобы языковой сервер Lua знал имена.

## Глобальные имена движка

Доступны в каждом скрипте проекта без `require`:

`CFrame`, `Color`, `UDim2`, `Vector2`, `Vector3`, `Signal`, `Cleanup`, `Geometry`.

Во всём остальном сцена пользуется своими объектами: `world:loadModel(path)`, `scene.resources`, `scene.input.map`, `scene.data` и узлами, созданными через `world:create`. Файл игры, которому нужен `require('source.engine...')`, — признак того, что у движка нет публичного способа; сообщите разработчикам.

**Дальше:** [Сервисы](08-services.md).
