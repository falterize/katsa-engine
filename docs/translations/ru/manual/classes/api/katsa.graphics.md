# katsa.graphics

*Модуль API*

Низкоуровневая отрисовка: изображения, холсты, шейдеры и состояние рендера.

<!-- generated:begin -->
Low-level API `katsa.graphics`.

## `captureScreenshot`

Source: source/katsa/graphics/gl/frame.lua:272

    function G.captureScreenshot(target)

Schedules a screenshot of the next presented frame. target is a file name to save a PNG to or a
function that receives the image data.

## `circle`

Source: source/katsa/graphics/draw/primitives.lua:191

    function G.circle(mode, x, y, radius, segments)

Draws a circle: mode 'fill' or 'line', centre x, y, radius, and the number of polygon segments
(default grows with the radius).

## `clear`

Source: source/katsa/graphics/draw/clear.lua:19

    function G.clear(...)

Clears the screen or the active canvas. With no arguments it uses the background colour;
otherwise pass r, g, b, a (0..1) or one colour table per canvas, and false to keep a canvas
untouched.

## `draw`

Source: source/katsa/graphics/draw/draw.lua:52

    function G.draw(drawable, ...)

Draws an image, canvas, mesh, text or sprite batch at x, y with optional rotation, scale, origin
and shear: draw(drawable, x, y, r, sx, sy, ox, oy, kx, ky). An image may be preceded by a quad:
draw(image, quad, x, y, ...).

## `drawInstanced`

Source: source/katsa/graphics/draw/draw.lua:73

    function G.drawInstanced(mesh, count, ...)

Draws a mesh count times in one call. The instances read their per-instance attributes from the
mesh; the transform arguments follow as in draw.

## `drawToWindow`

Source: source/katsa/graphics/gl/frame.lua:489

    function G.drawToWindow(record, fn)

Renders `fn` into the window and presents it. The main window and its graphics state are
restored afterwards, so this can run from update or draw.

## `flushBatch`

Source: source/katsa/graphics/draw/batch.lua:176

    function G.flushBatch()

Sends the sprites and shapes queued so far to the GPU now. Drawing flushes by itself; call it
only before touching the GL state directly.

## `getBackgroundColor`

Source: source/katsa/graphics/draw/color.lua:40

    function G.getBackgroundColor()

Returns the colour that clear uses, as r, g, b, a in 0..1.

## `getBlendMode`

Source: source/katsa/graphics/draw/color.lua:92

    function G.getBlendMode()

Returns the blend mode ('alpha', 'add', 'multiply' ...) and its alpha mode ('alphamultiply' or
'premultiplied').

## `getCanvas`

Source: source/katsa/graphics/objects/canvas.lua:301

    function G.getCanvas()

Returns the canvases that are drawn to now, or nothing when drawing goes to the screen.

## `getCanvasFormats`

Source: source/katsa/graphics/objects/canvas.lua:338

    function G.getCanvasFormats(readable)

Returns a table { formatName = supported } of canvas formats; readable asks about formats a
shader can sample.

## `getColor`

Source: source/katsa/graphics/draw/color.lua:28

    function G.getColor()

Returns the current drawing colour as r, g, b, a in 0..1.

## `getColorMask`

Source: source/katsa/graphics/draw/color.lua:120

    function G.getColorMask()

Returns which colour channels drawing writes: r, g, b, a booleans.

## `getDPIScale`

Source: source/katsa/graphics/gl/frame.lua:220

    function G.getDPIScale()

Returns the number of drawable pixels per logical unit of the window (see
katsa.window.getDPIScale).

## `getDefaultFilter`

Source: source/katsa/graphics/gl/renderState.lua:362

    function G.getDefaultFilter()

Returns the filter new images start with: minification, magnification and anisotropy.

## `getDepthMode`

Source: source/katsa/graphics/gl/renderState.lua:236

    function G.getDepthMode()

Returns the depth comparison ('less', 'lequal' ...) and whether depth is written.

