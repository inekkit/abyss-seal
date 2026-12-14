extends Node2D

const ATLAS = preload("res://art/quests/arena_pickups.png")

var icon := 0
var accent := Color("#C6A0FF")
var age := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 1
	age = randf_range(0.0, TAU)


func _process(delta: float) -> void:
	age += delta
	queue_redraw()


func _draw() -> void:
	var bob := sin(age * 3.1) * 4.0
	var center := Vector2(0.0, -17.0 + bob)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.44))
	draw_circle(Vector2.ZERO, 26.0, Color(accent, 0.12), true, -1.0, true)
	draw_arc(Vector2.ZERO, 23.0, age, age + TAU * 0.75, 32, Color(accent, 0.50), 2.0, true)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(ATLAS, Rect2(center - Vector2(18.0, 18.0), Vector2(36.0, 36.0)), Rect2(24.0 * icon, 0.0, 24.0, 24.0))
	for index in range(5):
		var angle := age * 1.45 + TAU * index / 5.0
		var spark := center + Vector2.from_angle(angle) * Vector2(23.0, 9.0)
		var alpha := 0.40 + 0.40 * sin(age * 4.2 + index)
		draw_rect(Rect2(spark, Vector2(2.0, 2.0)), Color(accent.lightened(0.34), alpha))
