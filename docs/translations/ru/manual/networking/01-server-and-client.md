# Сервер и клиент

Авторитетный сервер, клиенты с предсказанием и объекты, появляющиеся на каждом экране.

**Вы узнаете**

- про модель: авторитет, предсказание и интерполяцию,
- как определить реплицируемый объект,
- как запустить сервер и клиент.

## Модель

`source/engine/net` запускает **авторитетный сервер** и **клиентов с предсказанием** поверх `katsa.net` (UDP, ENet). Сервер владеет состоянием игры; клиенты отправляют ввод и отражают то, что реплицирует сервер. Всё — обычные таблицы Lua, поэтому подходит любой тип узлов.

| Часть | Поведение |
| --- | --- |
| Тик | сервер симулирует с фиксированной частотой `tickRate` (60 Гц) и отправляет снимки с частотой `snapshotRate` (20 Гц) |
| Авторитет | `spawn(kind, args, player)`: ввод этого игрока ведёт объект через `simulate`; без игрока объект принадлежит серверу |
| Предсказание | владеющий клиент сразу запускает `simulate` со своим вводом и помнит ввод, который сервер ещё не подтвердил |
| Согласование | каждый снимок сообщает, какой ввод сервер применил последним; клиент берёт состояние сервера и проигрывает остальной ввод заново |
| Интерполяция | остальные объекты показываются на 100 мс в прошлом и смешиваются между снимками |
| Потери | снимки ненадёжны, но повторяют изменённое состояние, а всё целиком — раз в секунду; ввод отправляется трижды |

Каналы: 1 надёжный упорядоченный (появление, исчезновение, чат), 2 ненадёжный последовательный (снимки), 3 ненадёжный непоследовательный (эффекты «выстрелил и забыл»).

## Определение объекта

Одно определение на вид, общее для сервера и клиента (положите его в `scripts/shared/`):

```lua
-- fragment
local function avatar(world)
    return {
        fields = { 'position:vec2', 'angle:angle' },                 -- реплицируемое состояние, "name:type"
        create = function(context, args, netId) return world:create('Body2D', args) end,
        destroy = function(object) object:destroy() end,
        simulate = function(object, input, dt) move(object, input, dt) end,   -- шаг по вводу
    }
end
```

Типы полей: `f32`, `f64`, `u8`, `u16`, `i32`, `bool`, `string`, `angle` (градусы, 16 бит), `vec2` и `vec3`. `simulate` должна давать одинаковый результат на обеих сторонах: используйте одну и ту же функцию.

## Запуск

```lua
-- fragment
local Net = require('source.engine.net')

-- сервер
local server = Net.Server.new(world, { port = 7777, tickRate = 60, snapshotRate = 20 })
server:define('Avatar', avatar(world))
server.playerAdded:connect(function(player)
    server:spawn('Avatar', { x = 100, y = 100 }, player)       -- player = авторитет
end)
server:start()
server:advertise({ name = 'My room', game = 'Cars' })          -- список в локальной сети, необязательно
-- каждый кадр: server:update(dt)

-- клиент
local client = Net.Client.new(world, { address = '127.0.0.1', port = 7777, name = 'Ann' })
client:define('Avatar', avatar(world))
client.inputProvider = function() return { x = axisX(), y = axisY() } end
client:connect()
-- каждый кадр: client:update(dt)
```

Сигналы: `server.playerAdded` и `playerRemoved`; `client.connected`, `disconnected`, `playerJoined`, `playerLeft`, `entitySpawned`, `entityRemoved`. Подключившийся клиент сначала получает все существующие объекты; объекты ушедшего игрока удаляются, если определение не задаёт `despawnWithAuthority = false`. Полный сервер отклоняет с `client.rejection == 'Server is full'`. Имена уникальны без учёта регистра (`uniqueNames = false` отключает).

## Авторитет и релевантность

- `clientAuthoritative = true` позволяет владельцу присылать состояние, для косметических объектов. Сервер принимает его только от этого игрока, а определение может добавить `validate(object, newState, elapsed, player)`, возвращающую `false, reason`, чтобы отбросить невозможный отчёт (срабатывает `server.stateRejected`).
- `server:setAuthority(object, player)` передаёт объект другому игроку или никому: так делает машина при смене водителя.
- `relevant(player, object)` ограничивает, кто получает объект; вычисляется при каждом снимке: управление интересом для больших миров.

!!! info "Реальное железо"
    Сетевые тесты в песочнице идут по локальному UDP. Реальная задержка, Wi-Fi и мобильный интернет ведут себя иначе: проверяйте с имитацией условий ([Хостинг и тесты](04-hosting-and-testing.md)) и на реальных устройствах.

**Дальше:** [Репликация](02-replication.md).
