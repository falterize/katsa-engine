# UI nodes and layout

Sources: `source/engine/ui/{init.lua,nodes/*,layout/*,drawing/*,input/*,style/*}`.

## Where UI lives

A screen UI is the scene's `World2D` (`World2D.content` is the root frame). UI nodes also exist in
`BillboardUI` / `SurfaceUI` (UI drawn on a 3D plane), `ViewportFrame`, Node2D worlds. The `UI`
object (`world2d` / `ui`) creates nodes: `ui:create('Label', props, parent)` (parent defaults to the
UI root). Convenience wrappers that only call `create`: `container` (Frame), `text` (Label), `image`
(ImageRect), `video` (VideoFrame), `slider`, `scroll` (ScrollFrame), `canvasGroup`. Not a wrapper:
`labelButton(settings, parent)` = a Label with the theme's button look plus a `Button2D` child
(connect `press`/`click` on the returned Label). Also: `set(node, values)`, `remove(node)`,
`UI.udim2(sx, ox, sy, oy)`, `layout()`, `hit(x, y)`, `pointer(node, phase, x, y, id)`,
`screenToWorld2D`, `worldToScreen2D`, `raycast`, `createPhysics`, `fontData`, `rasterFont`.

## Layout model (Roblox UDim2)

`position` and `size` are `{ scaleX, offsetX, scaleY, offsetY }`: `scale * parentSize + offset`
pixels. `anchorPoint = {ax, ay}` (0..1) is the point of the node that sits at `position`.
`relativeTo` / `positionRelativeTo` / `sizeRelativeTo`: `XY` (default: x scale uses parent width, y
scale parent height), `XX` (both scales use the parent width: a square from `{0.2,0,0.2,0}`), `YY` (both use
height). A negative resolved size collapses to 0 and sets `layoutStatus` to
"Collapsed: parent is smaller than authored padding"; otherwise `layoutStatus = 'Resolved'`
(read-only). `zIndex` orders siblings (higher draws on top and gets pointer first). `UINode` base
properties: `enabled` (false: the branch gets no input and stops time/modifiers), `layerGroup`
(visibility group matched against the viewing camera, default `Default`).
Layout is lazy: `ui:layout()` / `node:getAbsoluteSize()` / `getAbsolutePosition()` resolve it first;
`getPixelSize/Position/getScreenCenter` give window pixels.

## Frame (the drawn node)

`visible` (hides the branch and its input), `interactable` (false: no pointer in this branch, existing
captures cancelled), `backgroundColor` {r,g,b} 0..1 (default {0,0,0}), `backgroundTransparency` 0..1
(default 1 = invisible unless a `backgroundColor` was authored: then 0), `clip` (clip descendants to
this rectangle), `clipMode` `Inherit|Ignore` (a popup escapes ancestor clips but never a
ScrollFrame window). Removed names: `color`, `tint` (assert).
Modifiers (children of a UI node): `UICorner{ radius = {scale, offset} }` (default `{0, 12}`; relative to
the shorter side, clamped to half), `UIStroke{ target = 'Border'|'Text', color, thickness = {scale?, px},
transparency }`, gradients/materials through modifiers.

## Label (Frame + text)

`text`, `textKey` (localisation key: text follows the language), `fontSize` (effective default 22),
`font` (path, `shared://fonts/x`), `textColor` (default white), `textTransparency` (0..1),
`textScaled` (fit the box: size between `minTextSize` 8 and `maxTextSize` 72), `richText` (bounded markup:
`<b> <i> <u> <s> <br/> <font color="#RRGGBB" size="n">` and the entities `&lt; &gt; &amp; &quot; &apos;`;
mismatched tags raise an error; 64 KiB limit), `align` `Left|Center|Right|Justify` (default Center),
`verticalAlign` `Top|Center|Bottom` (default Center), `padding` (px, default 6). Text wraps inside the
rectangle minus padding.

## ImageRect, Slider, TextBox, CanvasGroup, ScrollFrame

- ImageRect: `image` path, `imageColor`, `imageTransparency`, `fitMode` `Stretch|Fit|Crop`, `pixelate`,
  `imageMode` `Decal|Texture|Tiles|Atlas|XML` (XML: `xml` manifest, `atlasFrame`), draws optional `text`.
- Slider: `min` 0, `max` 1 (must exceed min), `value` (clamped); `trackColor`, `fillColor`; signal
  `changed(value, slider)`; reacts to `press` and `move`.
- TextBox: `text`, `placeholderText`, `maxLength` (0 = unlimited), `multiline`, `readOnly`, plus the
  Label text properties; signals `textChanged(box, text)`, `focused(box)`, `focusLost(box)`,
  `submitted(box, text)`. Keyboard goes to the focused box first (`ui/widgets/textFocus.lua`).
- CanvasGroup: renders its subtree to one canvas: `transparency` (whole group), `groupColor`
  (tint, white = unchanged and free), `capture`.
- ScrollFrame: `scrollingDirection` `X|Y|XY`, `scrollingEnabled`, `canvasSize` (UDim2), `canvasPosition`,
  `automaticCanvasSize` `None|X|Y|XY`, read-only `absoluteCanvasSize` / `absoluteWindowSize`,
  `contentPadding`, `scrollX/scrollY`, `inertia`, `overscroll`, `bounceSpeed`, `dragWithMouse`
  (default false: touch always swipes, mouse only when true). See `docs/manual/user-interface/07-scrolling.md`.

## Pointer signals

See `input.md`: `press move release cancel enter leave hover click` with `(node, x, y, id)`.

## Findings

F-7: `UI:container/text/image/video/slider/scroll/canvasGroup` only call `create`; examples use
`container` 45x, `scroll` 29x, `slider` 9x next to `create`. Violates "one way to do a thing";
needs an owner decision (remove the wrappers and convert ~100 call sites, or keep as the documented
short forms).
