shader_type canvas_item;

// Paints the screen position: red grows to the right, green grows downward (0..1 over the screen).
void fragment() {
    COLOR = vec4(SCREEN_UV, 0.0, 1.0);
}
