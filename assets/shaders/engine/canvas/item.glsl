#pragma language glsl3
// canvas_item program: Shader2D post effects and UI materials.
//
// COLOR starts as the sampled texel times the vertex colour. A Shader2D reads the picture of its
// parent (TEXTURE): SCREEN_UV addresses it (0..1 over the screen), UV is 0..1 inside the parent's
// rectangle, and `shaderAmount` (1 - transparency) blends the result with the untouched pixel.
// The built-ins are listed in composer/builtins.lua.
uniform highp float time;
uniform highp vec2 canvasSize;
uniform highp vec2 regionOrigin;
uniform highp vec2 regionExtent;
uniform float shaderAmount;
// The result never covers more than the parent's picture plus what is under it: where neither has
// pixels (the 3D render outside the effect's layer, empty screen) the effect leaves the canvas as
// it is, so an effect that writes opaque colours does not paint over the 3D render. `coverageFree`
// is true when the picture is opaque anyway (the World2D with the 3D render under its interface);
// `readsUnder` when the shader reads the picture under the parent (hint_screen_texture), which is
// then also `underTexture`.
uniform bool coverageFree;
uniform bool readsUnder;
uniform Image underTexture;
// The parent's corner radius in pixels (UICorner): the picture under the parent only counts inside
// the parent's shape, so frosted glass on an empty rounded panel keeps its corners.
uniform highp float regionRadius;
// linear_depth() for the 3D render under the effect.
#include "../chunks/linearDepth.glsl"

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
    if (!coverageFree) {
        float limit = base.a;
        if (readsUnder) {
            float under = Texel(underTexture, uv).a;
            float shape = 1.0;
            if (regionRadius > 0.0) {
                highp vec2 q = abs((UV - 0.5) * REGION_SIZE) - REGION_SIZE * 0.5 + regionRadius;
                highp float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - regionRadius;
                shape = clamp(0.5 - d, 0.0, 1.0);
            }
            // The parent's own pixels always count (children may overflow its corners).
            limit = max(base.a, min(1.0 - (1.0 - base.a) * (1.0 - under), shape));
        }
        if (result.a > limit) {
            // Premultiplied: scaling all four channels keeps the colour and lowers the coverage.
            result *= limit / result.a;
        }
    }
    return result;
#else
    return base;
#endif
}
#endif
