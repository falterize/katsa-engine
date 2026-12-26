shader_type canvas_item;

// A full-screen pass over the 3D picture, driven from Lua every frame (scripts/fx/screenFx.lua):
//   speed       radial zoom blur toward the screen edges (sprinting, falling, recoil)
//   aberration  red/blue split that grows toward the edges (shots, landings)
//   flash       a short warm wash (muzzle flash)
//   vignette    darkening of the corners
//   retro       0..1 blend of a PS1 look: reduced colour depth with ordered dithering
uniform float speed : hint_range(0.0, 1.0) = 0.0;
uniform float aberration : hint_range(0.0, 1.0) = 0.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform float vignette : hint_range(0.0, 1.0) = 0.25;
uniform float retro : hint_range(0.0, 1.0) = 0.0;
uniform float pulse : hint_range(0.0, 1.0) = 0.0;

float bayer(vec2 p) {
    int x = int(mod(p.x, 4.0));
    int y = int(mod(p.y, 4.0));
    int index = x + y * 4;
    float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
    return m[index] / 16.0;
}

void fragment() {
    // Retro: snap the picture to a coarse pixel grid (about 426 x 240), like a PS1 frame buffer.
    vec2 grid = vec2(426.0, 240.0);
    vec2 uv = mix(UV, (floor(UV * grid) + 0.5) / grid, retro);
    vec2 center = uv - vec2(0.5);
    float dist = length(center);

    // Radial blur: several taps pulled toward the center, strongest at the edges.
    vec3 color = vec3(0.0);
    float blur = speed * 0.06 * smoothstep(0.1, 0.8, dist);
    float split = aberration * 0.012 * (0.35 + dist);
    const int TAPS = 7;
    for (int i = 0; i < TAPS; i++) {
        float t = float(i) / float(TAPS - 1);
        vec2 p = uv - center * blur * t;
        vec2 shift = center * split;
        color.r += Texel(TEXTURE, p + shift).r;
        color.g += Texel(TEXTURE, p).g;
        color.b += Texel(TEXTURE, p - shift).b;
    }
    color /= float(TAPS);

    // Muzzle flash wash and a punch of contrast on every shot.
    color += vec3(1.0, 0.72, 0.38) * flash * 0.4 * (1.0 - dist);
    color = (color - 0.5) * (1.0 + pulse * 0.25) + 0.5;

    // Retro: quantise and dither.
    if (retro > 0.0) {
        float d = (bayer(FRAGCOORD.xy) - 0.5) / 32.0;
        vec3 q = floor((color + d) * 31.0 + 0.5) / 31.0;
        color = mix(color, q, retro);
    }

    float v = smoothstep(0.35, 0.95, dist * 1.25);
    color *= 1.0 - v * vignette;
    COLOR = vec4(color, 1.0) * VERTEX_COLOR;
}
