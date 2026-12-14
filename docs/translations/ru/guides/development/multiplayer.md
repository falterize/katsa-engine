# Мультиплеер (сетевой код движка)

`source/engine/net` запускает **авторитетный сервер** и **предсказывающие клиенты** поверх
[katsa.net](../katsa/net.md). Сервер владеет состоянием игры; клиенты отправляют ввод и отражают
то, что реплицирует сервер. Всё — простые таблицы Lua, поэтому это работает с любым типом узлов.

<!-- diagram:multiplayer -->
<p align="center"><picture>
<source media="(prefers-color-scheme: dark)" srcset="../../images/diagrams/multiplayer-dark.png">
<img alt="Авторитетный сервер, симулирующий на 60 Гц и отправляющий снимки на 20 Гц клиентам, которые предсказывают собственный ввод и интерполируют остальное; ниже — три режима столкновений машин." src="../../images/diagrams/multiplayer-light.png" width="900">
</picture></p>
<!-- /diagram:multiplayer -->

```lua
local Net = require('source.engine.net')

-- Shared by server and client: one definition per kind of replicated object.
local function avatar()
    return {
        fields = { 'position:vec2', 'angle:angle' },          -- replicated state ("name:type")
        create = function(context, args, netId) return world:create('Body2D', args) end,
        destroy = function(object) object:destroy() end,
        simulate = function(object, input, dt) move(object, input, dt) end, -- input-driven step
    }
end

-- Server
local server = Net.Server.new(world, { port = 7777, tickRate = 60, snapshotRate = 20 })
server:define('Avatar', avatar())
server.playerAdded:connect(function(player)
    server:spawn('Avatar', { x = 100, y = 100 }, player)       -- player = authority
end)
server:start()
server:advertise({ name = 'My room', game = 'Cars' })          -- LAN list (optional)
-- every frame: server:update(dt)

-- Client
local client = Net.Client.new(world, { address = '127.0.0.1', port = 7777, name = 'Ann' })
client:define('Avatar', avatar())
client.inputProvider = function() return { x = axisX(), y = axisY() } end
client:connect()
-- every frame: client:update(dt)
```

## Как это работает

| Часть | Поведение |
| --- | --- |
| Такт | Сервер симулирует с фиксированной `tickRate` (60 Гц) и отправляет снимки с `snapshotRate` (20 Гц). |
| Авторитет | `spawn(kind, args, player)`: ввод этого игрока управляет объектом через `simulate`. Без игрока объектом владеет сервер. |
| Предсказание | Клиент-авторитет сразу выполняет `simulate` со своим вводом и хранит неподтверждённые вводы. |
| Согласование | Каждый снимок несёт последний ввод, применённый сервером. Клиент берёт состояние сервера и проигрывает оставшиеся вводы заново. |
| Интерполяция | Остальные объекты показываются на 100 мс в прошлом (`interpolationDelay`), смешиваясь между снимками по типу поля. |
| Потери | Снимки ненадёжны; каждый несёт полное состояние изменённых объектов, а всё повторяется раз в секунду. Вводы отправляются трижды. |
| Авторитет клиента | `clientAuthoritative = true`: владелец отправляет состояние (для косметических или некритичных объектов); сервер принимает его только от этого игрока. |
| Релевантность | `relevant(player, object)` ограничивает, кто получает объект; пересчитывается при каждом снимке. |

Типы полей: `f32`, `f64`, `u8`, `u16`, `i32`, `bool`, `string`, `angle` (градусы, 16 бит), `vec2`,
`vec3`. `simulate` должен давать одинаковый результат на сервере и клиенте (используйте одну и ту же функцию).

## Удалённые события и функции

```lua
server:remote('Chat'):onServer(function(player, text)           -- client -> server
    server:remote('Chat'):fireAll(player.name, text)             -- server -> clients
end)
client:remote('Chat'):onClient(function(author, text) end)
client:remote('Chat'):fireServer('hello')

server:remote('Buy'):onRequest(function(player, item) return true, 'ok' end)
client:remote('Buy'):request(function(success, status) end, 'nitro')
```

Аргументами могут быть nil, булевы значения, числа, строки и таблицы со строковыми ключами или массивы. Никогда не доверяйте
аргументам клиента: проверяйте их в обработчике на сервере.

