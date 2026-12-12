# UIStyler

Base chain: Node

## Properties (5)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| stylesFolder | string | '' | — | — |  |  | Folder of style files (scene://styles). A file returns { selector = { property = value } }. |
| theme | string | 'dark' | — | — | dark, light |  | Token set the style rules read through $name values. Changing it restyles the UI. |

## Own methods

- `bind` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:34
- `getStyler` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:54
- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `scriptUpdate` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:85
- `setTheme` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:49
- `update` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:85
