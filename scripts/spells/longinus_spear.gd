extends Node2D

const SpellTrajectory = preload("res://scripts/spells/spell_trajectory.gd")
const ART = preload("res://resources/inactive_effect_texture.tres")
const Impact = preload("res://scripts/spells/fire_impact.gd")
const SPEED := 900.0
const TRAIL_TIME := 0.8
const TICK_TIME := 0.24
const FIRE := Color("#FF484E")

var direction := Vector2.RIGHT
const BASE_DAMAGE := 34.0
const BEAST_CRIT_CHANCE := 0.25

var damage := BASE_DAMAGE
var arena := Rect2(-1500, -1000, 3000, 2000)
var beast := false
var speed := SPEED
var width_scale := 1.0
var traveled := 0.0
var trajectory: SpellTrajectory
var length_to_edge := 0.0
var age_after_exit := 0.0
var pulse_left := TICK_TIME
var hit := {}
var pierce_power := 1.0
var minimum_pierce := 0.50
var followthrough := 1.0
var trail_power := 0.13


func _ready() -> void:
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	process_physics_priority = 12
	var origin := global_position
	var limit_x := INF
	var limit_y := INF
	if absf(direction.x) > 0.0001:
		limit_x = ((arena.end.x if direction.x > 0.0 else arena.position.x) - origin.x) / direction.x
	if absf(direction.y) > 0.0001:
		limit_y = ((arena.end.y if direction.y > 0.0 else arena.position.y) - origin.y) / direction.y
	length_to_edge = maxf(0.0, minf(limit_x, limit_y))


func _physics_process(delta: float) -> void:
	var previous := traveled
	if traveled < length_to_edge:
		traveled = minf(length_to_edge, traveled + speed * delta)
	else:
		age_after_exit += delta

	if (not beast and previous >= length_to_edge) or age_after_exit >= TRAIL_TIME:
		queue_free()
		return
	pulse_left -= delta
	var pulse := beast and pulse_left <= 0.0
	if pulse:
		pulse_left = TICK_TIME
	var back := trail_start()
	var last := global_position + direction * traveled
	var enemies := get_tree().get_nodes_in_group("enemies")
	if traveled > previous:
		strike_enemies(enemies, global_position + direction * previous, last)
	if pulse:
		for enemy: Node2D in enemies:
			if enemy.is_queued_for_deletion() or not enemy.is_in_group("enemies"):
				continue
			var center := enemy.global_position
			var nearest := Geometry2D.get_closest_point_to_segment(center, global_position + direction * back, last)
			if center.distance_squared_to(nearest) <= pow(enemy_radius(enemy) + 19.0 * width_scale, 2.0):
				enemy.call("take_damage", damage * trail_power)
	queue_redraw()


func strike_enemies(enemies: Array[Node], first: Vector2, last: Vector2) -> void:
	var contacts: Array[Node2D] = []
	for enemy: Node2D in enemies:
		if enemy.is_queued_for_deletion() or hit.has(enemy.get_instance_id()):
			continue
		var center := enemy.global_position
		var contact_radius := enemy_radius(enemy) + 9.0 * width_scale
		var nearest := Geometry2D.get_closest_point_to_segment(center, first, last)
		if center.distance_squared_to(nearest) <= contact_radius * contact_radius:
			contacts.append(enemy)
	contacts.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return a.global_position.dot(direction) < b.global_position.dot(direction)
	)
	for enemy in contacts:
		hit[enemy.get_instance_id()] = true
		var hit_center := SpellTrajectory.body_center(enemy)
		enemy.call("take_damage", damage * (1.0 if is_equal_approx(pierce_power, 1.0) else minf(0.97, pierce_power * followthrough)), BEAST_CRIT_CHANCE if beast else 0.0)
		pierce_power = maxf(minimum_pierce, pierce_power * 0.82)
		show_impact(hit_center, beast)


func trail_start() -> float:
	return clampf(traveled - speed * (TRAIL_TIME - age_after_exit) * 0.6, 0.0, traveled)


func enemy_radius(enemy: Node2D) -> float:
	var shape := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape != null and shape.shape is CircleShape2D:
		return shape.shape.radius * maxf(absf(shape.global_scale.x), absf(shape.global_scale.y))
	return 17.0


func show_impact(at: Vector2, charged: bool) -> void:
	var impact := Impact.new()
	impact.hot_color = FIRE
	impact.core_color = Color("#FFDED5")
	impact.radius_scale = 1.24 if charged else 0.88
	impact.arcane = true
	impact.position = (get_parent() as Node2D).to_local(at)
	get_parent().add_child(impact)


func _draw() -> void:
	var tail_distance := trail_start() if beast else maxf(0.0, traveled - 76.0)
	var tip := visual_point(traveled)
	var tail := visual_point(tail_distance)
	var trail := PackedVector2Array([tail])
	if trajectory != null and trajectory.target_distance > tail_distance and trajectory.target_distance < traveled:
		trail.append(visual_point(trajectory.target_distance))
	trail.append(tip)
	var fade := 1.0 - clampf(age_after_exit / TRAIL_TIME, 0.0, 1.0)
	draw_polyline(trail, Color(FIRE, 0.28 * fade), 25.0 if beast else 9.0, true)
	draw_polyline(trail, Color("#FFE1BC", fade * 0.82), 2.5 if beast else 1.6, true)
	if traveled < length_to_edge:
		var heading := tip - visual_point(maxf(0.0, traveled - 8.0))
		draw_set_transform(tip, heading.angle() if not heading.is_zero_approx() else direction.angle())
		draw_texture_rect(ART, Rect2(-78.0, -11.0 * width_scale, 95.0, 22.0 * width_scale), false)
		draw_set_transform(Vector2.ZERO)


func visual_point(distance: float) -> Vector2:
	var offset := trajectory.offset_at(distance) if trajectory != null else SpellTrajectory.DEFAULT_CENTER
	return direction * distance + offset
