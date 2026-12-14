extends Node2D

var stacks := 0
var ttl := 0.0
var glow := 0.0


func _ready() -> void:
	z_index = 2


func add_layers(amount: int) -> void:
	stacks += amount
	ttl = 5.0
	glow = 1.0
	queue_redraw()


func consume() -> int:
	var prior := stacks
	stacks = 0
	ttl = 0.35
	queue_redraw()
	return prior


func _process(delta: float) -> void:
	ttl -= delta
	if ttl <= 0.0:
		queue_free()
		return
	glow = maxf(0.0, glow - delta * 2.8)
	queue_redraw()


func _draw() -> void:
	if stacks <= 0:
		return
	var fade := minf(ttl * 2.0, 1.0)
	var tint := Color(Color("#FF86C0").lerp(Color("#FFF3C8"), glow * 0.78), fade)
	for index in range(stacks):
		var point := Vector2((index - float(stacks - 1) * 0.5) * 11.0, -16.0)
		draw_circle(point, 6.0, Color(tint, fade * 0.14), true, -1.0, true)
		draw_line(point - Vector2(3, 3), point + Vector2(3, 3), tint, 1.6, true)
		draw_line(point - Vector2(3, -3), point + Vector2(3, -3), tint, 1.6, true)
