# Shader2D

*Node class*

A UI node drawn by your own fragment shader.

<!-- generated:begin -->
Base chain: UINode → Node

## Properties (2)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |

## Own methods

- `initialize` — source/engine/ui/nodes/shader2D.lua:25
<!-- generated:end -->
