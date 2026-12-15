# Nodes and the tree

Everything in a Katsa game is a node in a tree. This page shows how to make nodes, find them and remove them.

**You will learn**

- how to create a node and choose its parent,
- how to find nodes by name, class and tag,
- how to destroy a node.

## Creating

`world:create(className, properties, parent)` makes a node of a class with the given properties. Without a `parent` it goes under the world (for 3D, under the category folder of its kind). Every property can be set at creation and changed later.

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

A `Node3D` or `Node2D` is a *spatial group*: it keeps a position and moves its children. A `Folder` is a plain container with no transform.

## Finding

```lua
-- example
local group = world:create('Node3D', { name = 'Group' })
local a = world:create('Node3D', { name = 'A' }, group)
world:create('Mesh3D', { name = 'Crate' }, a)
a:addTag('solid')

print(group:find('A') == a)                         -- direct child by name: true
print(group:find('Crate', true) ~= nil)             -- recursive search: true
print(group:find('A/Crate') ~= nil)           -- a path
print(#group:getChildren(), #group:getDescendants()) -- 1  2
print(group:find({ tag = 'solid' }, true) == a)    -- true
print(group:find({ className = 'Mesh3D' }, true).name) -- Crate
```

`find(name)` looks at the direct children; `find(name, true)` looks at all descendants; a path with slashes walks down. A table filter can combine `className` (base classes match too), `tag` and `name`. `findAll` returns every match. The results are snapshots: arrays that do not change when the tree does.

## Changing the tree

```lua
-- example
local a = world:create('Node3D', { name = 'A' })
local b = world:create('Node3D', { name = 'B' })
local item = world:create('Mesh3D', { name = 'Item' }, a)
item.parent = b                  -- the same as item:setParent(b)
print(item.parent.name)          -- B
item:destroy()                   -- removes it with its children and its connections
print(b:find('Item'))            -- nil
```

`destroy` is safe to call twice. A destroyed node cleans up its children, its signal connections and what it registered to clean up.

## Names

A `name` need not be unique, but code that looks a node up by name expects one. Put unique names on the nodes you find.

!!! note
    Never destroy a body while the physics step runs (inside `triggerEnter` and similar callbacks): mark it and destroy it after the step, as the tutorials do.

**Next:** [The frame](03-the-frame.md).
