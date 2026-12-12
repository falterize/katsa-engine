# katsa.graphics

Low-level API `katsa.graphics`.

## `captureScreenshot`

Source: source/katsa/graphics/gl/frame.lua:253

    function G.captureScreenshot(target)

NO COMMENT

## `circle`

Source: source/katsa/graphics/draw/primitives.lua:184

    function G.circle(mode, x, y, radius, segments)

NO COMMENT

## `clear`

Source: source/katsa/graphics/draw/clear.lua:16

    function G.clear(...)

NO COMMENT

## `draw`

Source: source/katsa/graphics/draw/draw.lua:47

    function G.draw(drawable, ...)

NO COMMENT

## `drawInstanced`

Source: source/katsa/graphics/draw/draw.lua:66

    function G.drawInstanced(mesh, count, ...)

NO COMMENT

## `drawToWindow`

Source: source/katsa/graphics/gl/frame.lua:426

    function G.drawToWindow(record, fn)

Renders `fn` into the window and presents it. The main window and its graphics state are
restored afterwards, so this can run from update or draw.

## `flushBatch`

Source: source/katsa/graphics/draw/batch.lua:174

    function G.flushBatch()

NO COMMENT

## `getBackgroundColor`

Source: source/katsa/graphics/draw/color.lua:35

    function G.getBackgroundColor()

NO COMMENT

## `getBlendMode`

Source: source/katsa/graphics/draw/color.lua:83

    function G.getBlendMode()

NO COMMENT

## `getCanvas`

Source: source/katsa/graphics/objects/canvas.lua:266

    function G.getCanvas()

NO COMMENT

## `getCanvasFormats`

Source: source/katsa/graphics/objects/canvas.lua:296

    function G.getCanvasFormats(readable)

NO COMMENT

## `getColor`

Source: source/katsa/graphics/draw/color.lua:25

    function G.getColor()

NO COMMENT

## `getColorMask`

Source: source/katsa/graphics/draw/color.lua:108

    function G.getColorMask()

NO COMMENT

## `getDPIScale`

Source: source/katsa/graphics/gl/frame.lua:209

    function G.getDPIScale()

NO COMMENT

## `getDefaultFilter`

Source: source/katsa/graphics/gl/renderState.lua:332

    function G.getDefaultFilter()

NO COMMENT

## `getDepthMode`

Source: source/katsa/graphics/gl/renderState.lua:223

    function G.getDepthMode()

NO COMMENT

## `getDimensions`

Source: source/katsa/graphics/gl/frame.lua:189

    function G.getDimensions()

NO COMMENT

## `getFont`

Source: source/katsa/graphics/draw/text.lua:23

    function G.getFont()

NO COMMENT

## `getFrontFaceWinding`

Source: source/katsa/graphics/gl/renderState.lua:272

    function G.getFrontFaceWinding()

NO COMMENT

## `getHeight`

Source: source/katsa/graphics/gl/frame.lua:184

    function G.getHeight()

NO COMMENT

## `getLineJoin`

Source: source/katsa/graphics/gl/renderState.lua:307

    function G.getLineJoin()

NO COMMENT

## `getLineStyle`

Source: source/katsa/graphics/gl/renderState.lua:315

    function G.getLineStyle()

NO COMMENT

## `getLineWidth`

Source: source/katsa/graphics/gl/renderState.lua:299

    function G.getLineWidth()

NO COMMENT

## `getMeshCullMode`

Source: source/katsa/graphics/gl/renderState.lua:258

    function G.getMeshCullMode()

NO COMMENT

## `getPixelDimensions`

Source: source/katsa/graphics/gl/frame.lua:205

    function G.getPixelDimensions()

NO COMMENT

## `getPixelHeight`

Source: source/katsa/graphics/gl/frame.lua:201

    function G.getPixelHeight()

NO COMMENT

## `getPixelWidth`

Source: source/katsa/graphics/gl/frame.lua:197

    function G.getPixelWidth()

NO COMMENT

## `getPointSize`

Source: source/katsa/graphics/gl/renderState.lua:323

    function G.getPointSize()

NO COMMENT

## `getRendererInfo`

Source: source/katsa/graphics/gl/frame.lua:221

    function G.getRendererInfo()

NO COMMENT

## `getRootCanvas`

Source: source/katsa/graphics/gl/frame.lua:124

    function G.getRootCanvas()