## `getDimensions`

Source: source/katsa/graphics/gl/frame.lua:195

    function G.getDimensions()

Returns width, height of the active canvas, or of the window, in logical units.

## `getFont`

Source: source/katsa/graphics/draw/text.lua:28

    function G.getFont()

Returns the font used by print and printf (a 12 pixel default font when none was set).

## `getFrontFaceWinding`

Source: source/katsa/graphics/gl/renderState.lua:289

    function G.getFrontFaceWinding()

Returns which vertex order counts as the front of a triangle: 'cw' or 'ccw'.

## `getHeight`

Source: source/katsa/graphics/gl/frame.lua:189

    function G.getHeight()

Returns the height of the active canvas or window in logical units.

## `getLineJoin`

Source: source/katsa/graphics/gl/renderState.lua:330

    function G.getLineJoin()

Returns the join style of thick lines: 'miter', 'bevel' or 'none'.

## `getLineStyle`

Source: source/katsa/graphics/gl/renderState.lua:340

    function G.getLineStyle()

Returns the line style: 'smooth' or 'rough'.

## `getLineWidth`

Source: source/katsa/graphics/gl/renderState.lua:320

    function G.getLineWidth()

Returns the line width in pixels.

## `getMeshCullMode`

Source: source/katsa/graphics/gl/renderState.lua:273

    function G.getMeshCullMode()

Returns the triangle culling of meshes: 'none', 'back' or 'front'.

## `getPixelDimensions`

Source: source/katsa/graphics/gl/frame.lua:214

    function G.getPixelDimensions()

Returns width, height of the active canvas or window in pixels.

## `getPixelHeight`

Source: source/katsa/graphics/gl/frame.lua:209

    function G.getPixelHeight()

Returns the height of the active canvas or window in pixels.

## `getPixelWidth`

Source: source/katsa/graphics/gl/frame.lua:204

    function G.getPixelWidth()

Returns the width of the active canvas or window in pixels.

## `getPointSize`

Source: source/katsa/graphics/gl/renderState.lua:350

    function G.getPointSize()

Returns the size of points drawn with points, in pixels.

## `getRendererInfo`

Source: source/katsa/graphics/gl/frame.lua:235

    function G.getRendererInfo()

Returns the graphics driver strings: name, version, vendor, device.

## `getRootCanvas`

Source: source/katsa/graphics/gl/frame.lua:125

    function G.getRootCanvas()

The viewport is normally re-applied after a present, so a window that changed size between two
frames (fullscreen, maximise) would draw its next frame into the old rectangle, and a scene that
reuses its last frame would keep that crop. Called when the window reports a new size.
The canvas the aimed window draws into while its content is scaled (nil otherwise). Useful for
reading the picture back or post-processing it before it is presented.

## `getScissor`

Source: source/katsa/graphics/gl/renderState.lua:84

    function G.getScissor()

Returns x, y, width, height of the scissor rectangle, or nothing when drawing is not clipped.

## `getShader`

Source: source/katsa/graphics/shader/shaderApi.lua:20

    function G.getShader()

Returns the shader drawing uses now, or nil for the default shader.

## `getStats`

Source: source/katsa/graphics/gl/frame.lua:257

    function G.getStats(into)

Returns a table of frame statistics (drawcalls, drawcallsbatched, canvasswitches, shaderswitches,
texturememory, gpumilliseconds ...); pass a table to fill instead of allocating one.

## `getStencilTest`

Source: source/katsa/graphics/gl/renderState.lua:162

    function G.getStencilTest()

Returns the stencil comparison and reference value, or 'always', 0 when the test is off.

## `getSystemLimits`

Source: source/katsa/graphics/gl/frame.lua:241

    function G.getSystemLimits()

Returns a table with the limits of the GPU (texturesize, multicanvas, canvasmsaa ...).

## `getWidth`

Source: source/katsa/graphics/gl/frame.lua:184

    function G.getWidth()

