# Shader2D

Base chain: UINode → Node

## Properties (23)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| interactable | nil | — | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| position | userdata | userdata: 0x7feb5ce16f08 | — | — |  |  | NO HINT |
| size | userdata | userdata: 0x7feb5ce16e40 | — | — |  |  | NO HINT |
| anchorPoint | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| relativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| zIndex | number | 0 | — | — |  |  | NO HINT |
| backgroundColor | nil | — | — | — |  |  | NO HINT |
| backgroundTransparency | nil | — | — | — |  |  | NO HINT |
| clip | nil | — | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| layoutStatus | nil | — | — | — |  |  | NO HINT |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| shaderLayer | string | 'Default2D' | — | — | Default2D, Default3D |  | NO HINT |
| shaderPath | string | '' | — | — |  |  | NO HINT |
| shaderTransparency | number | 0 | 0 | 1 |  |  | NO HINT |
| uniforms | table | {…} | — | — |  |  | NO HINT |
| viewLayers | string | '' | — | — |  |  | Layer groups of the 3D scene this shader sees through hint_layer_texture and hint_layer_depth_texture, separated by commas (empty: it sees no layer pass). |

## Own methods

- `initialize` — source/engine/ui/nodes/shader2D.lua:15
