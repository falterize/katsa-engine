# Создание сцен

Каждая сцена — самодостаточная папка. Её код, интерфейс, собственные узлы и системы
лежат вместе; сцена не перекладывает реализацию на другую сцену или общую фабрику
целой сцены. Общие сервисы движка остаются в `source/engine`.

```text
game/scenes/exampleScene/
    conf.lua          engine configuration
    menu-settings.lua     id, title, category, tags (read by menus and launchers)
    main.lua
    assets/
        models/
        textures/
        audio/
        shaders/
        fonts/
    nodes/
    systems/
    scripts/
        content.lua
        builders/
        behaviors/
        lighting/
        animation/
        data/
        catalog/
        ui/
            interface.lua
            panels/
            previews/
            examples/
            world/
```

Категории assets, nodes, systems и scripts, папка scripts/ui и перечисленные
подпапки assets обязательны, в том числе неиспользуемые.
Остальные вспомогательные подкатегории создаются только при необходимости.
Упаковщики проектов и сцен явно записывают записи каталогов, поэтому пустые категории
переживают упаковку в ZIP/.katsa, TAR и поддерживаемый 7z без файлов-маркеров. Названия категорий и модулей
чувствительны к регистру и следуют существующему соглашению lower camel case.
`init.lua` не является точкой входа сцены.

Перечисленные выше обязательные категории обязательны. Прочие внутренние подкатегории скриптов и UI
создаются только при использовании; не добавляйте пустые категории на все случаи.
`content.lua` — точка сборки сцены, а не склад несвязанных помощников.
Остальное в `scripts/` организуйте по ответственности:

| Категория | Содержимое |
| --- | --- |
| `scripts/builders/` | Построение уровней, объектов и ригов |
| `scripts/behaviors/` | Поведение сцены и способности, используемые системами и содержимым |
| `scripts/lighting/` | Настройка направленного света и смена дня и ночи |
| `scripts/animation/` | Клипы и помощники анимации, специфичные для сцены |
| `scripts/data/` | Декларативные раскладки сцены и другие авторские данные |
| `scripts/catalog/` | Маршрутизация каталога примеров и вспомогательные образцы |

`scripts/ui/interface.lua` строит игровой интерфейс; интерфейсы без камеры используют
`scripts/ui/controller.lua` как точку входа состояния и контроллера. Дополнительные модули UI кладите в scripts/ui,
в `panels`, `previews`, `examples` или `world` по назначению.
В `systems/` остаются непосредственно исполняемые модули, потому что их загружает видимый цикл
`main.lua`. Помощники этих модулей относятся в категории `scripts/`.

## Хост сцены и его модули

Все сцены работают на одном классе — `source/engine/scenes/runtime/host.lua`. Хост владеет миром,
рендерером, камерой, UI, маршрутизацией ввода, аудио, часами и освобождением ресурсов; `create` сцены
возвращает её состояние, игровая логика живёт там. Всё необязательное (панель инструментов, меню
паузы, сенсорное управление, оверлей консоли) — модули из списка. Приоритет списка: `options.modules`
рантайма (проект передаёт `game/runtime/modules.lua` через `game/runtime/application.lua`), затем
`modules = { ... }` в `conf.lua` сцены, затем список движка по умолчанию
`{ '@plugins', 'source.engine.debug.console.overlay' }`. Модуль — таблица, которую возвращает
`install(scene)`; он реализует нужные хуки, а `'@plugins'` — модули сцены включённых плагинов
(см. [плагины](plugins.md)).

| Хук | Когда |
| --- | --- |
| `created`, `ready`, `presentation` | после `create`; `presentation` один раз (`scene:preparePresentation()` вызывает его раньше) |
| `update(dt)`, `beforeUpdate(dt)`, `afterUpdate(dt)` | каждый кадр: до ввода, до обновления сцены, после камер |
| `afterRender`, `beforeUI`, `afterUI`, `resize`, `pause`, `exit`, `release` | отрисовка и жизненный цикл (`afterRender` — сразу после 3D-прохода, только в кадрах с рендером) |
| `keypressed`, `pointerpressed`, `pointermoved`, `textinput`, `wheelmoved`, `gamepadpressed`, `blocksInput` | с поглощением: первый модуль, вернувший `true`, останавливает событие до системы ввода |
| `keyUnhandled`, `wheelUnhandled` | систему ввода или UI клавиша/колесо не заняли |
| `keyreleased`, `mousebutton`, `pointerreleased`, `pointercancelled` | уведомления |

