extends Node2D

const ARROW = preload("res://art/enemies/refresh/spectral_arrow.png")

var direction := Vector2.RIGHT
var damage := 10.0
var lifetime := 2.0
var player: Node2D
var school := -1
var speed := 330.0
var age := 0.0
var source_name := "Стрела призрачного стрелка"
const SCHOOL_TINTS := [Color("#FFAC73"), Color("#91EAFF"), Color("#D69BFF")]


func _ready() -> void:
	add_to_group("enemy_projectiles")
	z_index = 3
	rotation = direction.angle()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _physics_process(delta: float) -> void:
	age += delta
	lifetime -= delta
	if lifetime <= 0.0 or not is_instance_valid(player) or player.get("is_dead"):
		queue_free()
		return
	var end := global_position + direction * speed * delta
	var query := PhysicsRayQueryParameters2D.create(global_position, end, 5)
	query.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		if hit["collider"] == player:
			player.call("take_damage", damage, false, source_name)
		queue_free()
		return
	global_position = end
	queue_redraw()


func _draw() -> void:
	# Наконечник стрелы остаётся на луче, по которому проверяется столкновение.
	var hue: Color = SCHOOL_TINTS[school] if school >= 0 else Color("#83D5FF")
	var length := minf(age * speed, 46.0 if school >= 0 else 38.0)
	for index in range(5):
		var start := -length * float(index + 1) / 5.0
		var end := -length * float(index) / 5.0
		var alpha := 1.0 - index / 5.0
		draw_line(Vector2(start, 0), Vector2(end, 0), Color(hue, alpha * 0.29), 9.0 * alpha + 1.0, true)
		draw_line(Vector2(start, 0), Vector2(end, 0), Color(hue, alpha * 0.74), 2.0, true)
	if school < 0:
		draw_texture_rect(ARROW, Rect2(-39, -6, 39, 12), false, Color(1.18, 1.19, 1.22))
		draw_line(Vector2(-18, 0), Vector2.ZERO, Color("#E6FEFF", 0.83), 1.3, true)
	else:
		var head := PackedVector2Array([Vector2.ZERO, Vector2(-9, -4), Vector2(-15, 0), Vector2(-9, 4)])
		draw_colored_polygon(head, hue)
		draw_line(Vector2(-10, 0), Vector2.ZERO, Color("#FFF5FF", 0.92), 1.4, true)
