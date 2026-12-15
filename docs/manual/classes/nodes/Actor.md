# Actor

*Node class*

A script that runs on a worker thread and talks to the main thread by messages, so heavy work does not stall the frame.

<!-- generated:begin -->
Base chain: Node

## Properties (8)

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

## Own methods

- `broadcast` — source/engine/nodes/core/actor.lua:155
- `getFallbackReason` — source/engine/nodes/core/actor.lua:135
- `getStats` — source/engine/nodes/core/actor.lua:165
- `initialize` — source/engine/nodes/core/actor.lua:44
- `isRunning` — source/engine/nodes/core/actor.lua:125
- `isThreaded` — source/engine/nodes/core/actor.lua:130
- `mount` — source/engine/nodes/core/actor.lua:52
- `on` — source/engine/nodes/core/actor.lua:144
- `request` — source/engine/nodes/core/actor.lua:160
- `send` — source/engine/nodes/core/actor.lua:151
- `start` — source/engine/nodes/core/actor.lua:72
- `stop` — source/engine/nodes/core/actor.lua:118
- `update` — source/engine/nodes/core/actor.lua:169
<!-- generated:end -->
