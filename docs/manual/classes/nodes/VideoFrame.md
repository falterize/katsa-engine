# VideoFrame

*Node class*

A frame that plays a video file.

<!-- generated:begin -->
Base chain: Frame → UINode → Node

## Properties (33)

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
| source | string | '' | — | — |  |  | Video file: Ogg Theora .ogv plays everywhere; MP4, MOV, MKV, WebM, AVI and other formats need a video decoder plugin. Paths like image paths: scene://clip.webm or shared://. |
| sound | nil | — | — | — |  |  | Sound node played with the video. |
| playing | boolean | false | — | — |  |  | Plays when true; turns false by itself when a non-looping video ends. Playback also holds still while the node is not drawn. |
| looped | boolean | false | — | — |  |  | Start again from the first frame at the end. |
| volume | number | 1 | 0 | 1 |  |  | Sound volume, 0 to 1. |
| playbackSpeed | number | 1 | 0.1 | 4 |  |  | Playback speed multiplier, 1 is normal. |
| time | number | 0 | — | — |  |  | Playback position in seconds. Writing it seeks. |
| duration | number | 0 | — | — |  |  | Length of the video in seconds (0 until it is opened). |
| status | string | 'Empty' | — | — |  |  | Loading, ready, playing, paused, finished, or the error message. |
| fitMode | string | 'Fit' | — | — | Fit, Crop, Stretch |  | Fit keeps the whole picture inside the node, Crop fills it and cuts the overflow, Stretch ignores the aspect ratio. |
| pixelate | boolean | false | — | — |  |  | Draw with nearest-neighbour sampling instead of smoothing. |
| imageColor | nil | — | 0 | 1 |  |  | Tint multiplied with the image. |
| imageTransparency | nil | — | 0 | 1 |  |  | Transparency of the image. |
| maxResolution | number | 0 | 0 | 4320 |  |  | Decode at most this many pixels of height (0 = native). Lowers the cost of 4K files on weak devices. |

## Own methods

- `drawSelf` — source/engine/ui/nodes/videoFrame.lua:356
- `initialize` — source/engine/ui/nodes/videoFrame.lua:81
- `pause` — source/engine/ui/nodes/videoFrame.lua:107
- `play` — source/engine/ui/nodes/videoFrame.lua:102
- `stop` — source/engine/ui/nodes/videoFrame.lua:112
- `tickVideo` — source/engine/ui/nodes/videoFrame.lua:290
<!-- generated:end -->
