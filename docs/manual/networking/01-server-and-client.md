# Server and client

An authoritative server, clients that predict, and objects that appear on every screen.

**You will learn**

- the model: authority, prediction and interpolation,
- how to define a replicated object,
- starting a server and a client.

## The model

`source/engine/net` runs an **authoritative server** and **predicting clients** over `katsa.net` (UDP, ENet). The server owns the game state; clients send input and mirror what the server replicates. Everything is plain Lua tables, so any node type works.

| Piece | Behaviour |
| --- | --- |
| Tick | the server simulates at a fixed `tickRate` (60 Hz) and sends snapshots at `snapshotRate` (20 Hz) |
| Authority | `spawn(kind, args, player)`: that player's input drives the object through `simulate`; without a player the server owns it |
| Prediction | the owning client runs `simulate` at once with its own input and remembers the inputs the server has not acknowledged |
| Reconciliation | every snapshot says which input the server applied last; the client takes the server state and replays the rest |
| Interpolation | other objects are shown 100 ms in the past and blended between snapshots |
| Loss | snapshots are unreliable but repeat changed state, and everything once a second; inputs are sent three times |

The channels are: 1 reliable and ordered (spawn, despawn, chat), 2 unreliable and sequenced (snapshots), 3 unreliable and unsequenced (fire-and-forget effects).

## Define an object

One definition per kind, shared by server and client (put it in `scripts/shared/`):

```lua
-- fragment
local function avatar(world)
    return {
        fields = { 'position:vec2', 'angle:angle' },                 -- replicated state, "name:type"
        create = function(context, args, netId) return world:create('Body2D', args) end,
        destroy = function(object) object:destroy() end,
        simulate = function(object, input, dt) move(object, input, dt) end,   -- input-driven step
    }
end
```

Field types: `f32`, `f64`, `u8`, `u16`, `i32`, `bool`, `string`, `angle` (degrees, 16 bit), `vec2` and `vec3`. `simulate` must give the same result on both sides: use the same function.

## Start

```lua
-- fragment
local Net = require('source.engine.net')

-- server
local server = Net.Server.new(world, { port = 7777, tickRate = 60, snapshotRate = 20 })
server:define('Avatar', avatar(world))
server.playerAdded:connect(function(player)
    server:spawn('Avatar', { x = 100, y = 100 }, player)       -- player = authority
end)
server:start()
server:advertise({ name = 'My room', game = 'Cars' })          -- LAN list, optional
-- every frame: server:update(dt)

-- client
local client = Net.Client.new(world, { address = '127.0.0.1', port = 7777, name = 'Ann' })
client:define('Avatar', avatar(world))
client.inputProvider = function() return { x = axisX(), y = axisY() } end
client:connect()
-- every frame: client:update(dt)
```

The signals: `server.playerAdded` and `playerRemoved`; `client.connected`, `disconnected`, `playerJoined`, `playerLeft`, `entitySpawned`, `entityRemoved`. A joining client first receives every existing object; the objects of a player who leaves are despawned unless their definition sets `despawnWithAuthority = false`. A full server rejects with `client.rejection == 'Server is full'`. Names are unique ignoring case (`uniqueNames = false` turns it off).

## Authority and relevance

- `clientAuthoritative = true` lets the owner send the state, for cosmetic objects. The server accepts it only from that player, and a definition may add `validate(object, newState, elapsed, player)` that returns `false, reason` to drop an impossible report (`server.stateRejected` fires).
- `server:setAuthority(object, player)` hands an object to another player, or to nobody: a car does it when the driver changes.
- `relevant(player, object)` limits who receives an object; it is evaluated at every snapshot: interest management for big worlds.

!!! info "Real hardware"
    The network tests run over loopback UDP in the sandbox. Real latency, Wi-Fi and mobile data behave differently: test with the simulated conditions ([Hosting and testing](04-hosting-and-testing.md)) and on real devices.

**Next:** [Replication](02-replication.md).
