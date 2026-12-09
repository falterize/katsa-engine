# Сцены как префабы

Любую сцену можно использовать как префаб, подобно `PackedScene` в Godot. Сцена загружается один раз в
приватном мире со своим обычным `main.lua`; то, что она построила под своим `World3D`, становится шаблоном.
`instantiate` строит свежую копию этого содержимого под `Node3D` в любом мире.

```lua
local enemy = world.prefabs:load('scene://prefabs/enemy')       -- once; cached per world
local boss = enemy:instantiate({
    name = 'Boss',
    position = { 0, 0, 20 },                                      -- the wrapper Node3D's properties
    overrides = { ['Body/Head'] = { color = { 1, 0, 0 } } },      -- properties of nodes by path
}, parentNode)                                                    -- parent defaults to the world
boss:find('Body/Head')                                            -- paths work as everywhere
world.prefabs:instantiate('scene://prefabs/enemy', { name = 'Grunt' })  -- load + instantiate
```

## Где находится сцена

`load` принимает то, чем обычно является сцена: папку, архив (`.zip`/`.katsa`), `FileData` или
путь `scene://` / `shared://` к ресурсам текущей сцены. Сцена-префаб обычно лежит рядом со
сценой, которая её использует, в `assets/prefabs/<name>/` (`conf.lua`, `main.lua`, `scripts/`, собственные
`assets/`). Обычные относительные пути тоже работают (`game/scenes/x`, `context.root .. '/../avatar'`);
префабы могут создавать другие префабы.

## Написание сцены-префаба

```lua
-- assets/prefabs/crate/main.lua
local Prefab = require('source.engine.scenes.package.packed.scene')

local function build(scene, context)             -- runs once, when the scene is packed
    local crate = scene.world:create('Mesh3D', { name = 'Crate', size = { 1, 1, 1 } })
    scene.world:create('SurfaceAppearance3D', { colorMap = './scene://textures/wood.png' }, crate)
    scene.world:create('BillboardUI', { name = 'Plate' }, crate) -- BillboardUI, SurfaceUI, World2D ...
end

return Prefab.define(build, {                    -- the hooks are optional
    create = function(scene, context) return { hits = 0 } end,   -- once per copy
    update = function(state, dt) end,                            -- every frame, per copy
    destroy = function(state) end,                               -- when the copy is destroyed
})
```

`build` строит содержимое (всё под `World3D` сцены и в её `World2D`).
Хуки — обычный жизненный цикл сцены (`create`, `update`, `destroy`) и
выполняются **для каждой копии** внутри сцены, которая её держит («сцена в сцене»): `scene` — это сцена-хозяин
со своими `scene.world`, `scene.resources`, `scene.settings`, `scene.package` и
`scene.node` (Node3D копии); всё остальное (`scene.physics3D`, `scene.input` ...) принадлежит хозяину.
`scene.world:create` помещает пространственные узлы под копию, а узлы UI и 2D — в собственный World2D копии (`scene:world2d()`, создаётся при первом использовании) и понимает собственные имена
ресурсов префаба, а `scene.world.prefabs` разрешает пути относительно префаба. Модули папки
`systems/` сцены создаются для каждой копии (`create(state, scene, context)`) и обновляются вместе с ней
(порядок через `define(build, { systems = { name = { order = 20 } } })`). Копии обновляются
через `world:updateNodes(dt)`, как пользовательские типы узлов (`update3D` копии получает масштабированную
`dt` этого мира, `update2D` — дельту приложения, масштабированную World2D самой копии, как в сцене), которые сцена-префаб тоже может объявлять
(`settings.nodes`, `settings.plugins`). Сцена без хука `build` упаковывается выполнением её
`create` и не запускает скриптов.

## Пути

`scene://x` в префабе — ресурс сцены-префаба; `./scene://x` — то же самое, а
`../scene://x` — ресурс сцены, которая его загрузила (`../../scene://x` — ещё на уровень выше, `./`
игнорируется, как в путях модулей Lua). Префаб внутри префаба использует то же: префаб аватара
загружается через `'../scene://prefabs/avatar'` из префаба игрока. Алиасы манифеста
`settings.assets` префаба тоже работают.