Обе стороны читают недоверенные байты, поэтому обе пропускают каждое сообщение через `net/link/guard.lua`. Данные, которые
нарушают формат передачи (усечённые, значение вложено глубже 32 уровней, неизвестный тег), логируются
как предупреждение и отбрасываются; получатель продолжает работать. Каждое такое сообщение увеличивает счёт нарушений
отправителя, который падает на единицу каждые две секунды. При достижении 8 игрок отключается с сообщением `Too many
invalid messages` (клиент покидает сервер с `Too many invalid messages from the server`);
корректный трафик счёт не сбрасывает. Ошибка в игровом коде — не вина отправителя: обработчик
(`onServer`, `onClient`, `onRequest`, функция `validate`), который выбрасывает ошибку, логируется как ошибка с
трассировкой и никогда не засчитывается. Неудавшийся запрос всё равно получает ответ без значений, а неудавшийся
`validate` отклоняет состояние. Пароля входа и шифрования нет: публичный сервер должен
сам проверять имена и аргументы.

## Вход, выход и списки

`server.playerAdded` / `playerRemoved`, `client.connected` / `disconnected` / `playerJoined` /
`playerLeft` / `entitySpawned` / `entityRemoved` — сигналы (`signal:connect(fn)` возвращает
соединение; `connection:disconnect()` отписывает). Входящий клиент сначала получает все существующие объекты. Объекты ушедшего игрока
удаляются, если только его определение не задаёт `despawnWithAuthority = false`. Полный сервер
отклоняет с `client.rejection == 'Server is full'`.

`Net.browse()` перечисляет серверы LAN, объявленные через `server:advertise`: записи содержат `name`,
`address`, `port`, `players`, `maxPlayers`, `game`. Вызывайте `refresh()` периодически, а `update()` —
каждый кадр.

## Тестирование с плохими сетями

```lua
local server = Net.Server.new(context, { simulate = { latency = 0.04, jitter = 0.01, loss = 0.05 } })
server:getConditions():set('poor') -- change it while running; every player's link follows
client:getConditions():cycle()     -- off -> good -> mobile -> poor -> terrible
```

`options.simulate` в `Server.new` или `Client.new` (таблица или имя пресета) детерминированно задерживает и отбрасывает
пакеты (виртуальные часы, `random` с зерном). `latency` и `jitter` — секунды,
добавляемые в каждом направлении, поэтому время кругового обхода растёт на удвоенную задержку; `loss` и `duplicate`
(0..1) применяются только к ненадёжным каналам, надёжные пакеты задерживаются, но никогда не теряются и не
переупорядочиваются. Сервер делит один объект `Net.Conditions` между всеми каналами своих игроков.
Пресеты: `off`, `good`, `mobile`, `poor`, `terrible`. Параметры запуска для любой игры, которая их читает
(`Net.Conditions.fromArguments(katsa.launchArguments)`): `--sim-preset <name>`, `--sim-latency <ms>`,
`--sim-jitter <ms>`, `--sim-loss <percent>`, `--sim-duplicate <percent>`.

`client:getPing()` и `player:getPing()` — круговые обходы на уровне приложения (`PING`/`PONG` через
канал), поэтому имитируемые условия в них видны; собственная цифра транспорта служит лишь запасным вариантом
до первого ответа. `validation/tests/katsa/netGame.lua` покрывает рукопожатие, предсказание,
интерполяцию, remotes, релевантность, авторитет клиента, вместимость и выход по настоящему UDP через loopback;
`v108_7/netConditions.lua` покрывает имитацию.

## Смена владельца сущности

`server:setAuthority(object, player)` передаёт сущность другому игроку (или никому через `nil`);
каждый клиент, который её знает, получает `AUTHORITY`, у него переворачивается флаг `local_` и
срабатывает `client.authorityChanged`. `server:getAuthority(object)` читает её. Машина использует это, когда
меняется водитель.

## Размещение и выделенные серверы

Сервер никогда не делит состояние с клиентом по ссылке. Хостящий игрок запускает сервер в том же
процессе (multiplayerCars: `ServerHost`, собственный `World3D` только с физикой) и подключается к нему
через loopback, как все остальные, поэтому хост и гости видят одно и то же, включая пинг.
Сетевая сцена держит клиента в корне сцены, а сервер — в папке `server/` со своими
`main.lua` и `scripts/`; код, нужный обеим сторонам, живёт в `scripts/shared/`. `conf.lua` называет
точку входа (`server = 'server.main'`), а `--server` загружает её вместо `main.lua`, без интерфейса. Ничто
в `server/` или `scripts/shared/` не может подключать клиентский код (виды, UI, ввод, `katsa.graphics`); это
проверяет тест. Тот же сервер работает без окна:

```
luajit tools/dev/katsa.lua ../katsa-engine-examples --scene multiplayerCars --server 7777 --name "My arena" --max-players 8
luajit tools/dev/katsa.lua ../katsa-engine-examples --scene multiplayerCars --server --sim-preset poor --no-bot
```

