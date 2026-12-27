shader_type canvas_item;
render_mode unshaded;

varying vec4 actor_tint;

void vertex() {
	actor_tint = COLOR;
}

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	// Сохраняем тёмный силуэт, а броню и складки одежды переводим в холодную палитру.
	float luma = dot(pixel.rgb, vec3(0.30, 0.57, 0.13));
	vec3 glacier = mix(vec3(0.025, 0.039, 0.13), vec3(0.23, 0.55, 0.82), smoothstep(0.08, 0.65, luma));
	glacier = mix(glacier, vec3(0.86, 1.0, 1.0), smoothstep(0.59, 0.97, luma));
	float chroma = max(max(pixel.r, pixel.g), pixel.b) - min(min(pixel.r, pixel.g), pixel.b);
	// Сохраняем различия цветов школ магов, слаймов и огненного оружия.
	float strength = mix(0.76, 0.35, smoothstep(0.18, 0.65, chroma));
	vec3 body = mix(pixel.rgb, glacier, strength);
	float above = texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y * 2.0)).a;
	float snow = (1.0 - above) * smoothstep(0.09, 0.38, luma);
	body = mix(body, vec3(0.72, 0.94, 1.0), snow * 0.84);
	COLOR = vec4(body, pixel.a) * actor_tint;
}
