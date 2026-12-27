shader_type canvas_item;

// Turns the red channel full on (premultiplied: red equals the coverage).
void fragment() {
    COLOR.r = COLOR.a;
}
