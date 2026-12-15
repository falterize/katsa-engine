# ImGuiLayer

*Node class*

Opens Dear ImGui windows drawn by a function you connect to its `gui` signal. Needs the `imgui` plugin.

<!-- generated:begin -->
Base chain: Node

## Properties (7)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| scale | number | 1 | 0.5 | 3 |  |  | Size of text and widgets (1 = normal; 2 for high-density screens). |
| showDemo | boolean | false | — | — |  |  | Open the Dear ImGui demo window: every widget with its code in the ImGui sources. |
| theme | string | 'Dark' | — | — | Dark, Light, Classic |  | Colour set of every ImGui window in this scene. |

## Own methods

- `apply` — source/plugins/tools/imgui/nodes/imGuiLayer.lua:44
- `draw` — source/plugins/tools/imgui/nodes/imGuiLayer.lua:59
- `initialize` — source/engine/nodes/core/specialNode.lua:50
<!-- generated:end -->
