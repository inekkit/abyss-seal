extends Node2D

const DURATION := 0.36
const GROUND_FLASH := preload("res://art/spells/thunder-impact.png")

var radius := 88.0
var age := 0.0
var bolt := PackedVector2Array()
var forks: Array[PackedVector2Array] = []
var bolt_end := Vector2.ZERO
var ground_angle := randf_range(-0.28, 0.28)


func _ready() -> void:
	z_index = 6
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for step in range(7):
		bolt.append(Vector2(randf_range(-32.0, 32.0), lerpf(-340.0, -26.0, step / 7.0)))
	bolt.append(bolt_end)
	for side in [-1.0, 1.0]:
		var start := bolt[2 if side < 0.0 else 4]
		forks.append(PackedVector2Array([
			start, start + Vector2(side * 26.0, -22.0),
			start + Vector2(side * 39.0, -18.0), start + Vector2(side * 58.0, -36.0),
		]))


func _process(delta: float) -> void:
	age += delta
	if age >= DURATION:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var spread := lerpf(0.59, 1.05, smoothstep(0.0, 0.13, age))
	var fade := 1.0 - smoothstep(0.045, DURATION, age)
	var ground_size := Vector2(2.12, 1.55) * radius * spread
	draw_set_transform(Vector2.ZERO, ground_angle)
	draw_texture_rect(GROUND_FLASH, Rect2(-ground_size * 0.5, ground_size), false, Color(1.0, 1.0, 1.0, fade))
	draw_set_transform(Vector2.ZERO)
	var flash := 1.0 - smoothstep(0.025, 0.19, age)
	if flash > 0.0:
		for fork in forks:
			draw_polyline(fork, Color(0.94, 0.65, 1.0, flash * 0.55), 2.3, true)
		draw_polyline(bolt, Color(0.6, 0.31, 1.0, 0.26 * flash), 13.0, true)
		draw_polyline(bolt, Color(1.0, 0.70, 0.34, 0.74 * flash), 7.0, true)
		draw_polyline(bolt, Color(1.0, 0.98, 0.91, flash), 2.8, true)

