shader_type canvas_item;

uniform sampler2D behind : hint_screen_texture;

// Reads the picture under the parent (so it may cover it) and paints opaque blue: frosted glass in
// its simplest form.
void fragment() {
    // step(-1.0, alpha) is always 1, but the compiler cannot drop the read.
    COLOR = vec4(0.0, 0.0, 1.0, 1.0) * step(-1.0, texture(behind, SCREEN_UV).a);
}