Состояние сцены может само реализовать `pointerpressed`, `pointermoved`, `pointerreleased` и
`wheelmoved`. Хост раскладывает UI по окну по семантике Roblox UDim2: Offset — всегда реальные
пиксели, Scale — доля родителя, `anchorPoint` — 0..1. Элементы у правого/нижнего края или по центру
задаются через Scale + Offset + `anchorPoint`; текст, который должен вмещаться в рамку, получает
`textScaled = true` (и `maxTextSize`) на самом узле.

## Запуск игры

Задайте `startScene` в `conf.lua` проекта как ID сцены, каталог сцены относительно проекта или
архив; игра может стартовать прямо в своей сцене без какого-либо селектора. Каждая папка с
`conf.lua` и `main.lua` внутри папки сцен проекта — сцена, известная по своему id
(имя папки или `id` в её `menu-settings.lua`); прямому пути к папке или архиву id не нужен.
Метаданные меню берутся из `menu-settings.lua` каждой сцены. Хост сцены — `source/engine/scenes/runtime/host.lua` (см. ниже).
Сцены меню и каталога без камеры работают на нём со своим коротким списком модулей: без
камеры хост пропускает 3D-проход и рисует только UI. Состояние с методом `canReuseWindowFrame()`
позволяет статичному меню показывать прошлый кадр, пока ничего не изменилось.

```text
katsa <project> --scene exampleScene
katsa <project> --scene game/scenes/exampleScene
katsa <project> --scene-package dist/exampleScene.zip
katsa path/to/exampleScene
```

## Настройки

```lua
-- conf.lua: what the engine needs to know before the scene runs (see docs/book/conf.md)
return {
    version = '1.0.9a',
    nodes = { 'bouncePad' },
    plugins = { pathfinding = true },
}
```

Всё остальное — код в `main.lua` / `scripts/content.lua`, где сцена строит свой мир:

```lua
function Scene.create(scene, context)
    -- The engine makes no camera: a scene that shows 3D creates one like any node.
    local world3D = scene.root:find('World3D')
    world3D.currentCamera = world3D:create('Camera3D', { position = { 0, 20, -60 } })
    scene.resources:define('portrait', 'scene://textures/portrait.jpg')
    world3D:configure({ ambient = { 120, 120, 135 } })
    scene:createPhysics3D({ backend = 'jolt', unitsPerMeter = 20 })
    ...
end
```

**Камеры — это узлы.** Сцена не получает камеру сама. Она создаёт `Camera3D` через `create`, как любой
другой узел, и делает её текущей через `World3D.currentCamera` (это же поле инспектора узла
World3D); создание камеры никогда не активирует её. `scene.camera` — лишь другое имя текущей
камеры: оно `nil`, когда у сцены её нет, и доступно только для чтения. Сцена без камеры
(меню, 2D-игра, редактор тайлов) пропускает весь 3D-проход (небо, свет, тени, отсечение) и рисует
только свой UI, поэтому ничего не платит за 3D, а джойстик и кнопки UP/DOWN, управляющие 3D-камерой,
остаются скрытыми. Код, читающий `scene.camera`, должен проверять `nil`.

`menu-settings.lua` (необязательный) содержит метаданные лаунчера и ничего больше; `id` по умолчанию — имя папки,
а указание `id`, `category`, `tags` или `description` в `conf.lua` — ошибка. Читайте его
из кода как `scene.package.menu` (`scene.package.id` — разрешённый id):

```lua
return { id = 'multiplayerCars', title = 'Multiplayer cars', category = 'Multiplayer', tags = { 'game', 'network' } }
```

Теги сцен: `tags = { 'physics', '2d', 'game' }` в `menu-settings.lua` перечисляет теги в нижнем регистре. Меню показывает
их под названием каждой сцены и фильтрует по ним: поле поиска сопоставляет название, id и слова тегов, а
выбор Tags оставляет сцены, у которых есть все выбранные теги. Сцена без `tags` показывает прежнюю `category`
как единственный тег. Фильтрация находится в `game/sceneTags.lua`.

