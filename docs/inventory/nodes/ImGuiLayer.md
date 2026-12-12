# ImGuiLayer

Base chain: Node

## Properties (7)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| scale | number | 1 | 0.5 | 3 |  |  | Size of text and widgets (1 = normal; 2 for high-density screens). |
| showDemo | boolean | false | — | — |  |  | Open the Dear ImGui demo window: every widget with its code in the ImGui sources. |
| theme | string | 'Dark' | — | — | Dark, Light, Classic |  | Colour set of every ImGui window in this scene. |

## Own methods

- `apply` — source/plugins/tools/imgui/nodes/imGuiLayer.lua:44
- `draw` — source/plugins/tools/imgui/nodes/imGuiLayer.lua:59
- `initialize` — source/engine/nodes/core/specialNode.lua:50
