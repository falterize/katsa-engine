shader_type canvas_item;

uniform sampler2D previous : hint_history_texture;

// Half of the new picture (TEXTURE, the parent's picture), half of what this shader showed on the
// previous frame.
void fragment() {
    COLOR = mix(texture(previous, SCREEN_UV), texture(TEXTURE, SCREEN_UV), 0.5);
}
