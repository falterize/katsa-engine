# katsa.net: транспорт

UDP-сеть поверх ENet, собираемая как `katsa_net` (см. [сборку](building.md)). Библиотека загружается только при
первом использовании `katsa.net`, поэтому играм без сети она не нужна.

```lua
-- Server: open a port. Several hosts on different ports can run in one process.
local host = katsa.net.listen({ port = 7777, maxPeers = 16 })

-- Client
local client = katsa.net.connect({ address = '127.0.0.1', port = 7777, timeout = 5 })

-- Every frame
for event in host:poll() do
    if event.type == 'connect' then
        event.peer:send('welcome', 1)
    elseif event.type == 'receive' then
        print(event.peer.id, event.channel, event.data)
    elseif event.type == 'disconnect' then
        print('left', event.peer.id, event.reason)
    end
end
```

| Канал | Доставка |
| --- | --- |
| 1 | надёжная, упорядоченная (события, spawn/despawn, чат) |
| 2 | ненадёжная, последовательная (снимки состояния: устаревшие пакеты отбрасываются) |
| 3 | ненадёжная, непоследовательная (эффекты «отправил и забыл») |

`host:poll(seconds)` может ждать первого события. Полезная нагрузка — строки Lua; нагрузки больше одного MTU
фрагментируются автоматически. `peer:getPing()` (мс), `peer:getLoss()` (0..1), `peer:getAddress()`,
`peer:disconnect(reason)`, `host:close()`.

## Обнаружение в локальной сети

```lua
local announcer = katsa.net.lan.announce({ port = 7776, info = 'Room|7777' }) -- server
announcer:update()                                                            -- every frame

local browser = katsa.net.lan.browse({ port = 7776 })                         -- client
browser:refresh()                      -- broadcast a query
local servers = browser:update()       -- { address, port, info, seen }, entries expire after 5 s
```

`info` — непрозрачная строка, выбираемая игрой (слой движка хранит имя, игровой порт, число игроков).
Обнаружение работает в локальной сети; интернет-матчмейкингу нужен отдельный сервис.