Папки-категории — соглашение, а не требование (пустые папки теряются в Git и ZIP с GitHub); `main.lua` должен экспортировать три хука жизненного цикла `create`, `update` и `destroy` (`focus` и `draw` необязательны).

`version` (необязательный) — версия движка, для которой сделана сцена, записанная как `Version.release` в
`source/engine/core/version.lua` (сейчас `1.0.9a`: `MAJOR.MINOR.PATCH` плюс `a` альфа, `b` бета или `rc`;
без буквы — стабильная). Загрузчик сравнивает её с работающим движком (`Version.check`): любое
различие, старее или новее, пишет в консоль предупреждение о возможной несовместимости, а
`package.compatibility` содержит `{ status, message, declared }` (`same`, `older`, `newer`, `unknown`)
для показа лаунчером. Сцена без `version` молчит. Проекты объявляют то же
в своём `conf.lua` (`version`), проверка происходит один раз при запуске. Несовпадение никогда не блокирует загрузку.
Собственный номер движка — `Version.release` в `source/engine/core/version.lua`.

`scene:createPhysics3D(options)` объединяет переданные вами опции с явными опциями запуска.
`physicsBackend` переопределяет `options.backend`; `auto` использует движок по умолчанию с обычным
откатом. Stats показывает фактический решатель.

## Жизненный цикл main.lua

`main.lua` экспортирует именованный модуль, содержащий ровно такие хуки:

| Хук | Ответственность |
| --- | --- |
| `create(scene, context)` | Построить и вернуть состояние; вызвать приватные билдеры; найти и зарегистрировать системы |
| `update(state, dt)` | Каждый кадр, в том числе без фокуса окна: разослать фазы `scene.systems` и решить, что работает без фокуса |
| `destroy(state)` | Освободить системы и состояние сцены |
| `focus(state, focused)` | Необязательный: окно получило или потеряло фокус (см. [Фокус окна](focus.md)) |
| `draw(state)` | Необязательный: собственная отрисовка между 3D-сценой и UI |

`update3D` и `update2D` больше не хуки: это *фазы систем* (`systems:update3D(dt)`, `systems:update2D(dt)`),
которые рассылает `update`. Полное описание кадра, `scene.time` и часов 2D и 3D миров — в
[Цикле кадра и времени кадра](frameLoop.md).

Отправной точкой возьмите рабочий `game/scenes/physics/main.lua`. Он вызывает
`scripts.content.new(scene)` для построения, `scene:preparePresentation()` для
общей настройки представления, затем `scripts.ui.interface.create(state)`. Любые
дополнительные приватные билдеры можно вызывать прямо из `create`; не добавляйте `buildUI` и другие
публичные вспомогательные хуки в `main.lua`. Билдеры относятся в категоризированные модули `scripts`, в том числе `scripts/ui`.

Игровой хост предоставляет `world`, `camera`, `resources`, `audio`, `ui`, `systems`,
`settings` и `package`. Экземпляр, возвращённый `create`, становится `scene.demo`.

Порядок игрового кадра: движок обновляет World2D (HUD, прокрутку, 2D-физику, если сцена не шагает её
сама) и UI билбордов, затем ввод, затем `update` сцены, затем камеры и звук, затем рендеринг. `main.lua`
только рассылает вызовы в `systems`; времена кадра лежат в `scene.time` (см.
[Цикл кадра и время кадра](frameLoop.md)).

Пример `systems/simulation.lua` владеет существующим обновлением содержимого и обновлением
мира. У физики уже есть внутренний накопитель фиксированного шага: не добавляйте
второй цикл фиксированного шага и не обновляйте тот же сервис физики или мира снова в другом
хуке. Сцены-интерфейсы рассылают те же хуки через собственный главный модуль.

## Системы, управляемые кодом сцены

Перечисление файлов и цикл регистрации видны внутри `main.lua` каждой сцены,
а не спрятаны в общем загрузчике. Он один раз сканирует прямые `.lua`-файлы в
`systems/` при создании, сортирует по настроенному порядку и затем по имени файла,
загружает их модули и вызывает `create(state, scene, context, settings)`.

