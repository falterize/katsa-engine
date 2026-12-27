# Shader2D

*Node class*

A UI node drawn by your own fragment shader.

<!-- generated:begin -->
Base chain: UINode → Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the effect is not applied. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| shaderPath | string | '' | — | — |  |  | Path of the shader file. |
| transparency | number | 0 | 0 | 1 |  |  | How much of what the shader is given shows through its result (0 = only the shader, 1 = as if it were not there: it does not run). |
| shaderLayer | string | 'Default2D' | — | — | Default2D, Default3D |  | Shader layer: priority and interactions (and whether the 3D render is processed too). |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Layer group of the effect: interface nodes and (for an effect on the World2D that reaches the 3D render) 3D objects whose group does not interact with it keep their unprocessed pixels. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Order among the effects on the same parent; larger runs later. |
| uniforms | table | {…} | — | — |  |  | Values passed to the shader uniforms by name. |
| viewLayers | string | '' | — | — |  |  | Layer groups of the 3D scene this shader sees through hint_layer_texture and hint_layer_depth_texture, separated by commas (empty: it sees no layer pass). |

## Own methods

- `initialize` — source/engine/ui/nodes/shader2D.lua:18
<!-- generated:end -->
