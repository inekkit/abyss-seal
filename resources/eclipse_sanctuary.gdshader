shader_type canvas_item;
render_mode unshaded;

float hash(vec2 cell) {
	vec3 value = fract(vec3(cell.xyx) * 0.1031);
	value += dot(value, value.yzx + 33.33);
	return fract((value.x + value.y) * value.z);
}

float drifting_light(vec2 uv, vec2 density, float time, float drift) {
	vec2 grid = uv * density + vec2(-time * drift * 0.21, time * drift);
	vec2 cell = floor(grid);
	float seed = hash(cell);
	vec2 origin = mix(vec2(0.21), vec2(0.79), vec2(seed, hash(cell + 19.0)));
	origin.x += 0.06 * sin(time * 0.72 + seed * 31.0);
	vec2 delta = (fract(grid) - origin) / density;
	delta.y *= 0.5625;
	float glow = 1.0 - smoothstep(0.0004, 0.0032, length(delta));
	float flicker = 0.55 + 0.45 * sin(time * 0.83 + seed * 38.0);
	return glow * flicker * step(0.72, seed);
}

void fragment() {
	vec2 grid = vec2(640.0, 360.0);
	vec2 uv = (floor(UV * grid) + 0.5) / grid;
	float time = TIME;

	// Ripples begin below the shoreline and fade out before the foreground flowers.
	float lake = smoothstep(0.714, 0.765, uv.y) * (1.0 - smoothstep(0.92, 0.995, uv.y));
	lake *= smoothstep(0.055, 0.18, uv.x) * (1.0 - smoothstep(0.82, 0.945, uv.x));
	float ripple = sin(uv.y * 410.0 - time * 2.25 + sin(uv.x * 18.0 + time * 0.4) * 1.7);
	float cross_wave = sin(uv.y * 210.0 + uv.x * 30.0 + time * 1.25);
	vec2 shift = lake * vec2((ripple + cross_wave * 0.52) * 0.0019, cross_wave * 0.00065);
	vec4 art = texture(TEXTURE, clamp(uv + shift, vec2(0.0), vec2(1.0)));
	float shimmer = (0.055 * ripple + 0.025 * cross_wave) * lake;
	vec3 color = art.rgb * (1.0 + shimmer);

	// Pulse the painted corona without lighting up the center of the eclipse.
	vec2 eclipse = (uv - vec2(0.5, 0.175)) * vec2(1.0, 0.5625);
	float radius = length(eclipse);
	float halo = smoothstep(0.027, 0.037, radius) * (1.0 - smoothstep(0.052, 0.110, radius));
	float pulse = 0.5 + 0.5 * sin(time * 0.83);
	color += halo * pulse * vec3(0.048, 0.018, 0.076);

	float sides = smoothstep(0.09, 0.32, abs(uv.x - 0.5));
	float low_air = smoothstep(0.28, 0.60, uv.y) * (1.0 - smoothstep(0.91, 1.0, uv.y));
	float sparks = drifting_light(uv, vec2(8.0, 9.0), time, 0.15);
	sparks += drifting_light(uv + 0.15, vec2(13.0, 15.0), time, 0.26) * 0.56;
	color += sparks * sides * low_air * vec3(0.64, 0.34, 0.87);

	COLOR = vec4(color, art.a);
}
