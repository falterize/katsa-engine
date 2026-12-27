-- graphics.draw and instanced drawing.

local Mesh = require('source.katsa.graphics.objects.mesh')
local State = require('source.katsa.graphics.gl.state')
local Batch = require('source.katsa.graphics.draw.batch')
local Canvas = require('source.katsa.graphics.objects.canvas')
local Quad = require('source.katsa.graphics.objects.quad')
local S, stats = State.S, State.stats
local G = State.G
local M = {}

-- A quad is in the texture's units (getDimensions: pixels / DPI scale), so it is drawn at its own
-- size whatever the texture's density.
local function drawTexture(texture, quad, matrix)
    local dpi = texture._dpi
    if quad then
        local u0, v0 = quad.x / quad.sw, quad.y / quad.sh
        local u1, v1 = (quad.x + quad.w) / quad.sw, (quad.y + quad.h) / quad.sh
        local w, h = quad.w, quad.h
        Batch.addQuad(texture, 0, 0, w, 0, 0, h, w, h, u0, v0, u1, v1, matrix)
    else
        local w, h = texture._pw / dpi, texture._ph / dpi
        Batch.addQuad(texture, 0, 0, w, 0, 0, h, w, h, 0, 0, 1, 1, matrix)
    end
end

local function drawMesh(mesh, matrix, instances)
    State.flush()
    local texture = mesh._texture
    local shader = Batch.prepareDraw(texture, matrix, true)
    mesh:_bindAttributes(shader)
    mesh:_draw(instances)
    stats.drawcalls = stats.drawcalls + 1
    Canvas.markTargetsDirty()
end

-- One matrix serves every G.draw: the drawable must use it before it draws anything else. Image,
-- canvas and mesh draws do; `_draw2D(graphics, matrix)` implementations copy it into the
-- transform first (Text and SpriteBatch) and must not keep the table.
local drawMatrix = {}

local function matrixInto(out, quad, ...)
    if quad then
        return Batch.composedInto(out, select(2, ...))
    end
    return Batch.composedInto(out, ...)
end

-- Draws an image, canvas, mesh, text or sprite batch at x, y with optional rotation, scale, origin
-- and shear: draw(drawable, x, y, r, sx, sy, ox, oy, kx, ky). An image may be preceded by a quad:
-- draw(image, quad, x, y, ...).
function G.draw(drawable, ...)
    State.requireReady()
    -- No argument table: this runs for every drawable of every frame.
    local first = ...
    local quad = type(first) == 'table' and getmetatable(first) == Quad.QuadMethods and first or nil
    if drawable._kind == 'image' or drawable._kind == 'canvas' then
        drawTexture(drawable, quad, matrixInto(drawMatrix, quad, ...))
    elseif drawable.type and drawable:type() == 'Mesh' then
        drawMesh(drawable, matrixInto(drawMatrix, quad, ...))
    elseif drawable._draw2D then
        drawable:_draw2D(G, matrixInto(drawMatrix, quad, ...))
    else
        error('Cannot draw this object', 2)
    end
end

-- One matrix serves every instanced draw: the mesh is drawn before this returns.
local instancedMatrix = {}

-- Draws a mesh count times in one call. The instances read their per-instance attributes from the
-- mesh; the transform arguments follow as in draw.
function G.drawInstanced(mesh, count, ...)
    State.requireReady()
    drawMesh(mesh, Batch.composedInto(instancedMatrix, ...), count)
end

-- Exposed for text and sprite batches: draws a textured quad with an explicit local->screen matrix.
function G._drawQuadRaw(texture, w, h, u0, v0, u1, v1, matrix)
    Batch.addQuad(texture, 0, 0, w, 0, 0, h, w, h, u0, v0, u1, v1, matrix)
end

function G._currentTransform()
    return S.transform
end

function G._composed(...)
    return Batch.composed(...)
end

M.drawTexture = drawTexture

return M
