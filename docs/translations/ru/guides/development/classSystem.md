# Классы узлов и именование

Публичные свойства, методы и составные имена файлов используют lowerCamelCase; имена классов — PascalCase; пространства имён и каталоги — строчные буквы. Это следует соглашению v38. Код, комментарии и документация — на английском.

`source.engine.nodes` регистрирует встроенные классы. `Node.define(name, base)` определяет класс с общими методами и наследуемыми обработчиками initialize. `Node.instantiate` монтирует классы, опирающиеся на ресурсы, через их владельца; `Node.new` создаёт лёгкие узлы. Для мешей, источников света и камер, принадлежащих миру, используйте World3D:create, а для виджетов интерфейса — UI:create.

World3D раскладывает узлы верхнего уровня по Geometry, Lights, Cameras, Billboards и Scripts. Явные аргументы родителя сохраняют привязки и пользовательскую иерархию. Folder не вносит преобразования. Node3D наследует ближайшего пространственного предка; scale задаёт пространственный масштаб, а size — размеры геометрии, углы поворота — в градусах.

Вызывайте node:setProcess(true) только для узлов с update(dt), присоединённых к дереву NodeTree мира World3D. Зарегистрированные обработчики получают масштабированное время симуляции. Подключения поддерживают disconnect; уничтожение рекурсивно, безопасно при повторном входе и освобождает подписки и индексы владельцев. Узлы, принадлежащие ресурсам, нельзя переносить между разными мирами.

Виджетам интерфейса нужен явный родитель в CanvasGroup или у их владельца BillboardUI. Корни World2D принимают только CanvasGroup. Переназначение родителя тоже подчиняется этому правилу и защите от циклов.

Для пользовательских типов сцены или игры используйте world:registerNodeType(name,definition), а не
глобальный реестр Node.define. Каждый World3D хранит независимые имена и описания
свойств; World3D:create автоматически регистрирует обработку обновления для этих
типов. См. переиспользуемый игровой модуль BouncePad и его явную точку входа `register`.

## Пример: пользовательский тип узла

```lua
-- nodes/bouncePad.lua: one table is the whole definition.
local BouncePad = {
    base = 'Mesh3D',
    properties = { force = { default = 12, min = 0, hint = 'Upward speed given to a body.' } },
}

function BouncePad.initialize(self)
    self.color = self.color or { 0.2, 0.8, 0.4, 1 }
end

function BouncePad.register(world)
    return world:registerNodeType('BouncePad', BouncePad)
end

-- In the scene:
BouncePad.register(world)
local pad = world:create('BouncePad', { position = { 0, 0.5, 0 }, force = 20 })
local connection = pad:connect('destroying', function() print('pad removed') end)
connection:disconnect()      -- every connect returns a connection with :disconnect()
```
