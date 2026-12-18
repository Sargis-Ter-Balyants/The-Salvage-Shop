shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec4 light_color : source_color = vec4(1.0, 0.75, 0.49, 0.12);
uniform bool shaft = false;

void fragment() {
	vec2 offset = UV * 2.0 - 1.0;
	float edge = max(0.0, 1.0 - abs(offset.x));
	float falloff = (1.0 - smoothstep(0.06, 1.0, length(offset))) * light_color.a;
	if (shaft) {
		falloff = pow(edge, 2.0) * (1.0 - smoothstep(0.02, 1.0, UV.y)) * light_color.a;
	}
	ALBEDO = light_color.rgb;
	ALPHA = falloff;
}
