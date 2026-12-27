# Shader3D

*Node class*

Applies a custom shader to the meshes under it in a shader layer.

<!-- generated:begin -->
Base chain: Folder → Node

## Properties (12)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the shader is not applied. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| shaderPath | string | '' | — | — |  |  | Path of the shader file. |
| transparency | number | 0 | 0 | 1 |  |  | How much of what the shader is given shows through its result (0 = only the shader, 1 = as if it were not there: it does not run). |
| shaderLayer | string | 'Default3D' | — | — | Default2D, Default3D |  | Shader layer: priority and interactions with the other shaders and the engine systems (lighting, shadows, fog) on the same objects. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Layer group of the shader: it acts on the objects (in its scope) whose group, or an ancestor's, interacts with this one, as a camera sees. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Order among the shaders on the same node; larger runs later. |
| uniforms | table | {…} | — | — |  |  | Values passed to the shader uniforms by name. |
| animated | boolean | false | — | — |  |  | Updates the shader every frame. |
| boundsMode | string | 'Conservative' | — | — | Conservative, Padding |  | How the render bounds of the shader are computed. |

## Own methods

- `initialize` — source/engine/nodes/render/shader3D.lua:21
- `mount` — source/engine/nodes/render/shader3D.lua:28
<!-- generated:end -->
