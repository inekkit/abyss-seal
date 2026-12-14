extends Node2D

const DURATION := 0.48
const LILAC := Color("#BA7CF2")
const GOLD := Color("#F9D9A4")

var radius := 350.0
var age := 0.0


func _ready() -> void:
	z_index = 1


func _process(delta: float) -> void:
	age += delta
	if age >= DURATION:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var progress := clampf(age / DURATION, 0.0, 1.0)
	var fade := 1.0 - progress
	var edge := lerpf(radius * 0.12, radius, pow(progress, 0.54))
	draw_arc(Vector2.ZERO, edge, 0.0, TAU, 88, Color(LILAC, fade * 0.23), 13.0, true)
	draw_arc(Vector2.ZERO, edge, 0.0, TAU, 88, Color(GOLD, fade * 0.90), 2.5, true)
	draw_arc(Vector2.ZERO, edge * 0.83, 0.0, TAU, 88, Color(LILAC, fade * 0.61), 2.0, true)
	for index in range(12):
		var heading := Vector2.from_angle(TAU * index / 12.0 + progress * 0.16)
		draw_line(heading * (edge - 14.0), heading * (edge + 3.0), Color(LILAC, fade * 0.86), 3.0, true)