The size the game sees: the content size when the window's content is scaled.

## `intersectScissor`

Source: source/katsa/graphics/gl/renderState.lua:93

    function G.intersectScissor(x, y, w, h)

Shrinks the scissor rectangle to its overlap with x, y, w, h (logical pixels); without a scissor
it just sets this rectangle.

## `inverseTransformPoint`

Source: source/katsa/graphics/draw/transform.lua:53

    function G.inverseTransformPoint(x, y)

Converts a point from screen space to the space of the current transform (the inverse of
transformPoint).

## `isActive`

Source: source/katsa/graphics/gl/frame.lua:225

    function G.isActive()

Returns true while the graphics module is created and the window is visible.

## `isCreated`

Source: source/katsa/graphics/gl/frame.lua:230

    function G.isCreated()

Returns true once the graphics module has been set up with a window.

## `isWireframe`

Source: source/katsa/graphics/gl/renderState.lua:310

    function G.isWireframe()

Returns true while meshes are drawn as wireframe.

## `line`

Source: source/katsa/graphics/draw/primitives.lua:95

    function G.line(...)

Draws a connected line through the points: line(x1, y1, x2, y2, ...) or line({ x1, y1, x2, y2,
... }).

## `newCanvas`

Source: source/katsa/graphics/objects/canvas.lua:310

    function G.newCanvas(width, height, settings)

Creates an off-screen canvas of width x height pixels (default the window size). settings sets
the format, msaa, dpiscale, mipmaps and readable.

## `newFont`

Source: source/katsa/graphics/draw/text.lua:10

    function G.newFont(...)

Creates a font from a file path or data and a size, or the default font at a size.

## `newImage`

Source: source/katsa/graphics/objects/canvas.lua:324

    function G.newImage(source, settings)

Loads an image from a path, file data or image data. settings may set linear, mipmaps and
dpiscale.

## `newMesh`

Source: source/katsa/graphics/objects/canvas.lua:330

    function G.newMesh(...)

Creates a mesh from vertices (and a vertex format, draw mode and usage). See Mesh.

## `newQuad`

Source: source/katsa/graphics/objects/quad.lua:11

    function G.newQuad(x, y, w, h, sw, sh)

Creates a quad: the region x, y, w, h of a texture of size sw, sh (or of the texture passed in
place of sw). All in the texture's units, as getDimensions reports them (pixels / DPI scale).

## `newShader`

Source: source/katsa/graphics/shader/shaderApi.lua:26

    function G.newShader(...)

Compiles a shader from GLSL source (pixel code, vertex code, or both) and returns it. Errors name
the failing line.

## `newSpriteBatch`

Source: source/katsa/graphics/objects/spriteBatch.lua:15

    function G.newSpriteBatch(texture, size, usage)

Creates a sprite batch for a texture: many quads drawn with one call. size is the expected quad
count and usage a hint ('dynamic', 'static', 'stream').

## `newText`

Source: source/katsa/graphics/draw/text.lua:17

    function G.newText(font, text)

Creates a text object that keeps the layout of a string for a font, so it can be drawn many times
cheaply.

## `origin`

Source: source/katsa/graphics/draw/transform.lua:8

    function G.origin()

Resets the current transform to the identity.

## `points`

Source: source/katsa/graphics/draw/primitives.lua:210

    function G.points(...)

Draws points of the current point size: points(x1, y1, x2, y2, ...) or points({ x, y, r, g, b, a,
... }) with a colour per point.

## `polygon`

Source: source/katsa/graphics/draw/primitives.lua:134

    function G.polygon(mode, ...)

Draws a polygon with mode 'fill' (convex only) or 'line': polygon(mode, x1, y1, x2, y2, x3, y3,
...) with at least three vertices.

## `pop`

Source: source/katsa/graphics/draw/transform.lua:104

    function G.pop()

Restores the state saved by the matching push. Popping more than was pushed is an error.

## `present`

Source: source/katsa/graphics/gl/frame.lua:425

    function G.present()