Пути переписываются при построении узла (хук `build`, `scene.world:create`). Строка, которую
скрипт позже присваивает уже существующему узлу (`node.colorMap = 'scene://x.png'`), не переписывается,
потому что узел не знает, какая сцена её записала, и `scene://` тогда означает сцену, которая держит
мир. Для этого и для использования ресурсов префаба извне каждый загруженный префаб отзывается
на своё имя как на схему:

```lua
world.prefabs:load('scene://prefabs/apple')                      -- the name is the scene id: 'apple'
world.prefabs:load('scene://prefabs/apple', { name = 'fruit' })  -- or a name of your choice
node.colorMap = 'apple://textures/ripe.png'                       -- same file from anywhere
```

Имена — буквы, цифры, `_` и `-`; `scene` и `shared` зарезервированы. Они регистрируются в
корнях ресурсов мира, поэтому любой узел и любой скрипт этого мира их читает. Имя, заданное в
`{ name = ... }`, должно быть допустимым и свободным, иначе `load` выбрасывает ошибку. Имя по умолчанию (id
сцены) достаётся первой сцене, у которой оно есть: сцена, чей id не является допустимым именем (`my prefab`,
`shared`) или занят, всё равно загружается, просто у неё нет `<id>://`, поэтому таким сценам дайте `name`.
`scene.resources:canonical('scene://x.png')`
также превращает собственный путь префаба в настоящий.

## Что копируется

- Каждый узел под World3D сцены с его свойствами инспектора, атрибутами и тегами, в
  порядке. Ссылки на узлы между копируемыми узлами (свойства и атрибуты) восстанавливаются; ссылка
  на что-либо вне префаба отбрасывается.
- Камеры копируются, но никогда не становятся текущей камерой. Собственный Environment сцены не
  копируется (префаб — только содержимое). Её **World2D копируется как узел World2D** внутри Node3D копии
  (`Crate/World2D`): у каждой копии собственный интерфейс с содержимым HUD сцены, потомками Node2D/Camera2D
  и свойствами World2D (`timeScale`, `gravity`, `transparency`, `layerGroup`,
  `currentCamera`). Он работает как любой интерфейс мира выше и уничтожается вместе с
  копией. Другие узлы World2D, созданные сценой, копируются так же. Узлы со своим UI (BillboardUI, SurfaceUI ...) сохраняют
  своих потомков UI. Узлы, которые создаёт импортированная модель, не копируются: файл модели
  импортируется заново, так что скелеты, скины и анимация работают. Узлы, которые сцена добавила под импортированную
  кость, присоединяются к корню модели.
- Имена ресурсов сцены (`scene://...`, алиасы манифеста вроде `stone`) переписываются, чтобы
  импортирующий мир их нашёл; алиасы регистрируются в его манифесте как `<sceneId>:<alias>`.
- Мир регистрирует меши по уникальному имени; копия меша, чьё имя занято, регистрируется
  под именем с суффиксом (`Crate_2`), но продолжает показывать своё, так что пути внутри каждой копии одинаковы.
- Типы узлов и плагины, объявленные сценой (`settings.nodes`, `settings.plugins`), регистрируются
  в принимающем мире при первом использовании, поэтому их хуки `update`/`start` выполняются в каждой копии.
- У обёртки есть атрибут `ScenePath`.

`packed:require('scripts.data')` возвращает модуль сцены-префаба (данные, лежащие рядом с её узлами).

## Пример

replicationLab использует префабы всех трёх видов: `assets/prefabs/avatar` (персонаж со своим
деревом анимации, по одному на удалённого игрока и бота), `assets/prefabs/player` (локальное тело-капсула,
носящее префаб аватара) и `assets/prefabs/maps/*` (карта раунда; сервер размещает одну на
арене и читает её `scripts/data.lua` ради монет и высоты земли).

## World2D внутри любого узла

World2D может быть потомком любого узла, а не только своего World3D: `world:create('World2D', props,
holder)`. Он принадлежит первому World3D выше него, покрывает экран, как раньше (его положение в
дереве не имеет пространственного смысла), перечисляется в `world.uis` и уходит вместе со своим родителем. Он не может
находиться внутри виджета, другого World2D или другого World3D.

Внутри `ViewportFrame` это интерфейс этого вьюпорта: копия префаба, помещённая в World3D
вьюпорта, держит там свой World2D (рисуется во вьюпорт, кликабелен в нём), а
мир вьюпорта загружает упакованные сцены менеджером сцен мира, держащего рамку.
