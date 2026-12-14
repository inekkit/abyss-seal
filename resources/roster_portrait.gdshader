shader_type canvas_item;

uniform bool feather_edges = true;
uniform bool locked = false;

void fragment() {
	if (locked) {
		float gray = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
		COLOR.rgb = mix(vec3(gray), COLOR.rgb, 0.06) * 0.45;
	}
	if (feather_edges) {
		float side = smoothstep(0.005, 0.17, min(UV.x, 1.0 - UV.x));
		float top = smoothstep(0.0, 0.25, UV.y);
		float bottom = 1.0 - smoothstep(0.59, 0.985, UV.y);
		COLOR.a *= side * top * bottom;
	}
}
