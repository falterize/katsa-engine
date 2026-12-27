# Actor

*Node class*

A script that runs on a worker thread and talks to the main thread by messages, so heavy work does not stall the frame.

<!-- generated:begin -->
Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| script | string | '' | — | — |  |  | Lua file the worker threads run. It registers handlers with Actor.on(topic, fn). |
| workers | number | 1 | 1 | 64 |  |  | Worker threads running the script. Requests go to the least busy one. |
| autoStart | boolean | true | — | — |  |  | Start the workers when the node is created. |
| messagesPerFrame | number | 64 | 1 | 4096 |  |  | Largest number of results delivered per worker per frame. |
| args | nil | — | — | — |  |  | Plain table every worker gets as Actor.args. |
| modules | nil | — | — | — |  |  | Modules the worker script may require: module name = file path. They are read when the actor starts, so archives work. |

## Own methods

- `broadcast` — source/engine/nodes/core/actor.lua:155
- `getFallbackReason` — source/engine/nodes/core/actor.lua:132
- `getStats` — source/engine/nodes/core/actor.lua:165
- `initialize` — source/engine/nodes/core/actor.lua:39
- `isRunning` — source/engine/nodes/core/actor.lua:122
- `isThreaded` — source/engine/nodes/core/actor.lua:127
- `mount` — source/engine/nodes/core/actor.lua:47
- `on` — source/engine/nodes/core/actor.lua:141
- `request` — source/engine/nodes/core/actor.lua:160
- `send` — source/engine/nodes/core/actor.lua:150
- `start` — source/engine/nodes/core/actor.lua:67
- `stop` — source/engine/nodes/core/actor.lua:114
- `update` — source/engine/nodes/core/actor.lua:170
<!-- generated:end -->
