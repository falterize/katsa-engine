// Puts back the pixels of the 3D objects a World2D effect skipped (ui/drawing/compositor.lua):
// `mask` is white where one of them is the visible surface of the 3D frame `background`, and
// `coverage` holds the interface painted over that frame. Where the interface covers them its
// processed colour stays; premultiplied output, blended over the effect's result.
uniform Image background;
uniform Image mask;

vec4 effect(vec4 color, Image coverage, vec2 uv, vec2 screenPosition) {
    float keep = Texel(mask, uv).r * (1.0 - Texel(coverage, uv).a);
    return Texel(background, uv) * keep;
}
