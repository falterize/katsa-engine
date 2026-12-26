shader_type canvas_item;

// Deliberately broken (an unknown name): the interface must be drawn without this effect.
void fragment() {
    COLOR = vec4(missingName, 1.0);
}
