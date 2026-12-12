# TextBox

Base chain: Label → Frame → UINode → Node

## Properties (34)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| interactable | boolean | true | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| position | userdata | userdata: 0x7feb5cacc3f0 | — | — |  |  | NO HINT |
| size | userdata | userdata: 0x7feb5cc4a518 | — | — |  |  | NO HINT |
| anchorPoint | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| relativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| zIndex | number | 0 | — | — |  |  | NO HINT |
| backgroundColor | table | {0, 0, 0} | — | — |  |  | NO HINT |
| backgroundTransparency | number | 1 | — | — |  |  | NO HINT |
| clip | nil | — | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| layoutStatus | nil | — | — | — |  |  | NO HINT |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| text | string | '' | — | — |  |  | NO HINT |
| textKey | nil | — | — | — |  |  | Localization key. When set, the text follows the current language (Localization.get():setLocale) and `text` is filled from the key. |
| fontSize | number | 16 | — | — |  |  | NO HINT |
| textColor | nil | — | — | — |  |  | NO HINT |
| textTransparency | nil | — | — | — |  |  | NO HINT |
| textScaled | nil | — | — | — |  |  | NO HINT |
| richText | nil | — | — | — |  |  | NO HINT |
| minTextSize | nil | — | — | — |  |  | NO HINT |
| maxTextSize | nil | — | — | — |  |  | NO HINT |
| align | nil | — | — | — | Left, Center, Right, Justify |  | NO HINT |
| verticalAlign | nil | — | — | — | Top, Center, Bottom |  | NO HINT |
| padding | nil | — | — | — |  |  | NO HINT |
| maxLength | number | 0 | 0 | — |  |  | NO HINT |
| multiline | boolean | false | — | — |  |  | NO HINT |
| placeholderText | string | '' | — | — |  |  | NO HINT |
| readOnly | boolean | false | — | — |  |  | NO HINT |

## Own methods

- `blur` — source/engine/ui/nodes/textBox.lua:74
- `changedText` — source/engine/ui/nodes/textBox.lua:34
- `drawSelf` — source/engine/ui/nodes/textBox.lua:182
- `focus` — source/engine/ui/nodes/textBox.lua:46
- `initialize` — source/engine/ui/nodes/textBox.lua:15
- `insertText` — source/engine/ui/nodes/textBox.lua:91
- `lines` — source/engine/ui/nodes/textBox.lua:121
- `pointer` — source/engine/ui/nodes/textBox.lua:134
- `sendKey` — source/engine/ui/nodes/textBox.lua:96
- `syncText` — source/engine/ui/nodes/textBox.lua:27
