shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.49, 0.25, 0.13, 1.0);
uniform vec4 grain_color : source_color = vec4(0.24, 0.11, 0.055, 1.0);
uniform float grain_strength = 0.27;
uniform float roughness_value = 0.75;
uniform float direction = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 local = fract(p);
	vec2 curve = local * local * (3.0 - 2.0 * local);
	return mix(
		mix(hash(cell), hash(cell + vec2(1.0, 0.0)), curve.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), curve.x),
		curve.y
	);
}

void fragment() {
	vec2 xy = mix(UV, UV.yx, direction);
	float bend = noise(vec2(xy.x * 2.4, xy.y * 8.0)) * 0.16;
	vec2 rings = vec2(xy.x * 4.1, (xy.y + bend) * 46.0);
	float fiber = noise(rings) * 0.66 + noise(rings * 3.2) * 0.34;
	float antialias = 1.0 - smoothstep(0.005, 0.020, max(fwidth(xy.x), fwidth(xy.y)));
	float soft_rings = 0.5 + antialias * 0.5 * sin((xy.y + bend * 0.55) * 147.0);
	float wear = noise(xy * vec2(7.0, 34.0));
	float edge = sin(xy.y * 11.0 + bend * 5.0) * 0.5 + 0.5;
	fiber = mix(0.47, fiber, 0.52 + antialias * 0.48);
	ALBEDO = mix(base_color.rgb, grain_color.rgb, grain_strength * (fiber * 0.7 + soft_rings * 0.18 + edge * 0.12));
	ALBEDO *= 0.94 + wear * 0.12;
	ROUGHNESS = roughness_value + fiber * 0.09;
}
