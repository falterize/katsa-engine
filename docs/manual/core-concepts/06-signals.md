# Signals

A signal tells other code that something happened, without the sender knowing who listens.

**You will learn**

- how to connect, disconnect and emit a signal,
- the signals nodes have,
- how a node cleans up connections.

## The Signal class

`Signal` is available everywhere as a global.

```lua
-- example
local opened = Signal.new()
local connection = opened:connect(function(who)
    print(who .. ' opened the door')
end)
opened:emit('Ann')            -- Ann opened the door
print(opened:hasConnections()) -- true
connection:disconnect()
opened:emit('Bob')            -- nothing: no one listens

opened:once(function(who) print('first: ' .. who) end)
opened:emit('Cy')             -- first: Cy
opened:emit('Di')             -- nothing: `once` ran only once
```

- `connect(fn)` returns a connection with `:disconnect()`.
- `once(fn)` is a connection that removes itself after the first emit.
- `emit(...)` calls every callback with the arguments. A callback that raises an error does not stop the others, and the error keeps its stack.
- `clear()` removes every connection.

## Node signals

A node class lists its signals, and each one is a field of the node that holds a `Signal`:

```lua
-- example
local body = world:create('Body3D', { name = 'Zone', bodyType = 'Static' })
world:create('Collider3D', { shape = 'Box', size = { 4, 4, 4 }, isTrigger = true }, body)
body.triggerEnter:connect(function(other)
    print(other.name .. ' entered')
end)
```

Other signals you will meet: `triggerExit`, `destroying`, the pointer signals of UI nodes (`press`, `release`, `click`, `enter`, `leave`), and the signals of `Window`. Their names are in the class pages. Two helpers cover dynamic names: `node:getAttributeSignal(name)` and `node:getPropertySignal(key)`.

A signal never has the same name as a method or a property of its class. That is why the signal is `click` and the call that fires it from code is `node:tap()`.

## Cleaning up

A connection to a node that lives longer than the listener must be removed, or it keeps the listener's function alive. A node can own connections and clean them when it is destroyed:

```lua
-- example
local listener = world:create('Node3D', { name = 'Listener' })
local source = Signal.new()
listener:trackConnection(source:connect(function() print('ping') end))
listener:destroy()
source:emit()                  -- nothing: destroying the listener removed the connection
```

`node:onDestroy(fn)` runs a function when the node is destroyed.

!!! tip
    Signals are for "something happened". For "what is it now?" read the property.

**Next:** [Your own code](07-your-own-code.md).