```lua
local systemSettings = {
    simulation = { order = 10, enabled = true },
    movement = { order = 20, enabled = true },
    ambientAudio = { order = 30, enabled = false },
}
```

Незаданные файлы получают порядок 100 и включены. Отсутствующий `order` тоже равен
100; дополнительные поля настроек передаются четвёртым аргументом конструктора. Файлы не на Lua и
подкаталоги игнорируются. Помощников кладите в `scripts`, а не в `systems`; каждый прямой Lua-файл
в `systems` должен экспортировать `create` и возвращать собственный экземпляр. Настраивайте, фильтруйте
или заменяйте цикл прямо в своей сцене, если политика загрузки отличается.

```lua
local Movement = {}
Movement.__index = Movement

function Movement.create(state, scene, context, settings)
    return setmetatable({ state = state, scene = scene }, Movement)
end

function Movement:update3D(dt)
    -- Update this system's gameplay here. The simulation system owns world stepping.
end

return Movement
```

Экземпляры могут предоставлять `start(owner)`, `update(dt)`, `update3D(dt)`,
`update2D(dt)` и `release()`. Каждая фаза обновления сохраняет порядок
регистрации. `start` выполняется один раз при первом включении. Отключённые системы не получают ни
`start`, ни обновлений, но их модуль и конструктор всё равно загружаются, чтобы их можно было
включить позже; держите побочные эффекты в `start`, когда запуск должен быть отложен.
Чтобы модуль вообще не загружался, отфильтруйте его в локальном цикле регистрации.

```lua
scene.systems:setEnabled('movement', false)
scene.systems:setEnabled('movement', true)
local active = scene.systems:isEnabled('movement')
```

Все зарегистрированные экземпляры, в том числе отключённые, освобождаются в обратном порядке
до разборки мира. Регистрация должна происходить вне колбэков обновления. Используйте
отложенные переходы SceneManager из колбэков контактов и запросов физики.

## Объект сцены, его корень и его мир

Скрипты сцены получают работающую сцену как `scene` (`context.scene`, `self` в системе). Начинайте с
`scene.root` — узла `Root`, который держит всё как обычные узлы, подобно `game` в Roblox:

```
Game                      scene.root
├─ World3D                the main 3D world (a node like any other)
│  ├─ Map, Player ...     what the scene creates
│  └─ World2D             the screen UI (`scene.root:find('World3D/World2D')`)
├─ ReplicatedStorage      always there; its content replicates
└─ ServerStorage          there in single-player and on a server; a client of a remote server has none
```

```lua
local house = scene.root:find('World3D/Map/House')   -- nil when a step is missing
local stored = scene.root:find('ServerStorage/Maps')
scene.root:find('World3D'):create('Mesh3D', { name = 'Box' })
```

### Поиск узлов по пути

`find` принимает имя или путь из имён потомков, разделённых `/` (каждый шаг — прямой потомок), у любого узла. Путь сопоставляется с реальными потомками, поэтому имена со `/` не требуют экранирования; когда несколько слэшей идут подряд, шаги разделяет последний:

```lua
node:find('House')                      -- a direct child
node:find('Map/House')                  -- a path
node:find('House', true)                -- anywhere below
node:find('Map/House', true)            -- the first step anywhere below, the rest child by child
node:find('World3D/Map/Test/odd')       -- a node named "Test/odd": a slash in a name is written as it is
node:find('Slashed//after')             -- "Slashed/" then "after": the last slash separates the steps
```

Сопутствующие помощники:

| Метод | Что делает |
| --- | --- |
| `node:findAncestor(name)` / `findAncestor({ className = 'World3D' })` | ближайший предок по имени или фильтру `name`/`className`/`tag` |
| `node:isDescendantOf(other)` | находится ли `other` выше узла |
| `node:getFullName([ancestor])` | путь узла от вершины (или от `ancestor`), обратный `find`: `ancestor:find(node:getFullName(ancestor)) == node` |
| `node:waitFor(path, callback)` | вызывает `callback(node)` сразу, если путь существует, иначе — как только добавляется узел, завершающий его; возвращает дескриптор (`handle.done`, `handle:cancel()`) |

```lua
-- a client waits for the server's map to arrive, then uses it
scene.root:waitFor('World3D/Map', function(map)
    print('map ready', map:find('House'))
end)
```