Ends the frame: flushes the drawing and swaps the buffers. The main loop calls it; games do not.

## `print`

Source: source/katsa/graphics/draw/text.lua:151

    function G.print(text, x, y, angle, sx, sy, ox, oy, kx, ky)

Draws text at x, y with an optional rotation, scale, origin and shear. text is a string or a
table of colours and strings.

## `printf`

Source: source/katsa/graphics/draw/text.lua:185

    function G.printf(text, x, y, limit, align, angle, sx, sy, ox, oy, kx, ky)

Draws text wrapped at limit pixels and aligned 'left', 'center', 'right' or 'justify'.

## `push`

Source: source/katsa/graphics/draw/transform.lua:88

    function G.push(kind)

Saves the transform (push() or push('transform')) or the whole drawing state (push('all')); at
most 128 levels deep.

## `rectangle`

Source: source/katsa/graphics/draw/primitives.lua:162

    function G.rectangle(mode, x, y, w, h, rx, ry, segments)

Draws a rectangle: mode 'fill' or 'line', x, y, width, height and optional corner radii rx, ry.

## `refreshViewport`

Source: source/katsa/graphics/gl/frame.lua:130

    function G.refreshViewport()

Re-applies the viewport and scissor after the window or the canvas changed size.

## `reset`

Source: source/katsa/graphics/gl/frame.lua:500

    function G.reset()

Resets the drawing state to its defaults: identity transform, white colour, black background,
alpha blending, no scissor, no shader, no canvas.

## `rotate`

Source: source/katsa/graphics/draw/transform.lua:35

    function G.rotate(angle)

Rotates the current transform by angle radians.

## `scale`

Source: source/katsa/graphics/draw/transform.lua:30

    function G.scale(sx, sy)

Scales the current transform by sx and sy (sy defaults to sx).

## `segment`

Source: source/katsa/graphics/draw/primitives.lua:118

    function G.segment(x1, y1, x2, y2)

One straight segment of the current line width, without the temporary tables of G.line (debug
wireframes draw tens of thousands of them per frame). No joins: a single segment has none.

## `setBackgroundColor`

Source: source/katsa/graphics/draw/color.lua:34

    function G.setBackgroundColor(r, g, b, a)

Sets the colour that clear uses: r, g, b, a in 0..1 or a table of them (alpha defaults to 1).

## `setBlendMode`

Source: source/katsa/graphics/draw/color.lua:75

    function G.setBlendMode(mode, alphamode)

Sets how drawing mixes with what is already there: 'alpha', 'add', 'subtract', 'multiply',
'replace' and others, with an alpha mode ('alphamultiply' by default or 'premultiplied').

## `setCanvas`

Source: source/katsa/graphics/objects/canvas.lua:290

    function G.setCanvas(...)

Draws into a canvas (or several, setCanvas(a, b)) instead of the screen; setCanvas() returns to
the screen. Options such as { depth = true, stencil = true } may follow.

## `setCanvasInternal`

Source: source/katsa/graphics/objects/canvas.lua:219

    function G.setCanvasInternal(canvases, options)

Switches the render target without the argument parsing of setCanvas. Used by the engine's
renderer.

## `setColor`

Source: source/katsa/graphics/draw/color.lua:21

    function G.setColor(r, g, b, a)

Sets the drawing colour: r, g, b, a in 0..1 or a table of them (alpha defaults to 1). It
multiplies everything drawn afterwards.

## `setColorMask`

Source: source/katsa/graphics/draw/color.lua:105

    function G.setColorMask(r, g, b, a)

Chooses which channels drawing writes: setColorMask(r, g, b, a) with booleans; with no arguments
all channels are written.

## `setDefaultFilter`

Source: source/katsa/graphics/gl/renderState.lua:356

    function G.setDefaultFilter(min, mag, anisotropy)

Sets the filter new images start with: minification, magnification (default the same) and
anisotropy (default 1).

## `setDepthMode`

