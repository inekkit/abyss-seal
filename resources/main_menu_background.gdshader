shader_type canvas_item;
render_mode unshaded;

float stroke(float distance, float width, float feather) {
	return 1.0 - smoothstep(width, width + feather, abs(distance));
}

float hash(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 screen = UV - 0.5;
	screen.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;

	vec3 color = vec3(0.031, 0.041, 0.083);
	float blue_glow = exp(-3.8 * length(screen + vec2(0.52, 0.12)));
	float purple_glow = exp(-3.2 * length(screen - vec2(0.51, 0.10)));
	color += blue_glow * vec3(0.055, 0.104, 0.214);
	color += purple_glow * vec3(0.178, 0.079, 0.231);

	// Концентрические линии выходят за границы меню с обеих сторон.
	float radius = length(screen);
	float angle = atan(screen.y, screen.x + 0.00001);
	float rings = stroke(radius - 0.390, 0.0007, 0.0016);
	rings += stroke(radius - 0.411, 0.0006, 0.0015) * 0.5;
	rings += stroke(radius - 0.453, 0.0007, 0.0016) * 0.65;
	float ticks = step(0.88, cos(angle * 64.0)) * stroke(radius - 0.431, 0.005, 0.003);
	float spokes = stroke(cos(angle * 4.0), 0.001, 0.005);
	spokes *= smoothstep(0.453, 0.465, radius) * (1.0 - smoothstep(0.53, 0.60, radius));
	color += (rings + ticks * 0.6 + spokes * 0.55) * vec3(0.11, 0.089, 0.18);

	vec2 grid = screen * 32.0;
	vec2 cell = floor(grid);
	float seed = hash(cell);
	vec2 offset = mix(vec2(0.2), vec2(0.8), vec2(seed, hash(cell + 18.0)));
	float spark = 1.0 - smoothstep(0.018, 0.066, length(fract(grid) - offset));
	float twinkle = 0.70 + 0.30 * sin(TIME * 0.85 + seed * 43.0);
	color += spark * step(0.83, seed) * twinkle * vec3(0.46, 0.35, 0.64);

	COLOR = vec4(color, 1.0);
}
