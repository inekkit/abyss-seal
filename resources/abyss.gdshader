shader_type canvas_item;
render_mode unshaded;


uniform float phase_offset = 0.0;


float hash(vec2 cell) {
	vec3 seed = fract(vec3(cell.xyx) * 0.1031);
	seed += dot(seed, seed.yzx + 33.33);
	return fract((seed.x + seed.y) * seed.z);
}

float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = fract(point);
	blend = blend * blend * (3.0 - 2.0 * blend);
	return mix(
		mix(hash(cell), hash(cell + vec2(1.0, 0.0)), blend.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), blend.x),
		blend.y
	);
}

void fragment() {
	vec2 uv = fract(UV * vec2(4.0, 3.0));
	vec4 stone = texture(TEXTURE, UV);
	float relief = dot(stone.rgb, vec3(0.2126, 0.7152, 0.0722));

	vec3 darkness = vec3(0.014, 0.009, 0.024);
	vec3 basalt = mix(vec3(0.063, 0.039, 0.091), vec3(0.268, 0.197, 0.335), smoothstep(0.035, 0.32, relief));
	basalt += smoothstep(0.26, 0.47, relief) * vec3(0.13, 0.09, 0.17);
	vec3 color = mix(darkness, basalt, smoothstep(0.021, 0.093, relief));

	float time = TIME + phase_offset;
	vec2 flow = uv * vec2(6.2, 9.5) + vec2(time * 0.12, time * 0.56);
	float curl = noise(flow * 0.53);
	float clouds = noise(flow + vec2(curl * 1.8, curl * 1.3)) * 0.72 + noise(flow * 2.05) * 0.28;

	// The old ember pixels mark recesses in the rock. Light them in the arena's palette.
	float veins = smoothstep(0.008, 0.095, stone.r - stone.b);
	color += veins * (0.34 + clouds * 0.54) * vec3(0.48, 0.103, 0.45);

	float open_shaft = 1.0 - smoothstep(0.025, 0.118, relief);
	float interior = smoothstep(0.09, 0.27, uv.y) * (1.0 - smoothstep(0.89, 0.98, uv.y));
	float ribbons = smoothstep(0.40, 0.81, clouds) * open_shaft * interior;
	vec3 vapour = mix(vec3(0.21, 0.045, 0.38), vec3(0.41, 0.079, 0.37), curl);
	color += vapour * ribbons * 0.79;

	COLOR = vec4(color, stone.a);
}
