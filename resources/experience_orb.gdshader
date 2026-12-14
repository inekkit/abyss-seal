shader_type canvas_item;
render_mode unshaded;

uniform sampler2D pickup_sheet : source_color, filter_nearest, repeat_disable;

void vertex() {
	vec2 center = MODEL_MATRIX[3].xy;
	float pixel = length(MODEL_MATRIX[1].xy);
	VERTEX.y += sin(TIME * 3.4 + dot(center, vec2(0.043, 0.015))) * 2.0 / max(0.05, pixel);
}

void fragment() {
	vec2 atlas_size = vec2(textureSize(pickup_sheet, 0));
	vec4 crystal = texture(pickup_sheet, (vec2(72.5, 0.5) + UV * 23.0) / atlas_size);
	float glow = (1.0 - smoothstep(0.08, 0.50, length(UV - 0.5))) * 0.24;
	float alpha = crystal.a + (1.0 - crystal.a) * glow;
	vec3 color = (crystal.rgb * crystal.a + vec3(0.35, 0.91, 0.68) * (1.0 - crystal.a) * glow) / max(0.0001, alpha);
	COLOR = vec4(color, alpha);
}

