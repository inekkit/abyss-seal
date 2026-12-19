shader_type canvas_item;

// Лёгкое искажение воздуха вокруг раскалённых доспехов.
uniform sampler2D arena_color : hint_screen_texture, repeat_disable, filter_linear;
uniform bool air_only = false;

void fragment() {
	vec4 sprite = texture(TEXTURE, UV);
	float shimmer = sin(FRAGCOORD.y * 0.37 + TIME * 19.0) * 1.65;
	vec2 offset = vec2(shimmer, sin(FRAGCOORD.x * 0.22 + TIME * 13.0)) * SCREEN_PIXEL_SIZE;
	vec3 scene = texture(arena_color, SCREEN_UV + offset).rgb;
	if (air_only) {
		vec2 region = (UV - vec2(0.5)) * 2.0;
		float fade = 1.0 - smoothstep(0.18, 1.0, length(region));
		COLOR = vec4(scene, fade * COLOR.a);
	} else {
		COLOR = vec4(mix(scene, sprite.rgb, 0.76), sprite.a * COLOR.a);
	}
}
