shader_type canvas_item;
render_mode unshaded;

uniform vec4 ink : source_color = vec4(0.85, 0.70, 1.0, 1.0);

void fragment() {
	float luminance = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
	COLOR = vec4(ink.rgb * mix(0.72, 1.0, luminance), COLOR.a * ink.a);
}
