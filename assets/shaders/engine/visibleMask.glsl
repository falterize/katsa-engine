#pragma language glsl3
// Where some objects of a finished 3D frame are the visible surface: they are drawn again, white,
// against that frame's own depth (graphics/pipeline/depthPrepass.lua, Prepass.drawVisible). The
// main pass computes the same positions in another order, so a small pull towards the camera keeps
// rounding from failing the depth test; a surface closer than that in front of them still hides them.
#ifdef STAGE_VERTEX
#include "./chunks/mesh.glsl"
uniform highp mat4 viewProjection;

vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    highp vec4 localPosition = vertexPosition;
    if (skinEnabled) {
        localPosition = meshSkinMatrix() * localPosition;
    }
    highp vec4 clip = viewProjection * (meshModelMatrix() * localPosition);
    clip.z -= 0.00002 * clip.w;
    return clip;
}
#endif

#ifdef STAGE_PIXEL
vec4 effect(vec4 color, Image image, vec2 uv, vec2 screenPosition) {
    return vec4(1.0);
}
#endif
