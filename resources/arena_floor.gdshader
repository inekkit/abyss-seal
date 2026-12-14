shader_type canvas_item;
render_mode unshaded;

uniform sampler2D landscape : source_color, filter_nearest, repeat_disable;
uniform vec2 scenery_size = vec2(3520.0, 2500.0);
uniform vec2 walkable_size = vec2(2920.0, 1920.0);
uniform vec2 art_floor_start = vec2(0.086, 0.135);
uniform vec2 art_floor_end = vec2(0.914, 0.875);
uniform bool show_lightning = true;
uniform float rock_sharpness : hint_range(0.0, 2.0) = 1.4;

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

vec2 landscape_uv(vec2 point, vec2 inner_half, vec2 outer_half) {
	vec2 inside_uv = mix(art_floor_start, art_floor_end, clamp(0.5 + point / (inner_half * 2.0), 0.0, 1.0));
	vec2 outer_range = outer_half - inner_half;
	vec2 before = art_floor_start * min(point + inner_half, vec2(0.0)) / outer_range;
	vec2 after = (1.0 - art_floor_end) * max(point - inner_half, vec2(0.0)) / outer_range;
	return inside_uv + before + after;
}

float segment_distance(vec2 point, vec2 first, vec2 second) {
	vec2 delta = second - first;
	float along = clamp(dot(point - first, delta) / dot(delta, delta), 0.0, 1.0);
	return length(point - first - along * delta);
}

float lightning(vec2 point, vec2 start, vec2 end, float seed) {
	vec2 aspect = vec2(1.5, 1.0);
	point *= aspect;
	start *= aspect;
	end *= aspect;
	vec2 axis = end - start;
	vec2 sideways = normalize(vec2(-axis.y, axis.x));
	vec2 previous = start;
	float distance_to_bolt = 1.0;
	for (int index = 1; index <= 5; index++) {
		float step = float(index) / 5.0;
		float jitter = (hash(vec2(float(index), seed)) - 0.5) * 0.042 * sin(step * 3.141593);
		vec2 tip = start + axis * step + sideways * jitter;
		distance_to_bolt = min(distance_to_bolt, segment_distance(point, previous, tip));
		if (index == 2 || index == 3) {
			vec2 fork = tip + axis * 0.26 + sideways * (index == 2 ? 0.018 : -0.024);
			distance_to_bolt = min(distance_to_bolt, segment_distance(point, tip, fork) * 1.38);
		}
		previous = tip;
	}
	float filament = 1.0 - smoothstep(0.0007, 0.0022, distance_to_bolt);
	float glow = 1.0 - smoothstep(0.001, 0.010, distance_to_bolt);
	return filament + glow * glow * 0.50;
}

float clouds_flash(vec2 uv, float time) {
	bool top = uv.y < 0.145;
	bool left = uv.x < 0.095;
	bool right = uv.x > 0.905;
	if (!top && (!(left || right) || uv.y > 0.80)) {
		return 0.0;
	}
	float section = top ? floor(uv.x * 3.0) : floor(uv.y * 2.5);
	float region = top ? 1.0 : (left ? 4.0 : 7.0);
	float seed = hash(vec2(section, region));
	float period = 11.0 + seed * 6.0;
	float clock = time + seed * period;
	float age = mod(clock, period);
	if (age > 0.43) {
		return 0.0;
	}
	float strike_seed = hash(vec2(floor(clock / period), section + region));
	float pulse = (1.0 - smoothstep(0.03, 0.13, age)) + 0.46 * (1.0 - smoothstep(0.023, 0.096, abs(age - 0.25)));
	float slot = section + 0.18 + strike_seed * 0.64;
	if (top) {
		float x = slot / 3.0;
		return pulse * lightning(uv, vec2(x, -0.004), vec2(x + mix(-0.025, 0.021, seed), 0.107), strike_seed);
	}
	float x = left ? 0.010 : 0.990;
	float direction = left ? 1.0 : -1.0;
	float y = slot / 2.5;
	return pulse * lightning(uv, vec2(x, y), vec2(x + direction * 0.066, y + 0.082), strike_seed);
}

