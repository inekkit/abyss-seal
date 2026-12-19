shader_type canvas_item;

varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	// У каждой буквы в двух строках заголовка есть светлая ступенчатая кромка.
	float row = mod(floor(local_pos.y), 66.0);
	float band = floor(clamp((row - 8.0) / 54.0, 0.0, 1.0) * 6.0) / 6.0;
	vec3 face = mix(vec3(1.0, 0.99, 0.90), vec3(0.74, 0.54, 1.0), band);
	if (row < 14.0 || (row > 31.0 && row < 35.0)) {
		face = vec3(1.0, 0.97, 0.99);
	}
	COLOR.rgb = mix(COLOR.rgb, face, smoothstep(0.76, 0.90, COLOR.r));
}
