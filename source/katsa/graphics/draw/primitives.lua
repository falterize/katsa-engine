-- Lines, polygons, circles and points.

local State = require('source.katsa.graphics.gl.state')
local Batch = require('source.katsa.graphics.draw.batch')
local S = State.S
local G = State.G

local function triangle(x1, y1, x2, y2, x3, y3)
    Batch.reserve(3, nil)
    local r, g, b, a = Batch.packColor()
    local t = S.transform
    -- Inlined transform: a local closure here was allocated for every triangle (thousands per
    -- frame with rounded UI corners) and made the collector run every few frames.
    local t1, t2, t3, t4, t5, t6 = t[1], t[2], t[3], t[4], t[5], t[6]
    Batch.push(t1 * x1 + t3 * y1 + t5, t2 * x1 + t4 * y1 + t6, 0, 0, r, g, b, a)
    Batch.push(t1 * x2 + t3 * y2 + t5, t2 * x2 + t4 * y2 + t6, 0, 0, r, g, b, a)
    Batch.push(t1 * x3 + t3 * y3 + t5, t2 * x3 + t4 * y3 + t6, 0, 0, r, g, b, a)
end

local function fillPolygon(points)
    -- Triangle fan from the first vertex (convex shapes), like katsa's fill mode.
    for i = 3, #points / 2 do
        triangle(
            points[1],
            points[2],
            points[2 * i - 3],
            points[2 * i - 2],
            points[2 * i - 1],
            points[2 * i]
        )
    end
end

-- Scratch arrays of polyline (join data of each segment: nx, ny, x1, y1, x2, y2) and of the
-- polygons built by rectangle and circle. Both are only read before the call returns, so one set
-- serves every call: rounded UI corners draw hundreds of outlines per frame.
local joins, joinValid = {}, {}
local scratch, scratchCount = {}, 0

-- The scratch points table, emptied beyond `count` so that `#points` is exact once it is filled.
local function scratchPoints(count)
    for index = count + 1, scratchCount do
        scratch[index] = nil
    end
    scratchCount = count
    return scratch
end

local function polyline(points, closed)
    local width = S.lineWidth
    local half = width * 0.5
    local n = #points / 2
    local segments = closed and n or n - 1
    for i = 1, segments do
        local x1, y1 = points[2 * i - 1], points[2 * i]
        local j = i % n + 1
        local x2, y2 = points[2 * j - 1], points[2 * j]
        local dx, dy = x2 - x1, y2 - y1
        local length = math.sqrt(dx * dx + dy * dy)
        joinValid[i] = length > 0
        if length > 0 then
            local nx, ny = -dy / length * half, dx / length * half
            triangle(x1 + nx, y1 + ny, x1 - nx, y1 - ny, x2 + nx, y2 + ny)
            triangle(x2 + nx, y2 + ny, x1 - nx, y1 - ny, x2 - nx, y2 - ny)
            local base = i * 6
            joins[base - 5], joins[base - 4], joins[base - 3] = nx, ny, x1
            joins[base - 2], joins[base - 1], joins[base] = y1, x2, y2
        end
    end
    -- Joins: fill the wedge on the outer side with a bevel triangle.
    if S.lineJoin ~= 'none' and half > 0.5 then
        local count = closed and segments or segments - 1
        for i = 1, count do
            local next = i % segments + 1
            if joinValid[i] and joinValid[next] then
                local a, b = i * 6, next * 6
                local cross = (joins[a - 1] - joins[a - 3]) * (joins[b] - joins[b - 2])
                    - (joins[a] - joins[a - 2]) * (joins[b - 1] - joins[b - 3])
                local sign = cross > 0 and -1 or 1
                triangle(
                    joins[a - 1],
                    joins[a],
                    joins[a - 1] + sign * joins[a - 5],
                    joins[a] + sign * joins[a - 4],
                    joins[a - 1] + sign * joins[b - 5],
                    joins[a] + sign * joins[b - 4]
                )
            end
        end
    end
end

