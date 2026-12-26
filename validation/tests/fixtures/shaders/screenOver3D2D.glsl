shader_type canvas_item;

// Reads the picture under the effect (the 3D render) through hint_screen_texture at SCREEN_UV and
// swaps red and blue.
uniform sampler2D screen : hint_screen_texture;

void fragment() {
    vec4 c = texture(screen, SCREEN_UV);
    COLOR = vec4(c.b, c.g, c.r, 1.0);
}
