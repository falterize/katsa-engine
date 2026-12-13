-- Uniform and vertex attribute caches: identical state is not sent to GL twice, changed state is.
local Module = {}

function Module.run(self)
    local shader = katsa.graphics.newShader([[
uniform vec4 tint;
uniform float amount;
vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) {
    return vec4(tint.rgb * amount, 1.0);
}]])
    katsa.graphics.setShader(shader)
    shader:send('tint', { 1, 0, 0, 1 })
    shader:send('amount', 1)
    local gl = require('source.katsa.graphics.gl.core').gl
    local calls = 0
    local raw4, raw1 = gl.glUniform4fv, gl.glUniform1fv
    gl.glUniform4fv = function(...)
        calls = calls + 1
        return raw4(...)
    end
    gl.glUniform1fv = function(...)
        calls = calls + 1
        return raw1(...)
    end
    shader:send('tint', { 1, 0, 0, 1 })
    shader:send('amount', 1)
    self:check(calls == 0, 'Sending the same uniform values again makes no GL call')
    shader:send('tint', { 0, 1, 0, 1 })
    shader:send('amount', 0.5)
    self:check(calls == 2, 'Changed uniform values reach GL')
    gl.glUniform4fv, gl.glUniform1fv = raw4, raw1

    -- Drawing after a change must show the new value (a stale cache would keep the old colour).
    local canvas = katsa.graphics.newCanvas(8, 8)
    katsa.graphics.setCanvas(canvas)
    katsa.graphics.clear(0, 0, 0, 1)
    shader:send('tint', { 0, 1, 0, 1 })
    shader:send('amount', 1)
    katsa.graphics.rectangle('fill', 0, 0, 8, 8)
    katsa.graphics.setCanvas()
    local r, g = canvas:newImageData():getPixel(4, 4)
    local note = ''
    if not (g > 0.9 and r < 0.1) then
        -- Diagnostic for drivers where the custom shader draws nothing: does the canvas work at all?
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.setShader()
        katsa.graphics.setColor(1, 1, 1, 1)
        katsa.graphics.rectangle('fill', 0, 0, 8, 8)
        katsa.graphics.setCanvas()
        local wr = canvas:newImageData():getPixel(4, 4)
        local err = require('source.katsa.graphics.gl.core').gl.glGetError()
        note = ' default shader red=' .. wr .. ' glError=' .. tostring(err)
        local plain = katsa.graphics.newShader(
            'vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) { return vec4(0.0, 1.0, 0.0, 1.0); }'
        )
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.setShader(plain)
        katsa.graphics.rectangle('fill', 0, 0, 8, 8)
        katsa.graphics.setShader()
        katsa.graphics.setCanvas()
        local _, constantGreen = canvas:newImageData():getPixel(4, 4)
        note = note .. ' constant shader green=' .. constantGreen
        local function probe(code, name, ...)
            local probeShader = katsa.graphics.newShader(code)
            katsa.graphics.setCanvas(canvas)
            katsa.graphics.clear(0, 0, 0, 1)
            katsa.graphics.setShader(probeShader)
            probeShader:send(name, ...)
            katsa.graphics.rectangle('fill', 0, 0, 8, 8)
            katsa.graphics.setShader()
            katsa.graphics.setCanvas()
            local _, green = canvas:newImageData():getPixel(4, 4)
            return green
        end
        local function sequence(hooked)
            local code = 'uniform vec4 tint;\nuniform float amount;\n'
                .. 'vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) { return '
                .. 'vec4(tint.rgb * amount, 1.0); }'
            local seq = katsa.graphics.newShader(code)
            katsa.graphics.setShader(seq)
            seq:send('tint', { 1, 0, 0, 1 })
            seq:send('amount', 1)
            local core = require('source.katsa.graphics.gl.core').gl
            local f4, f1 = core.glUniform4fv, core.glUniform1fv
            if hooked then
                core.glUniform4fv = function(...)
                    return f4(...)
                end
                core.glUniform1fv = function(...)
                    return f1(...)
                end
            end
            seq:send('tint', { 0, 1, 0, 1 })
            seq:send('amount', 0.5)
            core.glUniform4fv, core.glUniform1fv = f4, f1
            katsa.graphics.setCanvas(canvas)
            katsa.graphics.clear(0, 0, 0, 1)
            seq:send('tint', { 0, 1, 0, 1 })
            seq:send('amount', 1)
            katsa.graphics.rectangle('fill', 0, 0, 8, 8)
            katsa.graphics.setShader()
            katsa.graphics.setCanvas()
            local _, green = canvas:newImageData():getPixel(4, 4)
            return green
        end
        note = note .. ' plain sequence=' .. sequence(false) .. ' hooked sequence=' .. sequence(true)
        local function variant(name, steps, code)
            code = code
                or ('uniform vec4 tint;\n'
                    .. 'vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) { return '
                    .. 'vec4(tint.rgb, 1.0); }')
            local v = katsa.graphics.newShader(code)
            local ops = {
                canvas = function()
                    katsa.graphics.setCanvas(canvas)
                end,
                clear = function()
                    katsa.graphics.clear(0, 0, 0, 1)
                end,
                use = function()
                    katsa.graphics.setShader(v)
                end,
                green = function()
                    v:send('tint', { 0, 1, 0, 1 })
                end,
                blue = function()
                    v:send('tint', { 0, 0, 1, 1 })
                end,
                one = function()
                    v:send('amount', 1)
                end,
                half = function()
                    v:send('amount', 0.5)
                end,
                draw = function()
                    katsa.graphics.rectangle('fill', 0, 0, 8, 8)
                end,
            }
            for step in steps:gmatch('%S+') do
                ops[step]()
            end
            katsa.graphics.setShader()
            katsa.graphics.setCanvas()
            local _, green = canvas:newImageData():getPixel(4, 4)
            return name .. '=' .. green .. ' '
        end
        note = note
            .. variant('A', 'canvas clear use green green draw')
            .. variant('B', 'use green canvas clear draw')
            .. variant('C', 'use blue green canvas clear draw')
            .. variant('D', 'canvas clear use blue green draw')
            .. variant('E', 'use green canvas clear green draw')
            .. variant('F', 'use green canvas draw')
        local two = 'uniform vec4 tint;\nuniform float amount;\n'
            .. 'vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) { return '
            .. 'vec4(tint.rgb * amount, 1.0); }'
        note = note
            .. variant('G', 'canvas clear use green one draw', two)
            .. variant('H', 'use green one canvas clear draw', two)
            .. variant('I', 'use green one green half canvas clear green one draw', two)
            .. variant('J', 'canvas clear use green half one draw', two)
            .. variant('K', 'use green half canvas clear one draw', two)
            .. variant('L', 'use green one half canvas clear one draw', two)
        local function body(expression, order)
            local decl = order == 'swap' and 'uniform float amount;\nuniform vec4 tint;\n'
                or 'uniform vec4 tint;\nuniform float amount;\n'
            return decl
                .. 'vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) { '
                .. expression
                .. ' }'
        end
        note = note
            .. variant('M', 'canvas clear use green one draw', body('return vec4(tint.r, tint.g * amount, tint.b, 1.0);'))
            .. variant('N', 'canvas clear use green one draw', body('vec3 c = tint.rgb * amount; return vec4(c, 1.0);'))
            .. variant('O', 'canvas clear use green one draw', body('return vec4(tint.rgb * amount, 1.0);', 'swap'))
            .. variant('P', 'canvas clear use green one draw', body('return vec4(tint.rgb, 1.0) * amount;'))
            .. variant('Q', 'canvas clear use green one draw', body('return vec4(tint.rgb + amount - 1.0, 1.0);'))
        local head = 'vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) { return '
        note = note
            .. ' float uniform green='
            .. probe('uniform float amount;\n' .. head .. 'vec4(0.0, amount, 0.0, 1.0); }', 'amount', 1)
            .. ' vec4 uniform green='
            .. probe('uniform vec4 tint;\n' .. head .. 'vec4(tint.rgb, 1.0); }', 'tint', { 0, 1, 0, 1 })
    end
    self:check(
        g > 0.9 and r < 0.1,
        'The shader draws with the latest uniform values (r=' .. r .. ', g=' .. g .. note .. ')'
    )
    katsa.graphics.setShader()

    -- Meshes keep a vertex array object per shader: a changed vertex map, a disabled attribute and
    -- a new vertex colour must all show up in the next draw.
    local mesh = katsa.graphics.newMesh({
        { 'VertexPosition', 'float', 2 },
        { 'VertexColor', 'byte', 4 },
    }, {
        { 0, 0, 255, 0, 0, 255 },
        { 4, 0, 255, 0, 0, 255 },
        { 0, 8, 255, 0, 0, 255 },
        { 4, 8, 0, 0, 255, 255 },
        { 8, 0, 0, 0, 255, 255 },
        { 8, 8, 0, 0, 255, 255 },
    }, 'triangles', 'dynamic')
    local function render()
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.draw(mesh)
        katsa.graphics.setCanvas()
        return canvas:newImageData()
    end
    mesh:setVertexMap({ 1, 2, 3 })
    local image = render()
    self:check(
        image:getPixel(1, 4) > 0.9 and image:getPixel(6, 4) < 0.1,
        'A mesh draws its first vertex map'
    )
    mesh:setVertexMap({ 4, 5, 6 })
    image = render()
    self:check(
        image:getPixel(1, 4) < 0.1 and select(3, image:getPixel(6, 4)) > 0.9,
        'A new vertex map is drawn after the first draw'
    )
    mesh:setAttributeEnabled('VertexColor', false)
    image = render()
    self:check(image:getPixel(6, 4) > 0.9, 'A disabled colour attribute falls back to white')

    -- A uniform array sent with fewer values than before (skinned models with different bone
    -- counts) reuses the cache: a later larger send must still upload every changed value.
    local bones = katsa.graphics.newShader([[
uniform vec4 bone[4];
vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) {
    return bone[0] + bone[3];
}]])
    katsa.graphics.setShader(bones)
    local counts = 0
    local raw = gl.glUniform4fv
    gl.glUniform4fv = function(...)
        counts = counts + 1
        return raw(...)
    end
    local function row(v)
        return { v, v, v, v }
    end
    bones:send('bone', row(1), row(2), row(3), row(4))
    bones:send('bone', row(1), row(2))
    local after = counts
    bones:send('bone', row(1), row(2))
    self:check(counts == after, 'A smaller array sent again is not uploaded twice')
    bones:send('bone', row(1), row(2), row(3), row(5))
    self:check(counts == after + 1, 'Growing back to the larger array uploads the changed tail')
    bones:send('bone', row(1), row(2), row(3), row(5))
    self:check(counts == after + 1, 'The larger array sent again is not uploaded twice')
    gl.glUniform4fv = raw
    katsa.graphics.setShader()

    -- Instanced draws attach and detach attributes every frame; the records are reused.
    local base = katsa.graphics.newMesh(
        { { 'VertexPosition', 'float', 2 } },
        { { 0, 0 } },
        'points'
    )
    local extra = katsa.graphics.newMesh({ { 'Offset', 'float', 2 } }, { { 1, 1 } }, 'points')
    base:attachAttribute('Offset', extra, 'perinstance')
    self:check(base:detachAttribute('Offset'), 'Detaching an attached attribute reports it')
    self:check(not base:detachAttribute('Offset'), 'Detaching it again reports nothing to detach')
    base:attachAttribute('Offset', extra, 'perinstance')
    self:check(
        base:isAttributeEnabled('Offset'),
        'An attribute attached again after a detach is usable'
    )
    local ok, message = pcall(base.attachAttribute, base, 'Offset', extra, 'sideways')
    self:check(
        not ok and tostring(message):find('Invalid vertex attribute step: sideways', 1, true),
        'A wrong attribute step keeps its error message'
    )

    -- A grown instance buffer replaces a released one, and the driver may hand out the same buffer
    -- id again: the vertex array cached for the old buffer must not be reused for the new one
    -- (instances past the eighth of a Mesh3D group stopped moving and disappeared).
    local instanced = katsa.graphics.newShader([[
#pragma language glsl3
#ifdef STAGE_VERTEX
attribute vec2 Offset;
vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    return transformProjection * (vertexPosition + vec4(Offset, 0.0, 0.0));
}
#endif
#ifdef STAGE_PIXEL
vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) {
    return vec4(1.0);
}
#endif]])
    local quad = katsa.graphics.newMesh({ { 'VertexPosition', 'float', 2 } }, {
        { 0, 0 },
        { 2, 0 },
        { 0, 2 },
        { 2, 0 },
        { 0, 2 },
        { 2, 2 },
    }, 'triangles')
    local function lit()
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.setShader(instanced)
        katsa.graphics.drawInstanced(quad, 1)
        katsa.graphics.setShader()
        katsa.graphics.setCanvas()
        local data = canvas:newImageData()
        return data:getPixel(1, 1) > 0.9, data:getPixel(5, 5) > 0.9
    end
    local offsets = katsa.graphics.newMesh({ { 'Offset', 'float', 2 } }, { { 0, 0 } }, 'points')
    quad:attachAttribute('Offset', offsets, 'perinstance')
    local first = lit()
    offsets:release()
    offsets = katsa.graphics.newMesh({ { 'Offset', 'float', 2 } }, { { 4, 4 } }, 'points')
    quad:attachAttribute('Offset', offsets, 'perinstance')
    local atOrigin, moved = lit()
    self:check(
        first and moved and not atOrigin,
        'A replaced instance buffer is drawn, not its predecessor'
    )

    -- Closing an extra window waits for queued GL work first (llvmpipe threads still draw into it).
    local window = katsa.window.create(64, 48, { title = 'Settle' })
    katsa.graphics.rectangle('fill', 0, 0, 8, 8)
    self:check(pcall(window.close, window), 'An extra window closes right after drawing')
end

return Module
