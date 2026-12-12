# Shader3D

Base chain: Folder → Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| animated | boolean | false | — | — |  |  | NO HINT |
| boundsMode | string | 'Conservative' | — | — | Conservative, Padding |  | NO HINT |
| shaderLayer | string | 'Default3D' | — | — | Default2D, Default3D |  | NO HINT |
| shaderPath | string | '' | — | — |  |  | NO HINT |
| uniforms | table | {…} | — | — |  |  | NO HINT |
| zIndex | number | 0 | — | — |  |  | NO HINT |

## Own methods

- `initialize` — source/engine/nodes/render/shader3D.lua:15
- `mount` — source/engine/nodes/render/shader3D.lua:29
