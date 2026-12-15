# Хостинг и тесты

Списки в локальной сети, выделенные серверы, плохие сети и числа, за которыми нужно следить.

**Вы узнаете**

- про обнаружение в локальной сети и хостинг,
- про безголовый выделенный сервер,
- как имитировать задержку и потери,
- про статистику.

## Серверы в локальной сети

```lua
-- fragment
server:advertise({ name = 'My room', game = 'Cars' })     -- на сервере

local browser = Net.browse()                              -- на клиенте
browser:refresh()                                         -- периодически
local servers = browser:update()                          -- { name, address, port, players, maxPlayers, game }
```

Обнаружение работает в локальной сети. Для матчмейкинга через интернет нужен отдельный сервис.

## Хостинг и выделенные серверы

Сервер никогда не делит состояние с клиентом по ссылке. Хостящий игрок запускает сервер в том же процессе или дочерним процессом и подключается к нему через loopback, как все остальные, поэтому хост и гости видят одно и то же, включая пинг. Сетевая сцена держит клиента в корне сцены, а сервер — в папке `server/` со своим `main.lua`; общий код лежит в `scripts/shared/`. `conf.lua` называет точку входа (`server = 'server.main'`); `--server` загружает её вместо `main.lua`, без окна. Ничто в `server/` и `scripts/shared/` не должно подключать клиентский код (виды, интерфейс, ввод, `katsa.graphics`); это проверяет тест.

```text
luajit tools/dev/katsa.lua ../katsa-engine-examples --scene multiplayerCars --server 7777 --name "My arena" --max-players 8
```

`--server` переключает в безголовый режим: окно и X-сервер не нужны, ничего не рисуется, цикл идёт с ограничением частоты. Процесс читает команды из стандартного ввода: `help`, `status`, `players`, `kick <id> [reason]`, `say <text>`, `net [preset | latency jitter loss duplicate]` и `quit`.

Параметры запуска, которые сетевая игра читает из `katsa.launchArguments`: `--host [port]` запускает сервер и подключается к нему, `--connect address[:port]` подключается к серверу, `--name Name` задаёт имя игрока.

## Плохие сети

Проверьте игру при потерях раньше, чем это сделают игроки:

```lua
-- fragment
local server = Net.Server.new(world, { simulate = { latency = 0.04, jitter = 0.01, loss = 0.05 } })
server:getConditions():set('poor')      -- менять во время работы; канал каждого игрока следует за этим
client:getConditions():cycle()          -- off, good, mobile, poor, terrible
```

`latency` и `jitter` — секунды, добавляемые в каждую сторону (круговой путь растёт вдвое от задержки); `loss` и `duplicate` — доли только для ненадёжных каналов: надёжные пакеты задерживаются, но не теряются. Пресеты: `off`, `good`, `mobile`, `poor`, `terrible`. Любая игра может читать `--sim-preset <name>`, `--sim-latency <ms>`, `--sim-jitter <ms>`, `--sim-loss <percent>` и `--sim-duplicate <percent>` через `Net.Conditions.fromArguments(katsa.launchArguments)`.

## Сглаживание и статистика

Клиент рисует удалённые объекты на `interpolationDelay` позади новейшего снимка; задержка подстраивается под измеренный джиттер (`adaptiveDelay = false` фиксирует её), а при опоздании снимка последнее движение продолжается не дольше `maxExtrapolation` секунд (0,06), затем удерживается. `client:getStats()` возвращает пинг, потери, снимков в секунду, возраст новейшего снимка, джиттер, задержку и число экстраполируемых объектов. Покажите их в панели Stats через `scene.netStats = function() return client:getStats() end`. `client:getPing()` и `player:getPing()` — круговые пути на уровне приложения, поэтому имитируемые условия в них видны.

!!! tip
    Эталонная игра для всего этого — `multiplayerCars`: авторитетная арена с машинами, ботами, чатом, голосом, исключением игроков и списком в локальной сети. Сначала прочтите её папку `server/`.

**Дальше:** [Плагины](../plugins-and-tools/01-plugins.md).
