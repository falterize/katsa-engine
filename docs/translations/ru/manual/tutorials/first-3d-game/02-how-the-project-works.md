# Ваша первая 3D-игра: как устроен проект

Прежде чем что-то менять, посмотрите, что создал `createProject.py`. На странице названы все файлы, которых вы коснётесь.

**Вы узнаете**

- что делает `conf.lua`,
- что такое сцена и какие у неё три функции жизненного цикла,
- как связаны скрипты стартового проекта.

## Папки

```text
coin-run/
  conf.lua                  название, идентификатор сохранений, первая сцена
  assets/                   файлы всех сцен: модели, текстуры, звук, шрифты
  game/scenes/start/        пока единственная сцена
    conf.lua                настройки сцены: действия ввода, которые она читает
    main.lua                жизненный цикл: create, update, destroy
    menu-settings.lua       как меню показывает сцену (название, теги)
    scripts/                game.lua, level.lua, player.lua
    assets/ nodes/ systems/ файлы только этой сцены
```

Самого движка в проекте нет. Проект открывает копия движка, а при выпуске упаковщик кладёт движок и проект в один файл.

## conf.lua проекта

```lua
return {
    title = 'Coin Run',
    identity = 'katsa-coin-run',
    startScene = 'game/scenes/start',
    scenes = 'game/scenes',
}
```

`title` — заголовок окна. `identity` — имя папки сохранений; **не меняйте его после выпуска игры**, иначе сохранения не найдутся. `startScene` — сцена, которая запускается первой. В настоящем файле есть ещё таблица `app`: название компании, версия и значок программы, которую вы выпускаете.

## Сцена — это папка

В `main.lua` сцены только жизненный цикл. Движок вызывает три функции:

```lua
local Scene = {}

function Scene.create(scene, context)
    return context:require('scripts.game').create(scene, context)
end

function Scene.update(game, dt)
    game:update(dt)
end

function Scene.destroy(game)
    game:destroy()
end

return Scene
```

- `create(scene, context)` вызывается один раз. `scene` — запущенная сцена (узлы, ввод, время, сохранение); `context` загружает файлы самой сцены: `context:require('scripts.game')` — это файл `scripts/game.lua`. Что вернёт `create`, то получат `update` и `destroy`.
- `update(game, dt)` вызывается каждый кадр; `dt` — время с прошлого кадра в секундах.
- `destroy(game)` вызывается при закрытии сцены.

Вот весь контракт. Весь код игры в уроке лежит в `scripts/`, поэтому `main.lua` не меняется.

## Всё — узлы

`scene.root` хранит мир как дерево **узлов**. В дереве есть `World3D` (3D-мир), а в нём `World2D` (экран). Узел создаётся так: `world:create(className, properties, parent)`:

```lua
-- example
local box = world:create('Mesh3D', { shape = 'Box', size = { 1, 1, 1 }, position = { 0, 0.5, 0 } })
print(box.name, box.position[2])
```

а свойства читаются и меняются как поля. Свойства пишутся в camelCase, названия вариантов — строки в PascalCase (`'Box'`, `'Static'`).

## Скрипты стартового проекта

`scripts/game.lua` строит мир и двигает его каждый кадр:

```lua
local Game = {}
Game.__index = Game

function Game.create(scene, context)
    local world = scene.root:find('World3D')
    scene:createPhysics3D({ unitsPerMeter = 1, interpolate = true })
    world.physics = scene.physics3D

    local self = setmetatable({ scene = scene, world = world }, Game)
    context:require('scripts.level').build(world)
    self.player = context:require('scripts.player').create(scene, world)
    return self
end

function Game:update(dt)
    local scene = self.scene
    local dt3D = scene.time:scaled(self.world)
    self.player:update(dt3D)
    scene.physics3D:update(dt3D)
    self.world:updateNodes(dt3D)
    self.player:follow(dt3D)
end

function Game:destroy()
    self.player:destroy()
end

return Game
```

`create` находит 3D-мир, включает для него физику, затем просит `level.lua` построить уровень, а `player.lua` создать игрока. `update` делает один кадр в строгом порядке: читает ввод игрока, шагает физика, обновляются узлы, двигается камера. `scene.time:scaled(world)` — время кадра этого мира: если мир замедлить, его `dt` уменьшится.

Следующие страницы заменяют `level.lua` и `player.lua` и добавляют `coins.lua`, `hud.lua` и правки в `game.lua`. `main.lua` вы больше не открываете.

**Дальше:** [Строим уровень](03-build-the-level.md).
