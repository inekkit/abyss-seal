extends "res://scripts/enemies/animated_melee.gd"

const MAGIC := Color("#78DFF3")
const SPARK := Color("#DEF9FF")
const CLOAK := [
	Vector2(0, -47), Vector2(9, -38), Vector2(8, -30), Vector2(15, -23),
	Vector2(20, -5), Vector2(4, -10), Vector2(-15, -4), Vector2(-12, -24),
	Vector2(-7, -30), Vector2(-9, -38),
]


func _draw() -> void:
	super._draw()
	if defeated or windup_left <= 0.0:
		return

	var progress := clampf(1.0 - windup_left / attack_windup(), 0.0, 1.0)
	var veil := sin(PI * progress)
	var facing := -1.0 if sprite.flip_h else 1.0

	for index in range(2):
		var side := -1.0 if index == 0 else 1.0
		var center := Vector2(side * (24.0 + progress * 19.0), 4.0 - progress * 13.0)
		var outline := PackedVector2Array()
		for point: Vector2 in CLOAK:
			outline.append(center + point)
		draw_colored_polygon(outline, Color(MAGIC, veil * 0.19))
		draw_arc(center + Vector2(0.0, -34.0), 5.0, PI * 0.1, PI * 0.9, 10, Color(SPARK, veil * 0.52), 1.0, true)

	var bow_height := -35.0
	var bow := Vector2(facing * 21.0, bow_height)
	draw_circle(bow, 9.0 + progress * 6.0, Color(MAGIC, progress * 0.11), true, -1.0, true)
	draw_circle(bow, 1.0 + progress * 1.8, Color(SPARK, progress * 0.9), true, -1.0, true)
	for index in range(6):
		var angle := float(index) * TAU / 6.0 + progress * 4.5
		var point := bow + Vector2.from_angle(angle) * lerpf(17.0, 4.0, progress)
		draw_circle(point, 1.4, Color(MAGIC if index % 2 == 0 else SPARK, progress * 0.8), true, -1.0, true)
