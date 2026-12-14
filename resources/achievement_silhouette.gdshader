shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec4 icon = texture(TEXTURE, UV);
	float brightness = max(icon.r, max(icon.g, icon.b));
	float shape = smoothstep(0.075, 0.21, brightness) * icon.a;
	vec3 shadow = mix(vec3(0.115, 0.076, 0.16), vec3(0.043, 0.033, 0.066), shape);
	COLOR = vec4(shadow, 1.0);
}
