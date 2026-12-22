shader_type canvas_item;
render_mode blend_mix;

uniform float pigment_strength : hint_range(0.0, 0.25) = 0.075;
uniform float ink_strength : hint_range(0.0, 1.0) = 0.30;
uniform float colour_bands : hint_range(3.0, 24.0) = 11.0;
uniform float paper_scale : hint_range(1.0, 900.0) = 420.0;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void fragment() {
    vec4 base = texture(TEXTURE, UV);
    vec2 px = TEXTURE_PIXEL_SIZE * 1.45;
    vec3 n = texture(TEXTURE, UV + vec2(px.x, 0.0)).rgb;
    vec3 s = texture(TEXTURE, UV - vec2(px.x, 0.0)).rgb;
    vec3 e = texture(TEXTURE, UV + vec2(0.0, px.y)).rgb;
    vec3 w = texture(TEXTURE, UV - vec2(0.0, px.y)).rgb;
    float edge = max(max(length(base.rgb - n), length(base.rgb - s)), max(length(base.rgb - e), length(base.rgb - w)));
    float ink = smoothstep(0.075, 0.27, edge) * ink_strength;
    vec3 painted = floor(base.rgb * colour_bands + 0.5) / colour_bands;
    float grain = hash21(floor(UV * paper_scale) + floor(TIME * 0.3)) - 0.5;
    float wash = (hash21(floor(UV * (paper_scale * 0.13))) - 0.5) * 0.035;
    painted += vec3((grain * pigment_strength) + wash);
    painted = mix(painted, painted * vec3(0.48, 0.47, 0.43), ink);
    COLOR = vec4(clamp(painted, 0.0, 1.0), base.a);
}
