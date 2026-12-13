# katsa.graphics

2D renderer on OpenGL 3.3 core / GLES 3.0. Coordinates are logical units with y pointing down.

```lua
function katsa.draw()
    katsa.graphics.setColor(1, 1, 1)
    katsa.graphics.rectangle('fill', 20, 20, 100, 60)
    katsa.graphics.print('Hello', 30, 40)
end
```

## Functions

| Function | Description |
| --- | --- |
| `katsa.graphics.captureScreenshot(target)` | Schedules a screenshot of the next presented frame. target is a file name to save a PNG to, a function that receives the image data, or a channel. |
| `katsa.graphics.circle(mode, x, y, radius, segments)` | Draws a circle: mode 'fill' or 'line', centre x, y, radius, and the number of polygon segments (default grows with the radius). |
| `katsa.graphics.clear(...)` | Clears the screen or the active canvas. With no arguments it uses the background colour; otherwise pass r, g, b, a (0..1) or one colour table per canvas, and false to keep a canvas untouched. |
| `katsa.graphics.draw(drawable, ...)` | Draws an image, canvas, mesh, text or sprite batch at x, y with optional rotation, scale, origin and shear: draw(drawable, x, y, r, sx, sy, ox, oy, kx, ky). An image may be preceded by a quad: draw(image, quad, x, y, ...). |
| `katsa.graphics.drawInstanced(mesh, count, ...)` | Draws a mesh count times in one call. The instances read their per-instance attributes from the mesh; the transform arguments follow as in draw. |
| `katsa.graphics.drawToWindow(record, fn)` | Renders `fn` into the window and presents it. The main window and its graphics state are restored afterwards, so this can run from update or draw. |
| `katsa.graphics.flushBatch()` | Sends the sprites and shapes queued so far to the GPU now. Drawing flushes by itself; call it only before touching the GL state directly. |
| `katsa.graphics.getBackgroundColor()` | Returns the colour that clear uses, as r, g, b, a in 0..1. |
| `katsa.graphics.getBlendMode()` | Returns the blend mode ('alpha', 'add', 'multiply' ...) and its alpha mode ('alphamultiply' or 'premultiplied'). |
| `katsa.graphics.getCanvas()` | Returns the canvases that are drawn to now, or nothing when drawing goes to the screen. |
| `katsa.graphics.getCanvasFormats(readable)` | Returns a table { formatName = supported } of canvas formats; readable asks about formats a shader can sample. |
| `katsa.graphics.getColor()` | Returns the current drawing colour as r, g, b, a in 0..1. |
| `katsa.graphics.getColorMask()` | Returns which colour channels drawing writes: r, g, b, a booleans. |
| `katsa.graphics.getDPIScale()` | Returns the number of drawable pixels per logical unit of the window (see katsa.window.getDPIScale). |
| `katsa.graphics.getDefaultFilter()` | Returns the filter new images start with: minification, magnification and anisotropy. |
| `katsa.graphics.getDepthMode()` | Returns the depth comparison ('less', 'lequal' ...) and whether depth is written. |
| `katsa.graphics.getDimensions()` | Returns width, height of the active canvas, or of the window, in logical units. |
| `katsa.graphics.getFont()` | Returns the font used by print and printf (a 12 pixel default font when none was set). |
| `katsa.graphics.getFrontFaceWinding()` | Returns which vertex order counts as the front of a triangle: 'cw' or 'ccw'. |
| `katsa.graphics.getHeight()` | Returns the height of the active canvas or window in logical units. |
| `katsa.graphics.getLineJoin()` | Returns the join style of thick lines: 'miter', 'bevel' or 'none'. |
| `katsa.graphics.getLineStyle()` | Returns the line style: 'smooth' or 'rough'. |
| `katsa.graphics.getLineWidth()` | Returns the line width in pixels. |
| `katsa.graphics.getMeshCullMode()` | Returns the triangle culling of meshes: 'none', 'back' or 'front'. |
| `katsa.graphics.getPixelDimensions()` | Returns width, height of the active canvas or window in pixels. |
| `katsa.graphics.getPixelHeight()` | Returns the height of the active canvas or window in pixels. |
| `katsa.graphics.getPixelWidth()` | Returns the width of the active canvas or window in pixels. |
| `katsa.graphics.getPointSize()` | Returns the size of points drawn with points, in pixels. |
| `katsa.graphics.getRendererInfo()` | Returns the graphics driver strings: name, version, vendor, device. |
| `katsa.graphics.getRootCanvas()` | The viewport is normally re-applied after a present, so a window that changed size between two frames (fullscreen, maximise) would draw its next frame into the old rectangle, and a scene that reuses its last frame would keep that crop. Called when the window reports a new size. The canvas the aimed window draws into while its content is scaled (nil otherwise). Useful for reading the picture back or post-processing it before it is presented. |
| `katsa.graphics.getScissor()` | Returns x, y, width, height of the scissor rectangle, or nothing when drawing is not clipped. |
| `katsa.graphics.getShader()` | Returns the shader drawing uses now, or nil for the default shader. |
| `katsa.graphics.getStats(into)` | Returns a table of frame statistics (drawcalls, drawcallsbatched, canvasswitches, shaderswitches, texturememory, gpumilliseconds ...); pass a table to fill instead of allocating one. |
| `katsa.graphics.getStencilTest()` | Returns the stencil comparison and reference value, or 'always', 0 when the test is off. |
| `katsa.graphics.getSystemLimits()` | Returns a table with the limits of the GPU (texturesize, multicanvas, canvasmsaa ...). |
| `katsa.graphics.getWidth()` | The size the game sees: the content size when the window's content is scaled. |
| `katsa.graphics.intersectScissor(x, y, w, h)` | Shrinks the scissor rectangle to its overlap with x, y, w, h (logical pixels); without a scissor it just sets this rectangle. |
| `katsa.graphics.inverseTransformPoint(x, y)` | Converts a point from screen space to the space of the current transform (the inverse of transformPoint). |
| `katsa.graphics.isActive()` | Returns true while the graphics module is created and the window is visible. |
| `katsa.graphics.isCreated()` | Returns true once the graphics module has been set up with a window. |
| `katsa.graphics.isWireframe()` | Returns true while meshes are drawn as wireframe. |
| `katsa.graphics.line(...)` | Draws a connected line through the points: line(x1, y1, x2, y2, ...) or line({ x1, y1, x2, y2, ... }). |
| `katsa.graphics.newCanvas(width, height, settings)` | Creates an off-screen canvas of width x height pixels (default the window size). settings sets the format, msaa, dpiscale, mipmaps and readable. |
| `katsa.graphics.newFont(...)` | Creates a font from a file path or data and a size, or the default font at a size. |
| `katsa.graphics.newImage(source, settings)` | Loads an image from a path, file data or image data. settings may set linear, mipmaps and dpiscale. |
| `katsa.graphics.newMesh(...)` | Creates a mesh from vertices (and a vertex format, draw mode and usage). See Mesh. |
| `katsa.graphics.newQuad(x, y, w, h, sw, sh)` | Creates a quad: the region x, y, w, h of a texture of size sw, sh (or of the texture passed in place of sw). |
| `katsa.graphics.newShader(...)` | Compiles a shader from GLSL source (pixel code, vertex code, or both) and returns it. Errors name the failing line. |
| `katsa.graphics.newSpriteBatch(texture, size, usage)` | Creates a sprite batch for a texture: many quads drawn with one call. size is the expected quad count and usage a hint ('dynamic', 'static', 'stream'). |
| `katsa.graphics.newText(font, text)` | Creates a text object that keeps the layout of a string for a font, so it can be drawn many times cheaply. |
| `katsa.graphics.origin()` | Resets the current transform to the identity. |
| `katsa.graphics.points(...)` | Draws points of the current point size: points(x1, y1, x2, y2, ...) or points({ x, y, r, g, b, a, ... }) with a colour per point. |
| `katsa.graphics.polygon(mode, ...)` | Draws a polygon with mode 'fill' (convex only) or 'line': polygon(mode, x1, y1, x2, y2, x3, y3, ...) with at least three vertices. |
| `katsa.graphics.pop()` | Restores the state saved by the matching push. Popping more than was pushed is an error. |
| `katsa.graphics.present()` | Ends the frame: flushes the drawing and swaps the buffers. The main loop calls it; games do not. |
| `katsa.graphics.print(text, x, y, angle, sx, sy, ox, oy, kx, ky)` | Draws text at x, y with an optional rotation, scale, origin and shear. text is a string or a table of colours and strings. |
| `katsa.graphics.printf(text, x, y, limit, align, angle, sx, sy, ox, oy, kx, ky)` | Draws text wrapped at limit pixels and aligned 'left', 'center', 'right' or 'justify'. |
| `katsa.graphics.push(kind)` | Saves the transform (push() or push('transform')) or the whole drawing state (push('all')); at most 128 levels deep. |
| `katsa.graphics.rectangle(mode, x, y, w, h, rx, ry, segments)` | Draws a rectangle: mode 'fill' or 'line', x, y, width, height and optional corner radii rx, ry. |
| `katsa.graphics.refreshViewport()` | Re-applies the viewport and scissor after the window or the canvas changed size. |
| `katsa.graphics.reset()` | Resets the drawing state to its defaults: identity transform, white colour, black background, alpha blending, no scissor, no shader, no canvas. |
| `katsa.graphics.rotate(angle)` | Rotates the current transform by angle radians. |
| `katsa.graphics.scale(sx, sy)` | Scales the current transform by sx and sy (sy defaults to sx). |
| `katsa.graphics.segment(x1, y1, x2, y2)` | One straight segment of the current line width, without the temporary tables of G.line (debug wireframes draw tens of thousands of them per frame). No joins: a single segment has none. |
| `katsa.graphics.setBackgroundColor(r, g, b, a)` | Sets the colour that clear uses: r, g, b, a in 0..1 or a table of them (alpha defaults to 1). |
| `katsa.graphics.setBlendMode(mode, alphamode)` | Sets how drawing mixes with what is already there: 'alpha', 'add', 'subtract', 'multiply', 'replace' and others, with an alpha mode ('alphamultiply' by default or 'premultiplied'). |
| `katsa.graphics.setCanvas(...)` | Draws into a canvas (or several, setCanvas(a, b)) instead of the screen; setCanvas() returns to the screen. Options such as { depth = true, stencil = true } may follow. |
| `katsa.graphics.setCanvasInternal(canvases, options)` | Switches the render target without the argument parsing of setCanvas. Used by the engine's renderer. |
| `katsa.graphics.setColor(r, g, b, a)` | Sets the drawing colour: r, g, b, a in 0..1 or a table of them (alpha defaults to 1). It multiplies everything drawn afterwards. |
| `katsa.graphics.setColorMask(r, g, b, a)` | Chooses which channels drawing writes: setColorMask(r, g, b, a) with booleans; with no arguments all channels are written. |
| `katsa.graphics.setDefaultFilter(min, mag, anisotropy)` | Sets the filter new images start with: minification, magnification (default the same) and anisotropy (default 1). |
| `katsa.graphics.setDepthMode(compare, write)` | Sets the depth test: a comparison ('less', 'lequal', 'always' ...) and whether depth is written. No arguments turn the test off. |
| `katsa.graphics.setFont(font)` | Sets the font used by print and printf. |
| `katsa.graphics.setFrontFaceWinding(winding)` | Chooses which vertex order is the front of a triangle: 'cw' or 'ccw'. |
| `katsa.graphics.setLineJoin(join)` | Sets the join style of thick lines: 'miter', 'bevel' or 'none'. |
| `katsa.graphics.setLineStyle(style)` | Sets the line style: 'smooth' or 'rough'. |
| `katsa.graphics.setLineWidth(width)` | Sets the line width in pixels. |
| `katsa.graphics.setMeshCullMode(mode)` | Sets which triangles meshes skip: 'none', 'back' or 'front'. |
| `katsa.graphics.setPointSize(size)` | Sets the size of points drawn with points, in pixels. |
| `katsa.graphics.setScissor(x, y, w, h)` | Limits drawing to the rectangle x, y, w, h (logical pixels); setScissor() removes the limit. |
| `katsa.graphics.setShader(shader)` | Draws with a shader until the next call; setShader() returns to the default shader. |
| `katsa.graphics.setStencilTest(compare, value)` | Sets the stencil test used by drawing: a comparison ('equal', 'greater' ...) and a reference value; setStencilTest() turns it off. |
| `katsa.graphics.setWireframe(enabled)` | Turns wireframe drawing of meshes on or off. |
| `katsa.graphics.setup(platform)` | Creates the GL context on the platform window. Called once by the host at start; games do not call it. |
| `katsa.graphics.shear(kx, ky)` | Shears the current transform by kx along x and ky along y. |
| `katsa.graphics.stencil(fn, action, value, keepvalues)` | Draws fn into the stencil buffer: stencil(fn, action, value, keepvalues) where action is 'replace', 'increment', 'decrement', 'invert' ... Use setStencilTest to draw only where the stencil matches. |
| `katsa.graphics.transformPoint(x, y)` | Converts a point through the current transform: returns x, y in screen space. |
| `katsa.graphics.translate(x, y)` | Moves the current transform by dx, dy. |
| `katsa.graphics.validateShader(gles, code, vertex)` | Checks shader source without keeping it: validateShader(gles, pixelCode, vertexCode) returns true, or false and the compiler message. gles checks the mobile dialect. |
| `katsa.graphics.withWindow(record, fn)` | Runs `fn` with another OS window (see katsa.window.create) as the render target and the window every platform call refers to, then returns to the main window and its graphics state. Nothing is presented; this also serves loading and updating a scene that lives in that window. |

