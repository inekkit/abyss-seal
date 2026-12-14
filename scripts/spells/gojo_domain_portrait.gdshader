shader_type canvas_item;
render_mode unshaded;

void fragment() {
	float row_y = fract(UV.y * 2.0);
	float bottom_fade = 1.0 - smoothstep(0.69, 0.95, row_y);
	vec3 cool_light = COLOR.rgb * vec3(0.94, 0.87, 1.16) + vec3(0.025, 0.012, 0.04);
	COLOR = vec4(cool_light, COLOR.a * bottom_fade);
}
