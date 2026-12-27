shader_type canvas_item;
render_mode unshaded;

uniform sampler2D facets : source_color, filter_nearest, repeat_disable;
uniform float clock = 0.0;

void fragment() {
	vec4 mask = texture(TEXTURE, UV);
	// Та же граница, что у маски скольжения. На пустом снегу граней нет.
	float alpha = smoothstep(0.36, 0.64, mask.a);
	if (alpha <= 0.0) {
		discard;
	}
	vec3 ice = texture(facets, UV).rgb;
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	// Рассеянный свет играет внутри кристаллов, сами грани остаются на месте.
	float light = sin(p.x * 0.043 + p.y * 0.029 + clock * 1.4 + ice.g * 3.0);
	float crystal = smoothstep(0.24, 0.86, ice.g);
	ice += vec3(0.06, 0.20, 0.22) * crystal * (0.32 + 0.68 * light);
	// Оставляем снежные наносы на кромке и тонируем их под снег арены.
	float snow = smoothstep(0.01, 0.095, mask.b - mask.g) * smoothstep(0.25, 0.65, mask.r);
	snow += smoothstep(0.72, 0.97, mask.r) * (1.0 - snow);
	vec3 frost = mix(vec3(0.27, 0.37, 0.59), vec3(0.74, 0.81, 1.0), mask.r * mask.r);
	// Смешиваем кромку со снегом, чтобы вокруг наносов не было тёмной каймы.
	vec2 d = TEXTURE_PIXEL_SIZE * 10.0;
	float rim = min(min(texture(TEXTURE, UV + vec2(d.x, 0.0)).a, texture(TEXTURE, UV - vec2(d.x, 0.0)).a),
	                min(texture(TEXTURE, UV + vec2(0.0, d.y)).a, texture(TEXTURE, UV - vec2(0.0, d.y)).a));
	float edge = 1.0 - smoothstep(0.09, 1.0, rim);
	vec3 fringe = mix(vec3(0.38, 0.52, 0.74), frost, 0.42);
	ice = mix(ice, fringe, edge * 0.82);
	COLOR = vec4(mix(ice, frost, snow), alpha * (1.0 - edge * 0.50));
}