## Font

| Function | Description |
| --- | --- |
| `font:getAscent()` | Returns the ascent. |
| `font:getBaseline()` | Returns the baseline. |
| `font:getDPIScale()` | Returns the dpiscale. |
| `font:getDescent()` | Returns the descent. |
| `font:getFilter()` | Returns the filter. |
| `font:getHeight()` | Returns the height. |
| `font:getKerning(a, b)` | Returns the kerning. |
| `font:getLineHeight()` | Returns the line height. |
| `font:getWidth(text)` | Returns the width. |
| `font:getWrap(text, limit)` | Splits `text` into lines no wider than `limit` (logical units). |
| `font:hasGlyphs(...)` | Returns a boolean: has glyphs. |
| `font:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `font:setFallbacks()` | Sets the fallbacks. |
| `font:setFilter(min, mag, anisotropy)` | Sets the filter. |
| `font:setLineHeight(value)` | Sets the line height. |
| `font:type()` | Returns the type name of the object. |
| `font:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

## Mesh

| Function | Description |
| --- | --- |
| `mesh:attachAttribute(name, other, step, attachName)` | Takes a vertex attribute from another mesh. |
| `mesh:detachAttribute(name)` | Stops taking a vertex attribute from another mesh. |
| `mesh:flush()` | Sends buffered data now. |
| `mesh:getDrawMode()` | Returns the draw mode. |
| `mesh:getDrawRange()` | Returns the draw range. |
| `mesh:getTexture()` | Returns the texture. |
| `mesh:getVertex(index)` | Returns the vertex. |
| `mesh:getVertexCount()` | Returns the vertex count. |
| `mesh:getVertexFormat()` | Returns the vertex format. |
| `mesh:getVertexMap()` | Returns the vertex map. |
| `mesh:isAttributeEnabled(name)` | Returns a boolean: attribute enabled. |
| `mesh:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `mesh:setAttributeEnabled(name, enabled)` | Sets the attribute enabled. |
| `mesh:setDrawMode(mode)` | Sets the draw mode. |
| `mesh:setDrawRange(start, count)` | Sets the draw range. |
| `mesh:setTexture(texture)` | Sets the texture. |
| `mesh:setVertex(index, ...)` | Sets the vertex. |
| `mesh:setVertexMap(...)` | Sets the vertex map. |
| `mesh:setVertices(vertices, startvertex, count)` | Sets the vertices. |
| `mesh:type()` | Returns the type name of the object. |
| `mesh:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

