shader_type canvas_item;
render_mode unshaded;

uniform float phase_offset = 0.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 sprite = texture(TEXTURE, UV);
	float sweep = fract(TIME * 0.55 + phase_offset) * 1.65 - 0.54;
	float diagonal = UV.x - UV.y * 0.40;
	float reflection = 1.0 - smoothstep(0.018, 0.13, abs(diagonal - sweep));
	float ruby = smoothstep(0.13, 0.47, sprite.r - max(sprite.g, sprite.b));
	float wave = 0.5 + 0.5 * sin(UV.y * 22.0 + UV.x * 5.0 - TIME * 5.4 + phase_offset * TAU);
	vec3 liquid = sprite.rgb + vec3(0.12, 0.035, 0.042) * ruby * wave;
	vec3 color = mix(liquid, vec3(1.0, 0.89, 0.93), reflection * 0.48);
	COLOR = vec4(color, sprite.a) * tint;
}
