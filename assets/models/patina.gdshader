shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 pigment : source_color = vec4(1.0);
uniform float metallicness = 0.0;
uniform float smoothness = 0.25;
uniform float wood_grain = 0.0;
uniform float service_wear = 1.0;
uniform float glow = 0.0;
instance uniform float restoration : hint_range(0.0, 1.0) = 1.0;

instance uniform vec4 restored_patch = vec4(0.0);
instance uniform float patch_strength : hint_range(0.0, 1.0) = 0.0;

varying vec3 part_position;
varying vec3 world_position;

float material_noise(vec3 q) {
	vec3 p = fract(q * 0.3183099 + vec3(0.133, 0.37, 0.73));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void vertex() {
	part_position = VERTEX;
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 p = part_position;
	float speckle = material_noise(floor(p * 120.0));
	float warp = sin(p.z * 9.0 + p.x * 5.0) * 0.9 + sin(p.z * 22.0 - p.y * 3.0) * 0.3;
	float grain = sin(p.y * 140.0 + p.x * 130.0 + warp) * 0.5 + 0.5;
	float density = sin(p.y * 20.0 - p.x * 13.0) * sin(p.z * 17.0 + p.x * 9.0);
	float dirt = smoothstep(-0.35, 0.65, density + speckle * 0.25);
	float scratch = smoothstep(0.96, 0.998, material_noise(floor(vec3(p.x * 38.0, p.y * 210.0, p.z * 31.0))));
	float patch = (1.0 - smoothstep(0.0, restored_patch.w + 0.0001, distance(world_position, restored_patch.xyz))) * patch_strength;
	float restored_amount = mix(restoration, 1.0, patch);
	float weathering = (1.0 - restored_amount) * service_wear;
	vec3 finished = pigment.rgb * (1.0 + (speckle - 0.5) * 0.08 + (grain - 0.5) * wood_grain * 0.25);
	vec3 patina = mix(vec3(0.034, 0.024, 0.016), vec3(0.31, 0.092, 0.032), metallicness);
	vec3 faded = mix(finished * vec3(0.72, 0.69, 0.62), patina, dirt * 0.68);
	faded = mix(faded, vec3(0.43, 0.28, 0.15), scratch * 0.26);
	ALBEDO = mix(finished, faded, weathering);
	ROUGHNESS = clamp(1.0 - smoothness + weathering * 0.23, 0.1, 1.0);
	METALLIC = metallicness * (1.0 - weathering * dirt * 0.55);
	EMISSION = pigment.rgb * glow * restoration;
}
