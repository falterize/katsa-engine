shader_type canvas_item;

// UV inside the node in red and green, the screen position across in blue.
void fragment() {
    COLOR = vec4(UV, SCREEN_UV.x, 1.0);
}
