extends Node2D

const LIGHT := Color("#A7FFD9")
const RADIUS := 88.0
const SLOW_RADIUS := 119.0
const HEAL_RATE := 0.16

var charge := 0.0
var heal_rate := HEAL_RATE
var age := 0.0


func _ready() -> void:
	z_index = -2
	add_to_group(&"moonwells")


static func slow_at(actor: Node2D) -> float:
	var well := actor.get_tree().get_first_node_in_group(&"moonwells") as Node2D
	if well == null or well.is_queued_for_deletion():
		return 1.0
	if well.global_position.distance_squared_to(actor.global_position) <= SLOW_RADIUS * SLOW_RADIUS:
		return 0.78 if actor.is_in_group(&"bosses") else 0.46
	return 1.0


func _process(delta: float) -> void:
	age += delta
	queue_redraw()


func _draw() -> void:
	var radius := RADIUS
	var shade := Color("#7A9DF4")
	draw_circle(Vector2.ZERO, SLOW_RADIUS, Color(shade, 0.09), true, -1.0, true)
	for section in range(12):
		var start := section * TAU / 12.0 - age * 0.12
		draw_arc(Vector2.ZERO, SLOW_RADIUS, start, start + 0.37, 10, Color(shade, 0.57), 2.2, true)
	draw_circle(Vector2.ZERO, radius, Color(LIGHT, 0.09 + charge * 0.07), true, -1.0, true)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color(LIGHT, 0.37), 2.0, true)
	if charge > 0.0:
		draw_arc(Vector2.ZERO, radius, -PI * 0.5, -PI * 0.5 + TAU * charge, 56, LIGHT, 3.6, true)
	for index in range(12):
		var angle := TAU * index / 12.0 + age * 0.13
		var radial := Vector2.from_angle(angle)
		draw_line(radial * 62.0, radial * 67.0, Color(LIGHT, 0.6), 2.0, true)
	var top := Vector2(0, -30.0 + sin(age * 2.8) * 3.0)
	var crystal := PackedVector2Array([top + Vector2(0, -22), top + Vector2(14, -4), top + Vector2(0, 18), top + Vector2(-14, -4), top + Vector2(0, -22)])
	draw_colored_polygon(crystal, Color("#3FB894"))
	draw_polyline(crystal, LIGHT, 2.0, true)
	draw_line(top, top + Vector2(0, 17), Color("#D8FFE5"), 2.0, true)
