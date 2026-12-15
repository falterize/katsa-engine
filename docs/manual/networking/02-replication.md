# Replication

Mirroring nodes: what the server creates, changes or deletes appears on every client.

**You will learn**

- marking nodes as replicated,
- `ReplicatedStorage` and `ServerStorage`,
- the rules and limits.

## Marking what replicates

The server owns the world; what a client does to its own world stays on that client (the Roblox model).

```lua
-- fragment
-- server
server:replicate(world)                         -- once, after the world exists
local round = world:create('Folder', { name = 'Round', replicated = true })
round:setAttribute('Timer', 30)                 -- attributes replicate with the node
pad.replicatedProperties = { 'position', 'color' }

-- client
client:replicate(clientWorld)
client.nodeCreated:connect(function(node) end)
```

- `replicated` is a flag on every node, off by default.
- `replicatedProperties` lists the properties that follow the server.
- `node:setAttribute(name, value)` replicates with the node: use attributes for timers, scores and states.
- A node's parent on the client is its nearest replicated ancestor, or the world root.

## Storage

`ReplicatedStorage` and `ServerStorage` are top-level nodes beside the `World3D` root. They are invisible: meshes, lights and particles inside are never drawn and a `Body3D` inside is an inert static template. Use them for templates and data, and bring one to life with `node:clone(props, parent)`.

- Everything in `ReplicatedStorage` replicates without a flag.
- `ServerStorage` exists only on the server and is never scanned: private nodes live there.
- A host is a normal client.

## Rules

- Server writes win: the next change of a property overwrites a client's local edit.
- Replicated values are plain: booleans, numbers, strings, vectors and tables of them. **Node references are not replicated.**
- A late joiner receives the full replicated tree, then incremental create, change and remove operations at each snapshot (reliable channel).
- The server scans replicated nodes every tick: keep replicated trees small.

## Entities and nodes

Use the **entity** model of [Server and client](01-server-and-client.md) for what moves fast and is predicted (players, cars); use **node replication** for everything else (rounds, coins, platforms, rosters). The `replicationLab` example does both: rounds with timers and coins as replicated nodes, avatars as predicted entities, maps as templates in `ServerStorage` cloned into the world each round.

**Next:** [Remotes and voice](03-remotes-and-voice.md).