The viewport is normally re-applied after a present, so a window that changed size between two
frames (fullscreen, maximise) would draw its next frame into the old rectangle, and a scene that
reuses its last frame would keep that crop. Called when the window reports a new size.
The canvas the aimed window draws into while its content is scaled (nil otherwise). Useful for
reading the picture back or post-processing it before it is presented.

## `getScissor`

Source: source/katsa/graphics/gl/renderState.lua:82

    function G.getScissor()

NO COMMENT

## `getShader`

Source: source/katsa/graphics/shader/shaderApi.lua:18

    function G.getShader()

NO COMMENT

## `getStats`

Source: source/katsa/graphics/gl/frame.lua:240

    function G.getStats(into)

NO COMMENT

## `getStencilTest`

Source: source/katsa/graphics/gl/renderState.lua:155

    function G.getStencilTest()

NO COMMENT

## `getSystemLimits`

Source: source/katsa/graphics/gl/frame.lua:226

    function G.getSystemLimits()

NO COMMENT

## `getWidth`

Source: source/katsa/graphics/gl/frame.lua:180

    function G.getWidth()

The size the game sees: the content size when the window's content is scaled.

## `intersectScissor`

Source: source/katsa/graphics/gl/renderState.lua:89

    function G.intersectScissor(x, y, w, h)

NO COMMENT

## `inverseTransformPoint`

Source: source/katsa/graphics/draw/transform.lua:45

    function G.inverseTransformPoint(x, y)

NO COMMENT

## `isActive`

Source: source/katsa/graphics/gl/frame.lua:213

    function G.isActive()

NO COMMENT

## `isCreated`

Source: source/katsa/graphics/gl/frame.lua:217

    function G.isCreated()

NO COMMENT

## `isWireframe`

Source: source/katsa/graphics/gl/renderState.lua:291

    function G.isWireframe()

NO COMMENT

## `line`

Source: source/katsa/graphics/draw/primitives.lua:93

    function G.line(...)

NO COMMENT

## `newCanvas`

Source: source/katsa/graphics/objects/canvas.lua:273

    function G.newCanvas(width, height, settings)

NO COMMENT

## `newFont`

Source: source/katsa/graphics/draw/text.lua:9

    function G.newFont(...)

NO COMMENT

## `newImage`

Source: source/katsa/graphics/objects/canvas.lua:285

    function G.newImage(source, settings)

NO COMMENT

## `newMesh`

Source: source/katsa/graphics/objects/canvas.lua:290

    function G.newMesh(...)

NO COMMENT

## `newQuad`

Source: source/katsa/graphics/objects/quad.lua:9

    function G.newQuad(x, y, w, h, sw, sh)

NO COMMENT

## `newShader`

Source: source/katsa/graphics/shader/shaderApi.lua:22

    function G.newShader(...)

NO COMMENT

## `newSpriteBatch`

Source: source/katsa/graphics/objects/spriteBatch.lua:13

    function G.newSpriteBatch(texture, size, usage)

NO COMMENT

## `newText`

Source: source/katsa/graphics/draw/text.lua:14

    function G.newText(font, text)

NO COMMENT

## `origin`

Source: source/katsa/graphics/draw/transform.lua:7

    function G.origin()

NO COMMENT

## `points`

Source: source/katsa/graphics/draw/primitives.lua:201

    function G.points(...)

NO COMMENT

## `polygon`

Source: source/katsa/graphics/draw/primitives.lua:130

    function G.polygon(mode, ...)

NO COMMENT

## `pop`

Source: source/katsa/graphics/draw/transform.lua:93

    function G.pop()

NO COMMENT

## `present`

Source: source/katsa/graphics/gl/frame.lua:369

    function G.present()

NO COMMENT

## `print`

Source: source/katsa/graphics/draw/text.lua:144

    function G.print(text, x, y, angle, sx, sy, ox, oy, kx, ky)

NO COMMENT

## `printf`

Source: source/katsa/graphics/draw/text.lua:177

    function G.printf(text, x, y, limit, align, angle, sx, sy, ox, oy, kx, ky)

NO COMMENT

## `push`

Source: source/katsa/graphics/draw/transform.lua:78

    function G.push(kind)

NO COMMENT

## `rectangle`

Source: source/katsa/graphics/draw/primitives.lua:157

    function G.rectangle(mode, x, y, w, h, rx, ry, segments)

NO COMMENT

## `refreshViewport`

Source: source/katsa/graphics/gl/frame.lua:128

    function G.refreshViewport()

NO COMMENT

## `reset`

Source: source/katsa/graphics/gl/frame.lua:435

    function G.reset()

NO COMMENT

## `rotate`

