shader_type canvas_item;

void fragment() {
	float visible = smoothstep(0.09, 0.65, COLOR.a);
	COLOR.a = visible;
}

