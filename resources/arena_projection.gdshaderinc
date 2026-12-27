uniform sampler2D landscape : source_color, filter_nearest, repeat_disable;
uniform vec2 scenery_size = vec2(3520.0, 2500.0);
uniform vec2 walkable_size = vec2(2920.0, 1920.0);
uniform vec2 art_floor_start = vec2(0.086, 0.135);
uniform vec2 art_floor_end = vec2(0.914, 0.875);

// Сохраняем размеры игрового поля и независимо растягиваем края с декорациями.
vec2 landscape_uv(vec2 point, vec2 inner_half, vec2 outer_half) {
	vec2 inside_uv = mix(art_floor_start, art_floor_end, clamp(0.5 + point / (inner_half * 2.0), 0.0, 1.0));
	vec2 outer_range = outer_half - inner_half;
	vec2 before = art_floor_start * min(point + inner_half, vec2(0.0)) / outer_range;
	vec2 after = (1.0 - art_floor_end) * max(point - inner_half, vec2(0.0)) / outer_range;
	return inside_uv + before + after;
}
