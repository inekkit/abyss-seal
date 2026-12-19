shader_type canvas_item;
render_mode unshaded;

// Убираем тёмную подложку атласа, сохраняя цвет свечения у края значка.
void fragment() {
	float brightness = max(COLOR.r, max(COLOR.g, COLOR.b));
	COLOR.a *= smoothstep(0.11, 0.245, brightness);
}
