shader_type canvas_item;
render_mode unshaded;
uniform vec2 center = vec2(0.5);
uniform float aspect = 1.78;

void fragment() {
	vec2 offset = (UV - center) * vec2(aspect, 1.0);
	float d = length(offset);
	float edge = smoothstep(0.28, 0.61, d);
	float halo = 1.0 - smoothstep(0.0, 0.16, abs(d - 0.44));
	COLOR = vec4(vec3(0.023, 0.016, 0.065) + vec3(0.13, 0.05, 0.19) * halo, edge * 0.78 * COLOR.a);
}
