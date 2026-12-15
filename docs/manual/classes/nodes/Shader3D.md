# Shader3D

*Node class*

Applies a custom shader to the meshes under it in a shader layer.

<!-- generated:begin -->
Base chain: Folder → Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the shader is not applied. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| animated | boolean | false | — | — |  |  | Updates the shader every frame. |
| boundsMode | string | 'Conservative' | — | — | Conservative, Padding |  | How the render bounds of the shader are computed. |
| shaderLayer | string | 'Default3D' | — | — | Default2D, Default3D |  | Layer the shader is applied to. |
| shaderPath | string | '' | — | — |  |  | Path of the shader file. |
| uniforms | table | {…} | — | — |  |  | Values passed to the shader uniforms by name. |
| zIndex | number | 0 | — | — |  |  | Draw order among siblings; larger draws on top. |

## Own methods

- `initialize` — source/engine/nodes/render/shader3D.lua:15
- `mount` — source/engine/nodes/render/shader3D.lua:29
<!-- generated:end -->
