-- Camera uniforms every spatial program may declare (see docs/manual/shaders/02-built-ins.md).
local CameraUniforms = {}

local size = {}
local range = {}

-- depthRange and orthographic: what chunks/linearDepth.glsl needs to turn a depth value back into
-- a view distance (post passes, Shader2D and spatial programs alike).
function CameraUniforms.sendDepth(shader, camera)
    if shader:hasUniform('depthRange') then
        range[1], range[2] = camera.projection[11], camera.projection[12]
        shader:send('depthRange', range)
    end
    if shader:hasUniform('orthographic') then
        shader:send('orthographic', camera.orthographic == true)
    end
end

-- viewProjection, viewMatrix, projectionMatrix, cameraPosition, viewportSize (pixels) and the
-- depth terms.
function CameraUniforms.send(shader, camera, width, height)
    if shader:hasUniform('viewProjection') then
        shader:send('viewProjection', 'row', camera.viewProjection)
    end
    if shader:hasUniform('viewMatrix') then
        shader:send('viewMatrix', 'row', camera.view)
    end
    if shader:hasUniform('projectionMatrix') then
        shader:send('projectionMatrix', 'row', camera.projection)
    end
    if shader:hasUniform('cameraPosition') then
        shader:send('cameraPosition', camera.worldPosition or camera.position)
    end
    if shader:hasUniform('viewportSize') then
        size[1], size[2] = width, height
        shader:send('viewportSize', size)
    end
    CameraUniforms.sendDepth(shader, camera)
end

return CameraUniforms
