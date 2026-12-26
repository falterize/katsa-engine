shader_type sky;

// Deliberately broken (a type error): the world keeps its own background.
void fragment() {
    COLOR = 1;
}