Source: source/katsa/graphics/draw/transform.lua:31

    function G.rotate(angle)

NO COMMENT

## `scale`

Source: source/katsa/graphics/draw/transform.lua:27

    function G.scale(sx, sy)

NO COMMENT

## `segment`

Source: source/katsa/graphics/draw/primitives.lua:116

    function G.segment(x1, y1, x2, y2)

One straight segment of the current line width, without the temporary tables of G.line (debug
wireframes draw tens of thousands of them per frame). No joins: a single segment has none.

## `setBackgroundColor`

Source: source/katsa/graphics/draw/color.lua:30

    function G.setBackgroundColor(r, g, b, a)

NO COMMENT

## `setBlendMode`

Source: source/katsa/graphics/draw/color.lua:68

    function G.setBlendMode(mode, alphamode)

NO COMMENT

## `setCanvas`

Source: source/katsa/graphics/objects/canvas.lua:256

    function G.setCanvas(...)

NO COMMENT

## `setCanvasInternal`

Source: source/katsa/graphics/objects/canvas.lua:193

    function G.setCanvasInternal(canvases, options)

NO COMMENT

## `setColor`

Source: source/katsa/graphics/draw/color.lua:19

    function G.setColor(r, g, b, a)

NO COMMENT

## `setColorMask`

Source: source/katsa/graphics/draw/color.lua:94

    function G.setColorMask(r, g, b, a)

NO COMMENT

## `setDefaultFilter`

Source: source/katsa/graphics/gl/renderState.lua:327

    function G.setDefaultFilter(min, mag, anisotropy)

NO COMMENT

## `setDepthMode`

Source: source/katsa/graphics/gl/renderState.lua:207

    function G.setDepthMode(compare, write)

NO COMMENT

## `setFont`

Source: source/katsa/graphics/draw/text.lua:19

    function G.setFont(font)

NO COMMENT

## `setFrontFaceWinding`

Source: source/katsa/graphics/gl/renderState.lua:262

    function G.setFrontFaceWinding(winding)

NO COMMENT

## `setLineJoin`

Source: source/katsa/graphics/gl/renderState.lua:303

    function G.setLineJoin(join)

NO COMMENT

## `setLineStyle`

Source: source/katsa/graphics/gl/renderState.lua:311

    function G.setLineStyle(style)

NO COMMENT

## `setLineWidth`

Source: source/katsa/graphics/gl/renderState.lua:295

    function G.setLineWidth(width)

NO COMMENT

## `setMeshCullMode`

Source: source/katsa/graphics/gl/renderState.lua:244

    function G.setMeshCullMode(mode)

NO COMMENT

## `setPointSize`

Source: source/katsa/graphics/gl/renderState.lua:319

    function G.setPointSize(size)

NO COMMENT

## `setScissor`

Source: source/katsa/graphics/gl/renderState.lua:38

    function G.setScissor(x, y, w, h)

NO COMMENT

## `setShader`

Source: source/katsa/graphics/shader/shaderApi.lua:9

    function G.setShader(shader)

NO COMMENT

## `setStencilTest`

Source: source/katsa/graphics/gl/renderState.lua:131

    function G.setStencilTest(compare, value)

NO COMMENT

## `setWireframe`

Source: source/katsa/graphics/gl/renderState.lua:278

    function G.setWireframe(enabled)

NO COMMENT

## `setup`

Source: source/katsa/graphics/gl/frame.lua:135

    function G.setup(platform)

NO COMMENT

## `shear`

Source: source/katsa/graphics/draw/transform.lua:36

    function G.shear(kx, ky)

NO COMMENT

## `stencil`

Source: source/katsa/graphics/gl/renderState.lua:179

    function G.stencil(fn, action, value, keepvalues)

NO COMMENT

## `transformPoint`

Source: source/katsa/graphics/draw/transform.lua:40

    function G.transformPoint(x, y)

NO COMMENT

## `translate`

Source: source/katsa/graphics/draw/transform.lua:23

    function G.translate(x, y)

NO COMMENT

## `validateShader`

Source: source/katsa/graphics/shader/shaderApi.lua:27

    function G.validateShader(gles, code, vertex)

NO COMMENT

## `withWindow`

Source: source/katsa/graphics/gl/frame.lua:399

    function G.withWindow(record, fn)

Runs `fn` with another OS window (see katsa.window.create) as the render target and the window
every platform call refers to, then returns to the main window and its graphics state. Nothing is
presented; this also serves loading and updating a scene that lives in that window.