Source: source/katsa/graphics/gl/renderState.lua:219

    function G.setDepthMode(compare, write)

Sets the depth test: a comparison ('less', 'lequal', 'always' ...) and whether depth is written.
No arguments turn the test off.

## `setFont`

Source: source/katsa/graphics/draw/text.lua:23

    function G.setFont(font)

Sets the font used by print and printf.

## `setFrontFaceWinding`

Source: source/katsa/graphics/gl/renderState.lua:278

    function G.setFrontFaceWinding(winding)

Chooses which vertex order is the front of a triangle: 'cw' or 'ccw'.

## `setLineJoin`

Source: source/katsa/graphics/gl/renderState.lua:325

    function G.setLineJoin(join)

Sets the join style of thick lines: 'miter', 'bevel' or 'none'.

## `setLineStyle`

Source: source/katsa/graphics/gl/renderState.lua:335

    function G.setLineStyle(style)

Sets the line style: 'smooth' or 'rough'.

## `setLineWidth`

Source: source/katsa/graphics/gl/renderState.lua:315

    function G.setLineWidth(width)

Sets the line width in pixels.

## `setMeshCullMode`

Source: source/katsa/graphics/gl/renderState.lua:258

    function G.setMeshCullMode(mode)

Sets which triangles meshes skip: 'none', 'back' or 'front'.

## `setPointSize`

Source: source/katsa/graphics/gl/renderState.lua:345

    function G.setPointSize(size)

Sets the size of points drawn with points, in pixels.

## `setScissor`

Source: source/katsa/graphics/gl/renderState.lua:39

    function G.setScissor(x, y, w, h)

Limits drawing to the rectangle x, y, w, h (logical pixels); setScissor() removes the limit.

## `setShader`

Source: source/katsa/graphics/shader/shaderApi.lua:10

    function G.setShader(shader)

Draws with a shader until the next call; setShader() returns to the default shader.

## `setStencilTest`

Source: source/katsa/graphics/gl/renderState.lua:137

    function G.setStencilTest(compare, value)

Sets the stencil test used by drawing: a comparison ('equal', 'greater' ...) and a reference
value; setStencilTest() turns it off.

## `setWireframe`

Source: source/katsa/graphics/gl/renderState.lua:296

    function G.setWireframe(enabled)

Turns wireframe drawing of meshes on or off.

## `setup`

Source: source/katsa/graphics/gl/frame.lua:139

    function G.setup(platform)

Creates the GL context on the platform window. Called once by the host at start; games do not
call it.

## `shear`

Source: source/katsa/graphics/draw/transform.lua:41

    function G.shear(kx, ky)

Shears the current transform by kx along x and ky along y.

## `stencil`

Source: source/katsa/graphics/gl/renderState.lua:189

    function G.stencil(fn, action, value, keepvalues)

Draws fn into the stencil buffer: stencil(fn, action, value, keepvalues) where action is
'replace', 'increment', 'decrement', 'invert' ... Use setStencilTest to draw only where the
stencil matches.

## `transformPoint`

Source: source/katsa/graphics/draw/transform.lua:46

    function G.transformPoint(x, y)

Converts a point through the current transform: returns x, y in screen space.

## `translate`

Source: source/katsa/graphics/draw/transform.lua:25

    function G.translate(x, y)

Moves the current transform by dx, dy.

## `validateShader`

Source: source/katsa/graphics/shader/shaderApi.lua:33

    function G.validateShader(gles, code, vertex)

Checks shader source without keeping it: validateShader(gles, pixelCode, vertexCode) returns
true, or false and the compiler message. gles checks the mobile dialect.

## `withWindow`

Source: source/katsa/graphics/gl/frame.lua:462

    function G.withWindow(record, fn)

Runs `fn` with another OS window (see katsa.window.create) as the render target and the window
every platform call refers to, then returns to the main window and its graphics state. Nothing is
presented; this also serves loading and updating a scene that lives in that window.
<!-- generated:end -->
