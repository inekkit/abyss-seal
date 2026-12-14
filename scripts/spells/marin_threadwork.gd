extends Node2D

const SpellTrajectory = preload("res://scripts/spells/spell_trajectory.gd")
const Needle = preload("res://scripts/spells/marin_needle.gd")
const Stitch = preload("res://scripts/spells/marin_stitch.gd")
const Effect = preload("res://scripts/spells/marin_effect.gd")
const MARK := "MarinStitch"
const FLASH_RADIUS := 188.0
const BURST_RADIUS := 74.0

var stitches_required := 3
var burst_scale := 1.0


func shoot(origin: Vector2, heading: Vector2, reach: float, speed_scale: float, damage: float, layers: int, trajectory: SpellTrajectory = null, guide: Node2D = null) -> void:
	var needle := Needle.new()
	needle.position = to_local(origin)
	needle.heading = heading
	needle.trajectory = trajectory
	if guide != null:
		needle.guided_target_id = guide.get_instance_id()
	needle.travel_speed *= speed_scale
	needle.distance_left = reach
	needle.struck.connect(needle_hit.bind(damage, layers))
	add_child(needle)


func needle_hit(enemy: Node2D, damage: float, layers: int) -> void:
	var mark := enemy.get_node_or_null(MARK) as Stitch
	if mark == null or mark.is_queued_for_deletion():
		if mark != null:
			enemy.remove_child(mark)
		mark = Stitch.new()
		mark.name = MARK
		enemy.add_child(mark)
	mark.add_layers(layers)
	var origin := enemy.global_position
	var hit_center := SpellTrajectory.body_center(enemy)
	enemy.call("take_damage", damage)
	var defeated := enemy.is_queued_for_deletion() or not enemy.is_in_group("enemies")
	if mark.stacks >= stitches_required or (defeated and mark.stacks >= 2):
		mark.consume()
		var radius := BURST_RADIUS * burst_scale
		show_effect(hit_center, radius, Effect.Type.STITCH)
		for neighbor: Node2D in get_tree().get_nodes_in_group("enemies"):
			if neighbor != enemy and not neighbor.is_queued_for_deletion() and origin.distance_squared_to(neighbor.global_position) <= radius * radius:
				neighbor.call("take_damage", damage * 0.66)


func showcase(origin: Vector2, factor: float, damage: float) -> void:
	var radius := FLASH_RADIUS * factor
	show_effect(origin, radius, Effect.Type.FLASH)
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_queued_for_deletion() or origin.distance_squared_to(enemy.global_position) > radius * radius:
			continue
		var mark := enemy.get_node_or_null(MARK) as Stitch
		var threads := 0 if mark == null else mark.consume()
		enemy.call("take_damage", damage * (1.0 + 0.27 * threads))
		if threads > 0:
			show_effect(enemy.global_position, 42.0 + threads * 7.0, Effect.Type.STITCH)


func show_effect(origin: Vector2, radius: float, type: int) -> void:
	var visual := Effect.new()
	visual.effect_type = type
	visual.radius = radius
	visual.position = to_local(origin)
	add_child(visual)
