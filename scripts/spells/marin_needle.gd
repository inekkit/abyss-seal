extends Area2D

signal struck(enemy: Node2D)

const SpellTrajectory = preload("res://scripts/spells/spell_trajectory.gd")
const MarinEffect = preload("res://scripts/spells/marin_effect.gd")

var heading := Vector2.RIGHT
var guided_target_id := 0
var travel_speed := 540.0
var distance_left := 278.0
var age := 0.0
var traveled := 13.0
var trajectory: SpellTrajectory


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	z_index = 2
	rotation = heading.angle()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 9.0
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_contact)


func _physics_process(delta: float) -> void:
	age += delta
	var step := minf(distance_left, travel_speed * delta)
	var guide := instance_from_id(guided_target_id) as Node2D
	if guide != null and not guide.is_queued_for_deletion():
		var direction := global_position.direction_to(guide.global_position)
		if not direction.is_zero_approx():
			heading = direction
			rotation = heading.angle()
		if global_position.distance_to(guide.global_position) <= step + 8.0:
			_on_contact(guide)
			return
	position += heading * step
	distance_left -= step
	traveled += step
	if distance_left <= 0.0:
		queue_free()
	else:
		queue_redraw()


func _on_contact(enemy: Node2D) -> void:
	if is_queued_for_deletion() or enemy.is_queued_for_deletion() or not enemy.is_in_group("enemies"):
		return
	var guide := instance_from_id(guided_target_id) as Node2D
	if guide != null and not guide.is_queued_for_deletion() and enemy != guide:
		return
	queue_free()
	struck.emit(enemy)


func _draw() -> void:
	var offset := trajectory.offset_at(traveled) if trajectory != null else SpellTrajectory.DEFAULT_CENTER
	draw_set_transform(offset.rotated(-rotation))
	draw_circle(Vector2.ZERO, 5.0, Color("#EDA1C9", 0.19), true, -1.0, true)
	var thread := PackedVector2Array()
	for index in range(11):
		var ratio := float(index) / 10.0
		thread.append(Vector2(-62.0 * ratio, sin(ratio * 7.0 - age * 20.0) * ratio * 9.0))
	draw_polyline(thread, Color("#FF81C8", 0.57), 3.0, true)
	draw_polyline(thread, Color("#FFD9EB"), 1.1, true)
	draw_texture_rect_region(MarinEffect.SHEET, Rect2(-48, -23, 62, 46), MarinEffect.region(0))