-- Draws a connected line through the points: line(x1, y1, x2, y2, ...) or line({ x1, y1, x2, y2,
-- ... }).
function G.line(...)
    if select('#', ...) == 4 and type(...) == 'number' then
        return G.segment(...) -- the common two-point call: no temporary tables
    end
    State.requireReady()
    local points = { ... }
    if type(points[1]) == 'table' then
        points = points[1]
        if type(points[1]) == 'table' then
            local flat = {}
            for _, p in ipairs(points) do
                flat[#flat + 1], flat[#flat + 2] = p[1], p[2]
            end
            points = flat
        end
    end
    assert(#points >= 4, 'Need at least two vertices to draw a line')
    Batch.setBatchTexture(nil)
    polyline(points, false)
end

-- One straight segment of the current line width, without the temporary tables of G.line (debug
-- wireframes draw tens of thousands of them per frame). No joins: a single segment has none.
function G.segment(x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    local length = math.sqrt(dx * dx + dy * dy)
    if length <= 0 then
        return
    end
    State.requireReady()
    Batch.setBatchTexture(nil)
    local half = S.lineWidth * 0.5
    local nx, ny = -dy / length * half, dx / length * half
    triangle(x1 + nx, y1 + ny, x1 - nx, y1 - ny, x2 + nx, y2 + ny)
    triangle(x2 + nx, y2 + ny, x1 - nx, y1 - ny, x2 - nx, y2 - ny)
end

-- Draws a polygon with mode 'fill' (convex only) or 'line': polygon(mode, x1, y1, x2, y2, x3, y3,
-- ...) with at least three vertices.
function G.polygon(mode, ...)
    State.requireReady()
    local points = { ... }
    if type(points[1]) == 'table' then
        points = points[1]
    end
    assert(#points >= 6, 'Need at least three vertices to draw a polygon')
    Batch.setBatchTexture(nil)
    if mode == 'fill' then
        fillPolygon(points)
    else
        polyline(points, true)
    end
end

-- Appends the points of one rounded corner (a quarter ellipse from angle `start`) to `points`
-- after the first `count` entries; returns the new count.
local function arc(points, count, cx, cy, start, rx, ry, segments)
    for i = 0, segments do
        local angle = start + (i / segments) * math.pi / 2
        points[count + 1] = cx + math.cos(angle) * rx
        points[count + 2] = cy + math.sin(angle) * ry
        count = count + 2
    end
    return count
end

-- Draws a rectangle: mode 'fill' or 'line', x, y, width, height and optional corner radii rx, ry.
function G.rectangle(mode, x, y, w, h, rx, ry, segments)
    State.requireReady()
    Batch.setBatchTexture(nil)
    local points
    if rx and rx > 0 then
        ry = ry or rx
        rx, ry = math.min(rx, w / 2), math.min(ry, h / 2)
        segments = segments or math.max(4, math.floor(math.sqrt(math.max(rx, ry)) * 2))
        local count = 4 * (math.floor(segments) + 1) * 2
        points = scratchPoints(count)
        local n = 0
        n = arc(points, n, x + w - rx, y + ry, -math.pi / 2, rx, ry, segments)
        n = arc(points, n, x + w - rx, y + h - ry, 0, rx, ry, segments)
        n = arc(points, n, x + rx, y + h - ry, math.pi / 2, rx, ry, segments)
        arc(points, n, x + rx, y + ry, math.pi, rx, ry, segments)
    else
        points = scratchPoints(8)
        points[1], points[2], points[3], points[4] = x, y, x + w, y
        points[5], points[6], points[7], points[8] = x + w, y + h, x, y + h
    end
    if mode == 'fill' then
        fillPolygon(points)
    else
        polyline(points, true)
    end
end

-- Draws a circle: mode 'fill' or 'line', centre x, y, radius, and the number of polygon segments
-- (default grows with the radius).
function G.circle(mode, x, y, radius, segments)
    State.requireReady()
    Batch.setBatchTexture(nil)
    segments = segments or math.max(8, math.floor(radius > 0 and math.sqrt(radius) * 4 or 8))
    local points = scratchPoints(math.floor(segments) * 2)
    for i = 0, segments - 1 do
        local angle = i / segments * math.pi * 2
        points[i * 2 + 1] = x + math.cos(angle) * radius
        points[i * 2 + 2] = y + math.sin(angle) * radius
    end
    if mode == 'fill' then
        fillPolygon(points)
    else
        polyline(points, true)
    end
end

-- Draws points of the current point size: points(x1, y1, x2, y2, ...) or points({ x, y, r, g, b, a,
-- ... }) with a colour per point.
function G.points(...)
    State.requireReady()
    local pts = { ... }
    if type(pts[1]) == 'table' then
        pts = pts[1]
    end
    Batch.setBatchTexture(nil)
    local half = S.pointSize * 0.5
    for i = 1, #pts - 1, 2 do
        local x, y = pts[i], pts[i + 1]
        triangle(x - half, y - half, x + half, y - half, x - half, y + half)
        triangle(x + half, y - half, x + half, y + half, x - half, y + half)
    end
end