У `waitFor` нет таймаута (у движка нет часов ожидания для скриптов); отменяйте дескриптор сами.

Вложенный `World3D` (внутри `ViewportFrame`) — такой же узел: его потомки образуют его собственный внутренний мир, а `node:create` / `node:find` работают на нём так же, как на главном.

К мирам добираются через узлы: ни `scene.ui`, ни `world.root` нет. Узел мира —
`scene.root:find({ className = 'World3D' })`, главный UI — `scene.root:find('World3D/World2D')`;
скрипт хранит их в локальных переменных (`local world3D = scene.root:find({ className = 'World3D' })`).
Узел `World3D` создаёт потомков (`world3D:create`), обновляет их (`world3D:updateNodes(dt)`) и
отдаёт `environment`, `resources`, `physics`, `registerNodeType`, `prefabs`, `byName`, `lights`, `particles`, `shaderLayers`,
`layerGroups`, `configure`, `setCurrentCamera` и `setInteractionSource`. Потомков создаёт и любой
узел: `world3D:create('Mesh3D', {...}):create('Decal', {...})`. `scene.world` — внутренний сервис
главного мира движка (и сервис, привязанный к копии, внутри скриптов префабов); коду сцены он не нужен.

<details><summary>Поля и методы `scene`<br>
</summary>

| Поле | Что это |
| --- | --- |
| `root` | узел `Root`, описанный выше |
| `world` | внутренний сервис мира; используйте узел `World3D` (см. выше) |
| `camera` | 3D-камера по умолчанию |
| `physics`, `audio`, `resources`, `renderer` | сервисы, которыми владеет сцена |
| `settings`, `package` | `conf.lua` сцены и её пакет-архив или папка |
| `demo` | то, что вернул `create` сцены |

Жизненный цикл: `load`, `enter`, `exit`, `pause`, `resume`, `release`; кадр: `update(dt, realDt)`,
`draw`; ввод: `pointerpressed/moved/released`, `keypressed/keyreleased`, `textinput`,
`wheelmoved`, `gamepadpressed/released`.

</details>

## Приватные импорты модулей

`context:require('scripts.content')` импортирует из корня текущей сцены.
Внутри приватного модуля `require('scene.scripts.builders.object')` импортирует другой приватный
модуль через тот же контекст пакета. Его кэш локален для этого экземпляра пакета,
поэтому архивные сцены случайно не разрешаются в файлы встроенных сцен.
Модули движка используют обычный `require('source.engine...')`. Циклические приватные
импорты вызывают ошибку. Избегайте жёстко заданных путей встроенных сцен в переносимом содержимом.

## Собственные узлы

Узлы, используемые только одной сценой, держите в `nodes/` этой сцены. Например,
`nightPlayer/nodes` владеет `BouncePad` и `SceneButton`; `nodes/nodes` владеет
`OrbitNode`. Они регистрируются для каждого мира и не попадают в глобальный
реестр движка. Переиспользуемые типы узлов движка остаются в `source/engine/nodes`.

`settings.nodes = { 'bouncePad' }` загружает `nodes/bouncePad.lua` до создания:

```lua
local BouncePad = { base = 'Mesh3D' }

function BouncePad.register(world)
    return world:registerNodeType('BouncePad', BouncePad)
end

return BouncePad
```

Определение может вместо этого вернуть простое определение узла; тогда его имя файла становится
именем типа. Одинаковые приватные имена остаются изолированными между мирами. Классы движка
нельзя заменить определениями сцены.

### Узлы-папки

Большой узел может быть папкой. `settings.nodes = { 'vehicle' }` загружает `nodes/vehicle.lua`, а если
такого файла нет — `nodes/vehicle/init.lua`. `init.lua` собирает узел из соседних модулей,
которые загружает через `require('scene.nodes.vehicle.model')` (любое имя модуля с `scene.` работает
из каждого файла сцены, а части делят кэш модулей пакета):

```text
nodes/vehicle/
  init.lua          -- the node definition (base, properties, initialize, register)
  model.lua         -- deterministic driving, suspension, nitro, seats
  collision.lua     -- obstacle and car-versus-car response
  deformation.lua   -- replicable body dents
```

