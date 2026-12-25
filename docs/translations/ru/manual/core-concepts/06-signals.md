# Сигналы

Сигнал сообщает другому коду, что что-то произошло, а отправитель не знает, кто слушает.

**Вы узнаете**

- как подключать, отключать и вызывать сигнал,
- какие сигналы есть у узлов,
- как узел убирает подключения.

## Класс Signal

`Signal` доступен везде как глобальная переменная.

```lua
-- example
local opened = Signal.new()
local connection = opened:connect(function(who)
    print(who .. ' opened the door')
end)
opened:emit('Ann')            -- Ann opened the door
print(opened:hasConnections()) -- true
connection:disconnect()
opened:emit('Bob')            -- ничего: никто не слушает

opened:once(function(who) print('first: ' .. who) end)
opened:emit('Cy')             -- first: Cy
opened:emit('Di')             -- ничего: `once` сработал один раз
```

- `connect(fn)` возвращает соединение с методом `:disconnect()`.
- `once(fn)` — соединение, которое снимается само после первого вызова.
- `emit(...)` вызывает все колбэки с аргументами. Колбэк, упавший с ошибкой, не останавливает остальные, а ошибка сохраняет свой стек.
- `clear()` снимает все соединения.

## Сигналы узлов

Класс узла перечисляет свои сигналы, и каждый — поле узла с `Signal`:

```lua
-- example
local body = world:create('Body3D', { name = 'Zone', bodyType = 'Static' })
world:create('Collider3D', { shape = 'Box', size = { 4, 4, 4 }, isTrigger = true }, body)
body.triggerEnter:connect(function(other)
    print(other.name .. ' entered')
end)
```

Другие сигналы, которые вам встретятся: `triggerExit`, `destroying`, сигналы указателя у узлов интерфейса (`press`, `release`, `click`, `enter`, `leave`) и сигналы `Window`. Их имена — на страницах классов. Динамические имена закрывают два помощника: `node:getAttributeSignal(name)` и `node:getPropertySignal(key)`.

Имя сигнала никогда не совпадает с именем метода или свойства класса. Поэтому сигнал называется `click`, а вызов, который запускает его из кода, — `node:tap()`.

## Уборка

Подключение к узлу, который живёт дольше слушателя, нужно снять, иначе оно удерживает функцию слушателя. Узел может владеть подключениями и убирать их при уничтожении:

```lua
-- example
local listener = world:create('Node3D', { name = 'Listener' })
local source = Signal.new()
listener:trackConnection(source:connect(function() print('ping') end))
listener:destroy()
source:emit()                  -- ничего: уничтожение слушателя сняло соединение
```

`node:onDestroy(fn)` вызывает функцию при уничтожении узла.

!!! tip
    Сигналы — для «что-то произошло». Для «каково значение сейчас?» читайте свойство.

**Дальше:** [Ваш собственный код](07-your-own-code.md).
