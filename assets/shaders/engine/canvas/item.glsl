#pragma language glsl3
// canvas_item program: Shader2D post effects and UI materials.
//
// COLOR starts as the sampled texel times the vertex colour. A Shader2D reads the composited
// scene canvas (TEXTURE): SCREEN_UV addresses it (0..1 over the screen), UV is 0..1 inside the
// node's rectangle, and `shaderAmount` (1 - shaderTransparency) blends the result with the
// untouched pixel. The built-ins are listed in composer/builtins.lua.
uniform highp float time;
uniform highp vec2 canvasSize;
uniform highp vec2 regionOrigin;
uniform highp vec2 regionExtent;
uniform float shaderAmount;
// False when the effect's shader layer does not reach the 3D render: the picture under the effect
// is the interface alone, and the result may cover no more than the interface did, so the 3D
// render around and behind the interface stays as it is.
uniform bool sceneUnder;
// Camera terms of the 3D render under the effect (projection[11], projection[12]) for linear_depth.
uniform highp vec2 depthRange;
uniform bool orthographic;

#ifdef STAGE_PIXEL
// View distance along the camera axis for a raw hint_depth_texture value (0..1).
highp float linear_depth(highp float raw) {
    highp float ndc = raw * 2.0 - 1.0;
    if (orthographic) {
        return (ndc - depthRange.y) / depthRange.x;
    }
    return depthRange.y / (ndc - depthRange.x);
}
#endif

#user_code

#ifdef STAGE_VERTEX
vec4 position(mat4 transformProjection, vec4 vertexPosition) {
#ifdef KATSA_USER_VERTEX
    highp vec2 VERTEX = vertexPosition.xy;
    highp vec2 SCREEN_UV = VaryingTexCoord.st;
    vec4 COLOR = VaryingColor;
    highp float TIME = time;
    KATSA_USER_VERTEX;
    vertexPosition.xy = VERTEX;
    VaryingTexCoord.st = SCREEN_UV;
    VaryingColor = COLOR;
#endif
    return transformProjection * vertexPosition;
}
#endif

#ifdef STAGE_PIXEL
vec4 effect(vec4 color, Image image, vec2 uv, vec2 screenPosition) {
    vec4 base = Texel(image, uv) * color;
#ifdef KATSA_USER_FRAGMENT
    highp vec4 FRAGCOORD = gl_FragCoord;
    highp vec2 SCREEN_UV = uv;
    highp vec2 SCREEN_PIXEL_SIZE = 1.0 / max(canvasSize, vec2(1.0));
    vec4 VERTEX_COLOR = color;
    highp float TIME = time;
    highp vec2 REGION_ORIGIN = regionOrigin;
    highp vec2 REGION_SIZE = max(regionExtent, vec2(1.0));
    highp vec2 UV = (SCREEN_UV / SCREEN_PIXEL_SIZE - REGION_ORIGIN) / REGION_SIZE;
    vec4 COLOR = base;
#define TEXTURE image
    KATSA_USER_FRAGMENT;
#undef TEXTURE
    vec4 result = mix(base, COLOR, shaderAmount);
    if (!sceneUnder && result.a > base.a) {
        // Premultiplied: scaling all four channels keeps the colour and lowers the coverage.
        result *= base.a / result.a;
    }
    return result;
#else
    return base;
#endif
}
#endif
