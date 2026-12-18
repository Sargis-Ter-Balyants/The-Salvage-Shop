shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform float daylight : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 st = UV;
	vec3 sky = mix(vec3(0.89, 0.65, 0.37), vec3(0.40, 0.67, 0.70), 1.0 - st.y);
	float sun = smoothstep(0.153, 0.147, length((st - vec2(0.37, 0.43)) * vec2(1.53, 1.0)));
	sky = mix(sky, vec3(1.0, 0.83, 0.50), sun * 0.85);
	float ridge = 0.63 + sin(st.x * 11.6) * 0.052 + sin(st.x * 19.3) * 0.022;
	float hedge = 0.79 + sin(st.x * 29.0) * 0.063 + sin(st.x * 93.0) * 0.014;
	sky = mix(sky, vec3(0.39, 0.53, 0.43), smoothstep(ridge - 0.008, ridge + 0.008, st.y));
	sky = mix(sky, vec3(0.22, 0.34, 0.25), smoothstep(hedge - 0.014, hedge + 0.014, st.y));
	ALBEDO = mix(sky * vec3(0.43, 0.56, 0.77), sky, daylight);
}
