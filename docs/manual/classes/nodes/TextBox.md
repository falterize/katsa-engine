# TextBox

*Node class*

An editable text field with UTF-8 editing, selection, history and focus. The one node for strings and numbers typed by the player.

```lua
-- fragment
local box = ui:create('TextBox', { size = { 0, 200, 0, 32 }, text = '' }, ui.content)
```

<!-- generated:begin -->
Base chain: Label → Frame → UINode → Node

## Properties (37)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | {0, 0, 0, 0} | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| size | userdata | {0, 0, 0, 0} | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| anchorPoint | userdata | Vector2(0, 0) | 0 | 1 |  |  | Point of the node, in 0..1 of its own size, that `position` refers to. |
| relativeTo | nil | — | — | — | XY, XX, YY |  | Layout space the position and size are measured in. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `size`. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Draw order among siblings; larger draws on top. |
| layoutStatus | nil | — | — | — |  |  | Read-only layout diagnostics. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| interactable | boolean | true | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| backgroundColor | table | {0, 0, 0} | 0 | 1 |  |  | Background colour. |
| backgroundTransparency | number | 1 | 0 | 1 |  |  | Background transparency, 0 opaque to 1 invisible. |
| clip | nil | — | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| capture | nil | — | — | — |  |  | Take pointer input over this rectangle even without click handlers, so nothing under it receives it. |
| text | string | '' | — | — |  |  | Text shown. |
| textKey | nil | — | — | — |  |  | Localization key. When set, the text follows the current language (Localization.get():setLocale) and `text` is filled from the key. |
| font | nil | — | — | — |  |  | Font file (.ttf or .otf; the extension may be left out). Empty uses the engine font, and so does a file that is missing. |
| fontSize | number | 16 | 1 | 120 |  |  | Font size in pixels. |
| textColor | nil | — | 0 | 1 |  |  | Text colour. |
| textTransparency | nil | — | 0 | 1 |  |  | Text transparency, 0 opaque to 1 invisible. |
| textScaled | nil | — | — | — |  |  | Scale the text to fit the node. |
| richText | nil | — | — | — |  |  | Interpret markup in `text`. |
| minTextSize | nil | — | 1 | 200 |  |  | Smallest size when `textScaled` is on. |
| maxTextSize | nil | — | 1 | 200 |  |  | Largest size when `textScaled` is on. |
| align | nil | — | — | — | Left, Center, Right, Justify |  | Horizontal text alignment. |
| verticalAlign | nil | — | — | — | Top, Center, Bottom |  | Vertical text alignment. |
| padding | nil | — | — | — |  |  | Space between the node edge and its content. |
| textParams | nil | — | — | — |  |  | Values for the {name} placeholders of the translated textKey text. |
| placeholderText | string | '' | — | — |  |  | Text shown while the box is empty. |
| readOnly | boolean | false | — | — |  |  | Text can be selected and copied but not edited. |
| multiline | boolean | false | — | — |  |  | Allow several lines. |
| maxLength | number | 0 | 0 | — |  |  | Largest allowed length in world units. |

## Own methods

- `blur` — source/engine/ui/nodes/textBox.lua:78
- `changedText` — source/engine/ui/nodes/textBox.lua:39
- `drawSelf` — source/engine/ui/nodes/textBox.lua:186
- `focus` — source/engine/ui/nodes/textBox.lua:49
- `initialize` — source/engine/ui/nodes/textBox.lua:18
- `insertText` — source/engine/ui/nodes/textBox.lua:93
- `lines` — source/engine/ui/nodes/textBox.lua:123
- `pointer` — source/engine/ui/nodes/textBox.lua:137
- `sendKey` — source/engine/ui/nodes/textBox.lua:100
- `syncText` — source/engine/ui/nodes/textBox.lua:31
<!-- generated:end -->