## Quad

| Function | Description |
| --- | --- |
| `quad:getTextureDimensions()` | Returns the texture dimensions. |
| `quad:getViewport()` | Returns the viewport. |
| `quad:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `quad:setViewport(x, y, w, h, sw, sh)` | Sets the viewport. |
| `quad:type()` | Returns the type name of the object. |
| `quad:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

## Shader

| Function | Description |
| --- | --- |
| `shader:getExternVariable(name)` | Returns the extern variable. |
| `shader:getWarnings()` | Returns the warnings. |
| `shader:hasUniform(name)` | Returns a boolean: has uniform. |
| `shader:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `shader:send(name, ...)` | Sends a value. |
| `shader:sendColor(name, ...)` | Sends a colour uniform, converting it as needed. |
| `shader:type()` | Returns the type name of the object. |
| `shader:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

## SpriteBatch

| Function | Description |
| --- | --- |
| `spriteBatch:add(...)` | Adds an entry. |
| `spriteBatch:clear()` | Removes all contents. |
| `spriteBatch:flush()` | Sends buffered data now. |
| `spriteBatch:getCount()` | Returns the count. |
| `spriteBatch:getTexture()` | Returns the texture. |
| `spriteBatch:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `spriteBatch:set(id, ...)` | Sets the value. |
| `spriteBatch:setColor(r, g, b, a)` | Sets the color. |
| `spriteBatch:setTexture(texture)` | Sets the texture. |
| `spriteBatch:type()` | Returns the type name of the object. |
| `spriteBatch:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