Образец — `multiplayerCars/nodes/vehicle`. Части, не касающиеся движка, — обычный Lua,
поэтому тесты могут загружать их без окна (`validation/tests/katsa/sceneRequire.lua`).

## Ресурсы и свойства Image

`scene://` разрешается из `assets/` текущей сцены; `shared://` — сначала из `assets`
движка, затем из папок проекта `sharedAssets` (см.
[conf.lua](../../book/conf.md)). Обычные пути относительно проекта и алиасы из
`scene.resources:define` по-прежнему поддерживаются. Изображения, модели,
шейдеры и звук делят эти пространства имён.

```lua
scene.root:find('World3D/World2D'):create('ImageRect', { image = 'shared://audio/ui/click.jpg', size = { 0, 64, 0, 64 } })
scene.audio:play('shared://audio/ui/click.wav')
scene.resources:image('portrait')
```

Пример с изображением требует настоящего изображения в `assets/audio/ui/click.jpg`;
названия каталогов не определяют тип ресурса. Нормализация обрабатывает разделители
и `.`; `..` не может выйти за пространство имён. Неизвестные схемы и абсолютные пути ресурсов
отклоняются. Сопутствующие файлы GLTF/OBJ/MTL остаются относительными к модели: упаковывайте
их вместе. Общие ресурсы дедуплицируются по каноническому пути и настройкам импорта и сэмплера;
изменяемые позы моделей принадлежат экземпляру. Области ресурсов удерживают монтирование
архивов, пока не освобождена последняя аренда.

## Архивы сцен и игр

```text
python tools/build/packageScene.py game/scenes/exampleScene dist/exampleScene.zip
python tools/build/packageProject.py --output dist
```

Поддерживаемые форматы сцен: ZIP, `.katsa`, USTAR TAR, TAR.GZ, TGZ
и 7z. Для распространения предпочтителен ZIP. 7z поддерживает данные stored, LZMA и LZMA2; другие
форматы не поддерживаются. RAR не поддерживается как переносимый вход. TAR допускает
обычные файлы и каталоги USTAR, но не ссылки и не расширения PAX/GNU.

Держите один корень сцены в корне архива или внутри одной объемлющей папки. Сохраняйте
регистр и обычные относительные пути без лишнего префикса `./`. Общие ресурсы
берутся из проекта-хоста. Среда выполнения принимает пути архивов относительно VFS, внешние
абсолютные пути архивов или FileData; папки — это пути VFS относительно проекта или сохранений.
Перетаскивание архива сцены на окно загружает её. Lua сцены — доверенный игровой код.

Полные архивы игр содержат корневые `main.lua`, `conf.lua`, `source`, `assets`
и `vendor`. Среда выполнения напрямую читает ZIP/.katsa игр. Для других поддерживаемых форматов или
ZIP с объемлющей папкой проекта используйте лаунчер:

```text
python tools/run/runProject.py --katsa katsa Game.tar.gz
```

Он перепаковывает во временный `.katsa` и удаляет его после выхода. Упаковка и запуск 7z
используют bsdtar, входящий в современный Windows. Python нужен только этим
инструментам разработчика, а не загрузке сцен во время выполнения.

## Выбор между скриптами и системами

Модули `scripts` импортируются и вызываются явно; папка содержит билдеры
содержимого, помощников, данные и категорию кода UI. Модули `systems` участвуют
в автоматической рассылке запуска, обновления и освобождения, которой владеет сцена. Одно лишь имя папки
не превращает вспомогательный код в планируемую систему. Построение UI и контроллеры
относятся в scripts/ui; необязательная отдельная система поведения UI может ими пользоваться.
О хуках узлов и хуках сцен и систем см. [создание узлов](nodeAuthoring.md).

## Переключение, стек и заморозка сцен

`manager:switch(factory, ...)` создаёт сцену, показывает её одну и освобождает все старые сцены
(стоп и play). `push`/`pop` кладут сцену поверх другой: нижняя сцена ставится на паузу через
необязательные `pause()`/`resume()` и по-прежнему рисуется. Чтобы покинуть сцену, не потеряв её, заморозьте её:

```lua
-- In the hub scene: open a mini-game; the hub is put aside with its world, physics and state.
self.manager:freeze('hub', MiniGame.new, level)

-- In the mini-game: go back. The mini-game is released, the hub continues where it was.
self.manager:thaw('hub')
```

