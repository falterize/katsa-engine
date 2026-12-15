# Узлы и дерево

В игре на Katsa всё — узлы дерева. Эта страница показывает, как создавать узлы, находить их и удалять.

**Вы узнаете**

- как создать узел и выбрать родителя,
- как искать узлы по имени, классу и тегу,
- как уничтожить узел.

## Создание

`world:create(className, properties, parent)` создаёт узел класса с заданными свойствами. Без `parent` он попадает под мир (для 3D — в категорийную папку своего вида). Любое свойство можно задать при создании и менять позже.

```lua
-- example
local house = world:create('Node3D', { name = 'House', position = { 10, 0, 0 } })
local wall = world:create('Mesh3D', {
    name = 'Wall',
    shape = 'Box',
    size = { 4, 3, 0.2 },
    position = { 0, 1.5, 2 },
}, house)
wall.color = { 0.8, 0.8, 0.7 }
print(wall.parent.name, wall.position[2]) -- House  1.5
```

`Node3D` или `Node2D` — *пространственная группа*: у неё есть позиция, и она двигает детей. `Folder` — простой контейнер без преобразования.

## Поиск

```lua
-- example
local group = world:create('Node3D', { name = 'Group' })
local a = world:create('Node3D', { name = 'A' }, group)
world:create('Mesh3D', { name = 'Crate' }, a)
a:addTag('solid')

print(group:find('A') == a)                         -- прямой ребёнок по имени: true
print(group:find('Crate', true) ~= nil)             -- рекурсивный поиск: true
print(group:find('A/Crate') ~= nil)           -- путь
print(#group:getChildren(), #group:getDescendants()) -- 1  2
print(group:find({ tag = 'solid' }, true) == a)    -- true
print(group:find({ className = 'Mesh3D' }, true).name) -- Crate
```

`find(name)` смотрит прямых детей; `find(name, true)` — всех потомков; путь со слешами идёт вглубь. Табличный фильтр может сочетать `className` (подходят и базовые классы), `tag` и `name`. `findAll` возвращает все совпадения. Результаты — снимки: массивы, которые не меняются вместе с деревом.

## Изменение дерева

```lua
-- example
local a = world:create('Node3D', { name = 'A' })
local b = world:create('Node3D', { name = 'B' })
local item = world:create('Mesh3D', { name = 'Item' }, a)
item.parent = b                  -- то же, что item:setParent(b)
print(item.parent.name)          -- B
item:destroy()                   -- удаляет узел с детьми и подключениями
print(b:find('Item'))            -- nil
```

`destroy` можно вызывать дважды. Уничтоженный узел убирает детей, свои подключения сигналов и то, что зарегистрировал для очистки.

## Имена

`name` не обязано быть уникальным, но код, ищущий узел по имени, ждёт одного. Давайте уникальные имена узлам, которые ищете.

!!! note
    Никогда не уничтожайте тело, пока идёт шаг физики (внутри `triggerEnter` и подобных колбэков): пометьте его и уничтожьте после шага, как в уроках.

**Дальше:** [Кадр](03-the-frame.md).
