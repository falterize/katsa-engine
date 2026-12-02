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
    local gl = require('source.katsa.graphics.core').gl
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
    self:check(g > 0.9 and r < 0.1, 'The shader draws with the latest uniform values')
    katsa.graphics.setShader()
end

return Module
