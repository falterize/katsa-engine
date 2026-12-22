# Window

*Node class*

An operating-system window that shows a view of the world; add more windows for tools or a second screen.

<!-- generated:begin -->
Base chain: Node

## Properties (31)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  | function | Off freezes the window: its scene is not updated or drawn and gets no input, the window keeps its last frame. Use visible to hide it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| alwaysOnTop | boolean | false | — | — |  |  | Keep the window above the others. |
| borderless | boolean | false | — | — |  |  | Hide the title bar and the frame. |
| centered | boolean | true | — | — |  |  | Place the window in the middle of its display; off uses x and y. |
| clearColor | table | {0.03, 0.04, 0.06, 1} | — | — |  | function | Background of a scene-less window, r g b a in 0..1. |
| console | boolean | false | — | — |  | function | Open a system console for this window (see console = true in conf.lua). |
| contentFactor | number | 1 | 0.1 | 16 |  |  | Zooms the content: the game sees a size divided by it (Disabled mode: one unit is this many pixels). |
| contentHeight | number | 0 | 0 | — |  |  | Base height of the game (see contentWidth). |
| contentMode | string | 'Disabled' | — | — | Disabled, CanvasItems, Viewport |  | Disabled: no stretching; CanvasItems: the base size is stretched and drawn at the window resolution (sharp); Viewport: the game is drawn at the base size and that picture is scaled (pixel art). |
| contentWidth | number | 0 | 0 | — |  |  | Base width of the game in its own units (0 = none): the game is laid out and drawn at this size and scaled into the window, like Godot content_scale_size. |
| display | number | 1 | 1 | — |  |  | Display the window opens on (1 = first). |
| focused | boolean | false | — | — |  |  | Whether the window has keyboard focus. |
| fps | number | 60 | 1 | 1000 |  | function | Most frames per second this window draws (it has no vertical sync of its own). |
| fullscreen | boolean | false | — | — |  |  | Desktop fullscreen for this window. |
| height | number | 480 | 1 | — |  |  | Client height in window units. |
| minHeight | number | 0 | 0 | — |  |  | Smallest height the player can resize to (0 = none). |
| minWidth | number | 0 | 0 | — |  |  | Smallest width the player can resize to (0 = none). |
| modal | boolean | false | — | — |  | function | While open, blocks the input of the parent window. |
| opacity | number | 1 | 0 | 1 |  |  | Whole-window opacity. |
| open | boolean | true | — | — |  | function | The window exists while this is on; turn it off to close it. Closing the window with its title bar turns it off. |
| parentWindow | nil | — | — | — |  | function | Window that owns this one: it stays above it and closes with it. Empty = the main window. |
| quitOnClose | boolean | false | — | — |  |  | Closing this window ends the program (on by default for the main window; with it off, closing the main window only hides it). |
| resizable | boolean | true | — | — |  |  | The player can drag the edges. |
| scene | string | '' | — | — |  | function | Scene id, folder or package to run in the window. Empty = the node draws it (draw signal). |
| title | string | 'Window' | — | — |  |  | Text in the title bar and the taskbar. |
| uiScale | number | 1 | 0.25 | 8 |  | function | Extra scale of the UI inside this window, on top of the display scale (which each window takes from the display it is on). |
| width | number | 640 | 1 | — |  |  | Client width in window units. Follows the window when the player resizes it. |
| windowId | string | '' | — | — |  |  | Id for katsa.window.get(id) and messages. Empty = the node name. |

## Own methods

- `getHost` — source/engine/nodes/core/windowNode.lua:115
- `getWindow` — source/engine/nodes/core/windowNode.lua:109
- `initialize` — source/engine/nodes/core/windowNode.lua:80
- `mount` — source/engine/nodes/core/windowNode.lua:90
- `syncView` — source/engine/nodes/core/windowNode.lua:364
- `update` — source/engine/nodes/core/windowNode.lua:422
- `view` — source/engine/nodes/core/windowNode.lua:349
<!-- generated:end -->