Игра хостящего игрока запускает тот же сервер как дочерний процесс (`katsa.process`, со своим
окном консоли) и подключается к нему с одноразовым токеном администратора; см. [multiplayerCars](multiplayerCars.md).
`--server` переключает рантайм в безголовый режим (`Runtime.headless`): видеодрайвер SDL `offscreen`
(X-сервер и дисплей не нужны), без отрисовки и презентации, цикл кадров идёт с темпом по ограничению частоты кадров
(по умолчанию 60). Процесс читает команды из stdin: `help`, `status`, `players`,
`kick <id> [reason]`, `say <text>`, `bots add|clear`, `cars clear`, `net [preset | latency jitter
loss duplicate]`, `quit`. Серверы можно запускать из скрипта и останавливать через Ctrl+C или `quit`.

## Сглаживание, статистика и валидация

- **Задержка и экстраполяция.** `Client` рисует удалённые сущности на `interpolationDelay` секунд позади
  новейшего снимка. Задержка адаптируется между примерно 1,25 периода снимка и значением опции по
  измеренному джиттеру прихода (быстро вверх, медленно вниз); `adaptiveDelay = false` фиксирует её. Когда
  новейший снимок старше отрисовываемого момента, последнее движение продолжается не дольше
  `maxExtrapolation` секунд (по умолчанию 0,06) вместо остановки, затем держится.
- **Статистика.** `client:getStats()` возвращает пинг, потери, снимки в секунду, возраст новейшего снимка,
  джиттер, задержку и число экстраполируемых сущностей (переиспользуемая таблица). Сцена показывает их в
  панели Stats, если задать `scene.netStats = function() return client:getStats() end`.
- **Валидация.** Определение с авторитетом клиента может добавить `validate(object, newState, elapsed,
  player)`. Верните `false, reason`, чтобы отбросить невозможный отчёт; `elapsed` — время с
  последнего принятого состояния. Сервер сохраняет старое состояние и вызывает `server.stateRejected(player,
  object, reason)`; игра решает, что делать (логировать, исправлять, кикать).

## Эталонная игра: multiplayerCars

`game/scenes/multiplayerCars` объединяет эти части: арена с авторитетным сервером и одной машиной
на игрока, до четырёх седоков на машину (водитель владеет сущностью; E переносит седока в ближайшую машину),
бот, патрулирующий и преследующий видимого игрока по маршруту A* (плагин `pathfinding`), вмятины кузова,
которые реплицируются (`nodes/vehicle`), нитро, пополняемое за рекламу с наградой (плагин `ads`, проверяется и
ограничивается по частоте сервером) и встроенный список серверов LAN. Управление: WASD/стрелки, Shift — нитро, E —
смена машины, N — посмотреть рекламу.

Параметры запуска: `--host [port]` запускает сервер и подключается к нему, `--connect address[:port]` подключается к существующему,
`--server [port]` запускает выделенный безголовый сервер, `--name Name` задаёт имя игрока, `--sim-*`
ухудшают соединение (см. выше); сцены читают их из `katsa.launchArguments`. Список Tab
показывает пинг каждого игрока и содержит кнопки переключения имитируемого пресета сети вашего собственного
соединения и, когда вы хостите, всего сервера.
Тесты: `validation/tests/katsa/carsGame.lua` (правила по UDP через loopback) и `--test-v108.4.cars`
(сцена на настоящем рендерере; `KATSA_CARS_SHOT=<dir>` сохраняет скриншоты).

## Кики, имена и ненадёжные remotes

```lua
-- Server: disconnect a player and tell them why. The client's `disconnected` signal receives the
-- text; the player may join again.
server:kick(player, 'Kicked by the host: spamming')

-- Names are unique among connected players, ignoring case. A duplicate is rejected with
-- 'The name "Ann" is already taken'. Disable with Net.Server.new(world, { uniqueNames = false }).

-- Best-effort remotes for streams (voice): no retransmission, may drop or reorder.
server:remote('voice'):unreliable():onServer(function(player, bytes)
    server:remote('voice'):fireOthers(player, player.id, bytes)
end)
client:remote('voice'):unreliable():onClient(function(speakerId, bytes) play(bytes) end)
client:remote('voice'):fireServer(bytes)
```

Обе стороны должны пометить remote как `unreliable()`; надёжные remotes (по умолчанию) упорядочены и
повторно передаются. О чате, голосе, запросах кика только для хоста
(`remote:onRequest`) и событиях консоли см. [multiplayerCars](multiplayerCars.md).

Репликация узлов (зеркалирование сервер → клиент в стиле Roblox): см. [репликацию](replication.md).
