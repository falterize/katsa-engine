shader_type canvas_item;

// Shows a texture of its own (a uniform, not the screen) in the left half of the node.
uniform sampler2D pattern : filter_nearest;

void fragment() {
    if (UV.x < 0.5) {
        COLOR = texture(pattern, vec2(0.5));
    }
}
