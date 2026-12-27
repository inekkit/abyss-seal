extends "res://scripts/enemies/animated_melee.gd"

const MAGIC := Color("#78DFF3")
const SPARK := Color("#DEF9FF")


func _draw() -> void:
	super._draw()
	if defeated or windup_left <= 0.0:
		return

	var progress := clampf(1.0 - windup_left / attack_windup(), 0.0, 1.0)
	var veil := sin(PI * progress)
	var facing := -1.0 if sprite.flip_h else 1.0

	# Два призрачных эха повторяют текущую позу стрелка.
	var pose := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	for side in [-1.0, 1.0]:
		var offset := Vector2(side * (18.0 + progress * 19.0), 5.0 - progress * 9.0)
		draw_set_transform(sprite.position + offset, 0.0, Vector2(facing, 1))
		draw_texture(pose, -pose.get_size() * 0.5, Color(0.55, 1.55, 1.9, veil * 0.31))
	draw_set_transform(Vector2.ZERO)

	var bow_height := -35.0
	var bow := Vector2(facing * 21.0, bow_height)
	draw_circle(bow, 9.0 + progress * 6.0, Color(MAGIC, progress * 0.11), true, -1.0, true)
	draw_circle(bow, 1.0 + progress * 1.8, Color(SPARK, progress * 0.9), true, -1.0, true)
	for index in range(6):
		var angle := float(index) * TAU / 6.0 + progress * 4.5
		var point := bow + Vector2.from_angle(angle) * lerpf(17.0, 4.0, progress)
		draw_circle(point, 1.4, Color(MAGIC if index % 2 == 0 else SPARK, progress * 0.8), true, -1.0, true)