float line_at(float value, float center, float width) {
	return 1.0 - smoothstep(width, width + 1.2, abs(value - center));
}

vec3 seal_light(vec2 world) {
	float radius = length(world);
	if (radius > 445.0) {
		return vec3(0.0);
	}
	float angle = atan(world.y, world.x + 0.00001);
	float rings = line_at(radius, 218.0, 1.35) + line_at(radius, 257.0, 1.6);
	float segments = step(0.80, cos(angle * 32.0)) * line_at(radius, 238.0, 5.3);
	float diamond = line_at(abs(world.x) + abs(world.y), 171.0, 1.3);
	return (rings * 0.38 + segments * 0.30 + diamond * 0.24) * vec3(0.23, 0.14, 0.33)
		+ exp(-radius / 170.0) * vec3(0.047, 0.025, 0.068);
}

vec3 crisp_rock(vec2 uv, vec3 art, float depth) {
	float edge = 1.0 - smoothstep(18.0, 92.0, depth);
	float smoke = smoothstep(0.065, 0.19, art.r - art.g);
	float weight = edge * (1.0 - smoke) * rock_sharpness;
	if (weight <= 0.001) {
		return art;
	}
	vec2 texel = 1.0 / vec2(textureSize(landscape, 0));
	vec2 horizontal = vec2(texel.x * 3.0, 0.0);
	vec2 vertical = vec2(0.0, texel.y * 3.0);
	vec3 average = (
		texture(landscape, uv - horizontal).rgb + texture(landscape, uv + horizontal).rgb
		+ texture(landscape, uv - vertical).rgb + texture(landscape, uv + vertical).rgb
	) * 0.25;
	float detail = dot(art - average, vec3(0.2126, 0.7152, 0.0722));
	return art + clamp(detail * weight, -0.062, 0.080);
}

void fragment() {
	vec2 outer_half = scenery_size * 0.5;
	vec2 inner_half = walkable_size * 0.5;
	vec2 world = UV * scenery_size - outer_half;
	vec2 source = landscape_uv(world, inner_half, outer_half);
	vec3 art = texture(landscape, source).rgb;
	vec2 edge = inner_half - abs(world);
	float depth = min(edge.x, edge.y);
	vec3 color = crisp_rock(source, art, depth) + seal_light(world);
	if (depth < 60.0) {
		// Animate the painted smoke without shifting the silhouette of the rocks.
		float pigment = smoothstep(0.033, 0.25, max(art.r, art.b) - art.g);
		float abyss = smoothstep(inner_half.y + 28.0, inner_half.y + 112.0, world.y);
		float cloud_mask = pigment * (1.0 - smoothstep(-20.0, 24.0, depth));
		float time = TIME;
		vec2 pixels = floor(world / 3.0) * 3.0;
		vec2 flow = pixels / vec2(145.0, 71.0) + vec2(time * 0.12, time * 0.47);
		float curl = noise(flow * 0.48);
		float clouds = noise(flow + vec2(curl * 2.5, curl * 1.4));
		clouds = clouds * 0.72 + noise(flow * 2.3) * 0.28;
		vec3 smoke_color = mix(vec3(0.36, 0.075, 0.30), vec3(0.12, 0.038, 0.23), abyss);
		color *= 1.0 + cloud_mask * (clouds - 0.55) * 0.53;
		color += smoke_color * smoothstep(0.34, 0.77, clouds) * cloud_mask * mix(0.7, 0.36, abyss);

		if (show_lightning && abyss < 0.1) {
			float strike = clouds_flash(source, time);
			float through_clouds = smoothstep(0.021, 0.12, max(art.r, art.b) - art.g);
			color += vec3(0.82, 0.59, 0.94) * strike * through_clouds;
		}
	}
	COLOR = vec4(color, 1.0);
}
