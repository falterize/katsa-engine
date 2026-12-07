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
| `katsa.graphics.captureScreenshot(target)` | Captures the next presented frame. |
| `katsa.graphics.circle(mode, x, y, radius, segments)` | Draws a circle. |
| `katsa.graphics.clear(...)` | Removes all contents. |
| `katsa.graphics.draw(drawable, ...)` | Draws it. |
| `katsa.graphics.drawInstanced(mesh, count, ...)` | Draws a mesh several times in one call. |
| `katsa.graphics.drawToWindow(record, fn)` | Renders `fn` into the window and presents it. The main window and its graphics state are restored afterwards, so this can run from update or draw. |
| `katsa.graphics.flushBatch()` | Internal: draws the queued batch now. |
| `katsa.graphics.getBackgroundColor()` | Returns the background color. |
| `katsa.graphics.getBlendMode()` | Returns the blend mode. |
| `katsa.graphics.getCanvas()` | Returns the canvas. |
| `katsa.graphics.getCanvasFormats(readable)` | Returns the canvas formats. |
| `katsa.graphics.getColor()` | Returns the color. |
| `katsa.graphics.getColorMask()` | Returns the color mask. |
| `katsa.graphics.getDPIScale()` | Returns the dpiscale. |
| `katsa.graphics.getDefaultFilter()` | Returns the default filter. |
| `katsa.graphics.getDepthMode()` | Returns the depth mode. |
| `katsa.graphics.getDimensions()` | Returns the dimensions. |
| `katsa.graphics.getFont()` | Returns the font. |
| `katsa.graphics.getFrontFaceWinding()` | Returns the front face winding. |
| `katsa.graphics.getHeight()` | Returns the height. |
| `katsa.graphics.getLineJoin()` | Returns the line join. |
| `katsa.graphics.getLineStyle()` | Returns the line style. |
| `katsa.graphics.getLineWidth()` | Returns the line width. |
| `katsa.graphics.getMeshCullMode()` | Returns the mesh cull mode. |
| `katsa.graphics.getPixelDimensions()` | Returns the pixel dimensions. |
| `katsa.graphics.getPixelHeight()` | Returns the pixel height. |
| `katsa.graphics.getPixelWidth()` | Returns the pixel width. |
| `katsa.graphics.getPointSize()` | Returns the point size. |
| `katsa.graphics.getRendererInfo()` | Returns the renderer info. |
| `katsa.graphics.getRootCanvas()` | The viewport is normally re-applied after a present, so a window that changed size between two frames (fullscreen, maximise) would draw its next frame into the old rectangle, and a scene that reuses its last frame would keep that crop. Called when the window reports a new size. The canvas the aimed window draws into while its content is scaled (nil otherwise). Useful for reading the picture back or post-processing it before it is presented. |
| `katsa.graphics.getScissor()` | Returns the scissor. |
| `katsa.graphics.getShader()` | Returns the shader. |
| `katsa.graphics.getStats(into)` | Returns the stats. |
| `katsa.graphics.getStencilTest()` | Returns the stencil test. |
| `katsa.graphics.getSystemLimits()` | Returns the system limits. |
| `katsa.graphics.getWidth()` | The size the game sees: the content size when the window's content is scaled. |
| `katsa.graphics.intersectScissor(x, y, w, h)` | Intersects the current scissor rectangle with a new one. |
| `katsa.graphics.inverseTransformPoint(x, y)` | Converts a point from screen space to the current coordinate system. |
| `katsa.graphics.isActive()` | Returns a boolean: active. |
| `katsa.graphics.isCreated()` | Returns a boolean: created. |
| `katsa.graphics.isWireframe()` | Returns a boolean: wireframe. |
| `katsa.graphics.line(...)` | Draws a polyline through the given points. |
| `katsa.graphics.newCanvas(width, height, settings)` | Creates a new canvas. |
| `katsa.graphics.newFont(...)` | Creates a new font. |
| `katsa.graphics.newImage(source, settings)` | Creates a new image. |
| `katsa.graphics.newMesh(...)` | Creates a new mesh. |
| `katsa.graphics.newQuad(x, y, w, h, sw, sh)` | Creates a new quad. |
| `katsa.graphics.newShader(...)` | Creates a new shader. |
| `katsa.graphics.newSpriteBatch(texture, size, usage)` | Creates a new sprite batch. |
| `katsa.graphics.newText(font, text)` | Creates a new text. |
| `katsa.graphics.origin()` | Resets the coordinate system to the default. |
| `katsa.graphics.points(...)` | Draws points. |
| `katsa.graphics.polygon(mode, ...)` | Draws a polygon. |
| `katsa.graphics.pop()` | Restores the state saved by the last `push`. |
| `katsa.graphics.present()` | Presents the frame. |
| `katsa.graphics.print(text, x, y, angle, sx, sy, ox, oy, kx, ky)` | Draws text. |
| `katsa.graphics.printf(text, x, y, limit, align, angle, sx, sy, ox, oy, kx, ky)` | Draws text wrapped at a limit and aligned. |
| `katsa.graphics.push(kind)` | Saves the current state on a stack. |
| `katsa.graphics.rectangle(mode, x, y, w, h, rx, ry, segments)` | Draws a rectangle. |
| `katsa.graphics.refreshViewport()` | Internal: refreshes the viewport after a window size change. |
| `katsa.graphics.reset()` | Resets it to the initial state. |
| `katsa.graphics.rotate(angle)` | Rotates the coordinate system. |
| `katsa.graphics.scale(sx, sy)` | Scales the coordinate system. |
| `katsa.graphics.segment(x1, y1, x2, y2)` | One straight segment of the current line width, without the temporary tables of G.line (debug wireframes draw tens of thousands of them per frame). No joins: a single segment has none. |
| `katsa.graphics.setBackgroundColor(r, g, b, a)` | Sets the background color. |
| `katsa.graphics.setBlendMode(mode, alphamode)` | Sets the blend mode. |
| `katsa.graphics.setCanvas(...)` | Sets the canvas. |
| `katsa.graphics.setCanvasInternal(canvases, options)` | Sets the canvas internal. |
| `katsa.graphics.setColor(r, g, b, a)` | Sets the color. |
| `katsa.graphics.setColorMask(r, g, b, a)` | Sets the color mask. |
| `katsa.graphics.setDefaultFilter(min, mag, anisotropy)` | Sets the default filter. |
| `katsa.graphics.setDepthMode(compare, write)` | Sets the depth mode. |
| `katsa.graphics.setFont(font)` | Sets the font. |
| `katsa.graphics.setFrontFaceWinding(winding)` | Sets the front face winding. |
| `katsa.graphics.setLineJoin(join)` | Sets the line join. |
| `katsa.graphics.setLineStyle(style)` | Sets the line style. |
| `katsa.graphics.setLineWidth(width)` | Sets the line width. |
| `katsa.graphics.setMeshCullMode(mode)` | Sets the mesh cull mode. |
| `katsa.graphics.setPointSize(size)` | Sets the point size. |
| `katsa.graphics.setScissor(x, y, w, h)` | Sets the scissor. |
| `katsa.graphics.setShader(shader)` | Sets the shader. |
| `katsa.graphics.setStencilTest(compare, value)` | Sets the stencil test. |
| `katsa.graphics.setWireframe(enabled)` | Sets the wireframe. |
| `katsa.graphics.setup(platform)` | Internal: connects the renderer to the platform layer. |
| `katsa.graphics.shear(kx, ky)` | Shears the coordinate system. |
| `katsa.graphics.stencil(fn, action, value, keepvalues)` | Draws into the stencil buffer with a function. |
| `katsa.graphics.transformPoint(x, y)` | Converts a point from the current coordinate system to screen space. |
| `katsa.graphics.translate(x, y)` | Moves the coordinate system. |
| `katsa.graphics.validateShader(gles, code, vertex)` | Checks shader code for the desktop or mobile target. |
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
