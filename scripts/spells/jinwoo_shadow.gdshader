shader_type canvas_item;
render_mode unshaded;

void fragment() {
	float value = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 spirit = mix(vec3(0.080, 0.034, 0.18), vec3(0.68, 0.57, 1.0), smoothstep(0.12, 0.87, value));
	COLOR = vec4(spirit, COLOR.a * 0.91);
}
