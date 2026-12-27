shader_type spatial;

// Rotates the colour channels (red to green, green to blue, blue to red).
void fragment() {
    ALBEDO = ALBEDO.brg;
}
