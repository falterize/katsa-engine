# NavAgent3D

*Node class*

Plans routes on a `NavMap3D` and advises the next position. It never moves anything itself. Needs the `pathfinding` plugin.

<!-- generated:begin -->
Base chain: Node

## Properties (19)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| action | string | '' | — | — |  |  | Action ahead on the route (jump, climb ...), empty otherwise. |
| actionCosts | string | '' | — | — |  |  | Cost of link actions, e.g. 'jump = 3, climb = off'. Defaults: jump 2, others 1; 'off' forbids. |
| areaCosts | string | '' | — | — |  |  | Cost of walking in areas, e.g. 'water = 50, mud = 3'. Empty = every area costs 1; 'off' forbids. |
| avoidance | boolean | true | — | — |  |  | Steer around other agents of the same map. |
| feetOffset | number | 0 | — | — |  |  | How far below the parent node the agent stands (half the body height for a centred body). |
| fitProblem | string | '' | — | — |  |  | What to change when the agent does not fit. |
| fits | boolean | true | — | — |  |  | False when the baked mesh is too tight for radius / height. |
| height | number | 1.5 | 0.1 | — |  |  | Body height, checked against the NavMap3D agentHeight. |
| navMap | nil | — | — | — |  |  | NavMap3D to walk on. Empty = the first baked NavMap3D of the world. |
| pathDesiredDistance | number | 0.5 | 0.05 | — |  |  | A route corner counts as reached this close. |
| pathMaxDistance | number | 3 | 0.1 | — |  |  | Farthest the body may stray from the route before a new route is planned. |
| radius | number | 0.5 | 0.05 | — |  |  | Body radius: space taken when avoiding others, checked against the baked clearance. |
| speed | number | 4 | 0 | — |  |  | Top walking speed the avoidance plans with, units per second. |
| state | string | 'idle' | — | — |  |  | idle, moving, arrived or failed. |
| targetDesiredDistance | number | 0.3 | 0 | — |  |  | The target counts as reached this close. |
| targetNode | nil | — | — | — |  |  | Node to walk to. The route is renewed when it moves. |

## Own methods

- `clearTarget` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:219
- `getActionTarget` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:262
- `getDistanceToTarget` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:305
- `getNextAction` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:251
- `getNextLink` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:257
- `getNextPathPosition` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:242
- `getPath` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:270
- `getVelocity` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:288
- `getWorldPosition` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:147
- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `isMoving` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:301
- `isNavigationFinished` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:293
- `isTargetReached` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:297
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:334
- `setActionCost` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:234
- `setAreaCost` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:227
- `setPosition` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:160
- `setTarget` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:212
- `update` — source/plugins/world/pathfinding/nodes/navAgent3D.lua:334
<!-- generated:end -->
