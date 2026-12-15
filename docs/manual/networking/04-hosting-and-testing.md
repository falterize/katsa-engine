# Hosting and testing

LAN lists, dedicated servers, bad networks and the numbers to watch.

**You will learn**

- LAN discovery and hosting,
- a headless dedicated server,
- simulating latency and loss,
- statistics.

## LAN servers

```lua
-- fragment
server:advertise({ name = 'My room', game = 'Cars' })     -- on the server

local browser = Net.browse()                              -- on the client
browser:refresh()                                         -- periodically
local servers = browser:update()                          -- { name, address, port, players, maxPlayers, game }
```

Discovery works on a local network. Internet matchmaking needs a separate service.

## Hosting and dedicated servers

A server never shares state with a client by reference. A hosting player runs a server in the same process or as a child process and joins it over the loopback like everybody else, so host and guests see the same thing, ping included. A networked scene keeps its client at the scene root and its server in a `server/` folder with its own `main.lua`; code both need lives in `scripts/shared/`. `conf.lua` names the entry (`server = 'server.main'`); `--server` loads it instead of `main.lua`, headless. Nothing in `server/` or `scripts/shared/` may require client code (views, UI, input, `katsa.graphics`); a test checks it.

```text
luajit tools/dev/katsa.lua ../katsa-engine-examples --scene multiplayerCars --server 7777 --name "My arena" --max-players 8
```

`--server` switches to headless mode: no window or X server is needed, nothing is drawn, the loop is paced at the frame limit. The process reads commands from standard input: `help`, `status`, `players`, `kick <id> [reason]`, `say <text>`, `net [preset | latency jitter loss duplicate]` and `quit`.

Launch options a networked game reads from `katsa.launchArguments`: `--host [port]` starts a server and joins it, `--connect address[:port]` joins one, `--name Name` sets the player name.

## Bad networks

Test the game under loss before players do:

```lua
-- fragment
local server = Net.Server.new(world, { simulate = { latency = 0.04, jitter = 0.01, loss = 0.05 } })
server:getConditions():set('poor')      -- change while running; every player's link follows
client:getConditions():cycle()          -- off, good, mobile, poor, terrible
```

`latency` and `jitter` are seconds added in each direction (the round trip grows by twice the latency); `loss` and `duplicate` are fractions on the unreliable channels only: reliable packets are delayed but never lost. Presets: `off`, `good`, `mobile`, `poor`, `terrible`. Any game can read `--sim-preset <name>`, `--sim-latency <ms>`, `--sim-jitter <ms>`, `--sim-loss <percent>` and `--sim-duplicate <percent>` through `Net.Conditions.fromArguments(katsa.launchArguments)`.

## Smoothing and statistics

The client draws remote objects `interpolationDelay` behind the newest snapshot; the delay adapts to the measured jitter (`adaptiveDelay = false` fixes it), and when a snapshot is late the last movement continues for at most `maxExtrapolation` seconds (0.06) and then holds. `client:getStats()` returns ping, loss, snapshots per second, newest snapshot age, jitter, delay and the number of extrapolated objects. Show them in the Stats panel with `scene.netStats = function() return client:getStats() end`. `client:getPing()` and `player:getPing()` are application-level round trips, so simulated conditions show up in them.

!!! tip
    The reference game for all of this is `multiplayerCars`: a server-authoritative arena with cars, bots, chat, voice, kick and a LAN list. Read its `server/` folder first.

**Next:** [Plugins](../plugins-and-tools/01-plugins.md).