- `manager:freeze(key, factory, ...)` сначала создаёт новую сцену (при неудаче ничего не меняется),
  показывает её одну и хранит до сих пор показывавшиеся сцены под `key`. Замороженная сцена не обновляется,
  не рисуется и не получает событий; её ввод сбрасывается, а область звука ставится на паузу. Она сохраняет всю
  свою память (мир, физику, ресурсы), и `jit.flush` не вызывается, поэтому возврат мгновенный.
- `manager:thaw(key, { freeze = otherKey })` снова показывает замороженные сцены и освобождает показанные
  сейчас. С `freeze` они вместо этого замораживаются под `otherKey`, так что две сцены могут сменять друг друга
  (хаб и мини-игра, игра и карта), не перезагружаясь.
- `manager:drop(key)` навсегда освобождает замороженную сцену; `manager:isFrozen(key)` и
  `manager:getFrozen(key)` спрашивают; освобождение менеджера освобождает каждую замороженную сцену.
- Сцена может определить `suspend()` и `resume()` (остановить таймер, скрыть курсор ...). `scene.suspended`
  истинно, пока она заморожена. Сцена может вызывать `freeze` или `thaw` из собственного обновления или событий:
  переход выполняется сразу после них.
- Замороженные сцены стоят память, а не время: держите их мало и делайте `drop` для тех, что не вернутся.

## Меню паузы

`game/runtime/pauseMenu.lua` — меню Esc в виде модуля. `Game` по умолчанию присоединяет его к каждой сцене;
`main.lua` сцены может вызвать `require('game.runtime.pauseMenu').attach(scene, true)`,
чтобы переопределить. Открытие ставит масштаб времени в 0, а закрытие восстанавливает прежнее значение; с
`keepTime = true` масштаб времени не трогается (размещённый мультиплеер продолжает симуляцию). Меню — это
оверлей внутри сцены, а не отдельная сцена, поэтому сцена продолжает обновляться под ним.

## Относительные require

Модуль может называть соседние файлы вместо записи полного пути, так что папки можно переносить без
правки require внутри них:

```lua
local Heap = require('./heap')              -- same folder: heap.lua (or heap/init.lua)
local Path = require('../path')             -- one folder up
local Grid = require('../../grid.cells')    -- two folders up, then grid/cells.lua
local Nav = require('./nodes.navMap3D')       -- subfolder: nodes/navMap3D.lua
```

- `./` — папка вызывающего файла, каждый `../` поднимается на папку выше; остаток — обычное
  имя через точки. Слеш работает везде, где работает точка (`./scripts/test/script` — это `./scripts.test.script`, `require('scene/scripts/x')` — это `require('scene.scripts.x')`). Для модулей, лежащих более чем в двух папках, используйте абсолютные имена `source.*`.
- Внутри сцены основа — корень сцены (то же дерево, что адресует `require('scene.…')`), так что
  сцена остаётся корректной, куда бы её ни упаковали. Модули движка по-прежнему подключаются абсолютно.
- Размещайте относительные require в начале файла. Относительное имя находит вызывающего через `debug.getinfo` при каждом вызове, поэтому внутри часто выполняемых функций используйте абсолютное имя (`source.…` или `scene.…` в сцене).
- Вызывающий определяется по его файлу, поэтому никогда не делайте хвостовой вызов: пишите `return (require('./part'))`.
- Манифесты плагинов используют ту же форму для своих модулей (`nodes = { NavMap3D = './nodes.navMap3D' }`)
  относительно папки плагина.
- Реализация: `source/katsa/core/native/relativeRequire.lua`, устанавливается поверх `require` загрузкой
  хоста и автономным запускателем тестов katsa.


## Реакция на изменение размера

`scene:onResize(function(width, height) ... end)` вызывает колбэк при каждом изменении размера сцены,
после подгонки её 2D-слоя (так что `ui.width` и `ui.height` уже имеют новый размер). Он живёт
столько же, сколько сцена; возвращаемая им функция снимает колбэк раньше. Используйте это для всего,
что зависит от размера экрана, например для физических границ `appShowcase`, вместо сравнения
размера в каждом кадре.
