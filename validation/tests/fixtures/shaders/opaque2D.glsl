shader_type canvas_item;

// Paints opaque blue over the whole parent, whatever the picture there is.
void fragment() {
    COLOR = vec4(0.0, 0.0, 1.0, 1.0);
}
