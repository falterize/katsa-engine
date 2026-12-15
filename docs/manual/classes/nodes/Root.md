# Root

*Node class*

The invisible top of a scene tree. Scenes hang their nodes under it; you do not create it yourself.

<!-- generated:begin -->
Base chain: Node

## Properties (2)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |

## Own methods
<!-- generated:end -->