## Text

| Function | Description |
| --- | --- |
| `text:add(text, x, y, angle, sx, sy, ox, oy, kx, ky)` | Adds an entry. |
| `text:addf(text, limit, align, x, y, angle, sx, sy, ox, oy, kx, ky)` | Adds formatted text: wrapped at `limit` and aligned with `align`. |
| `text:clear()` | Removes all contents. |
| `text:getDimensions()` | Returns the dimensions. |
| `text:getFont()` | Returns the font. |
| `text:getHeight()` | Returns the height. |
| `text:getWidth()` | Returns the width. |
| `text:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `text:set(text)` | Sets the value. |
| `text:setFont(font)` | Sets the font. |
| `text:setf(text, limit, align)` | Replaces the text with formatted text: wrapped at `limit` and aligned with `align`. |
| `text:type()` | Returns the type name of the object. |
| `text:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

## Texture

| Function | Description |
| --- | --- |
| `texture:generateMipmaps()` | Builds the mipmap chain of the texture. |
| `texture:getDPIScale()` | Returns the dpiscale. |
| `texture:getDepthSampleMode()` | Returns the depth sample mode. |
| `texture:getDimensions()` | Returns the dimensions. |
| `texture:getFilter()` | Returns the filter. |
| `texture:getFormat()` | Returns the format. |
| `texture:getHeight()` | Returns the height. |
| `texture:getMSAA()` | Returns the msaa. |
| `texture:getMipmapCount()` | Returns the mipmap count. |
| `texture:getMipmapFilter()` | Returns the mipmap filter. |
| `texture:getPixelDimensions()` | Returns the pixel dimensions. |
| `texture:getPixelHeight()` | Returns the pixel height. |
| `texture:getPixelWidth()` | Returns the pixel width. |
| `texture:getTextureType()` | Returns the texture type. |
| `texture:getWidth()` | Returns the width. |
| `texture:getWrap()` | Returns the wrap. |
| `texture:isCanvasType()` | Returns a boolean: canvas type. |
| `texture:isReadable()` | Returns a boolean: readable. |
| `texture:newImageData(slice, mip, x, y, w, h)` | Reads the canvas into an ImageData (no row flip: canvas rows already run top to bottom). |
| `texture:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `texture:replacePixels(data, slice, mip, x, y)` | Replaces pixels of the texture with image data. |
| `texture:replaceRaw(pointer, width, height, x, y)` | Uploads tightly packed pixels of the Image's own format straight from memory (a pointer), e.g. decoded video frames; `replacePixels` is the ImageData version. |
| `texture:setDepthSampleMode(mode)` | Sets the depth sample mode. |
| `texture:setFilter(min, mag, anisotropy)` | Sets the filter. |
| `texture:setMipmapFilter(mode)` | Sets the mipmap filter. |
| `texture:setWrap(s, t)` | Sets the wrap. |
| `texture:type()` | Returns the type name of the object. |
| `texture:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 9 of 25

[← katsa.gamepad](gamepad.md) · [Contents](../../book/README.md) · [katsa.image →](image.md)
<!-- /book:nav -->
