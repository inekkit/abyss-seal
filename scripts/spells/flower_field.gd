extends Node2D

const BLOSSOMS = preload("res://resources/inactive_effect_texture.tres")
const DURATION := 10.0
const GROW_TIME := 0.64
const HEAL_PER_SECOND := 7.5
const ENEMY_SPEED := 0.65
const FLOWER_COUNT := 92
const SCAN_INTERVAL := 0.10

var caster: CharacterBody2D
var radius := 190.0
var heal_per_second := HEAL_PER_SECOND
var age := 0.0
var scan_at := 0.0
var affected: Dictionary[int, bool] = {}
var petals := PackedVector2Array()
var palettes := PackedInt32Array()
var sizes := PackedFloat32Array()


func _ready() -> void:
	z_index = -1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	process_physics_priority = 2
	var random := RandomNumberGenerator.new()
	random.randomize()
	for index in range(FLOWER_COUNT):
		var fraction := sqrt((index + 0.4) / FLOWER_COUNT) * 0.94
		var angle := index * 2.399963 + random.randf_range(-0.17, 0.17)
		petals.append(Vector2.from_angle(angle) * radius * fraction)
		palettes.append(0 if index % 3 != 1 else random.randi_range(1, 3))
		sizes.append(random.randf_range(0.72, 1.25))


func _physics_process(delta: float) -> void:
	if not is_instance_valid(caster) or caster.get("is_dead"):
		queue_free()
		return
	var active_delta := minf(delta, DURATION - age)
	age += active_delta
	var reach := current_radius()
	if age >= scan_at:
		refresh_enemies(reach)
		scan_at += SCAN_INTERVAL
	if global_position.distance_squared_to(caster.global_position) <= reach * reach:
		caster.call("restore_health", heal_per_second * active_delta)
	if age >= DURATION:
		queue_free()
		return
	queue_redraw()


func current_radius() -> float:
	return radius * smoothstep(0.0, GROW_TIME, age)


func refresh_enemies(reach: float) -> void:
	var inside: Dictionary[int, bool] = {}
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_queued_for_deletion() or enemy.is_in_group("bosses"):
			continue
		if global_position.distance_squared_to(enemy.global_position) <= reach * reach:
			inside[enemy.get_instance_id()] = true
			enemy.set_meta(&"flower_slow", ENEMY_SPEED)
			enemy.set_meta(&"flower_field_id", get_instance_id())
	for enemy_id in affected:
		if not inside.has(enemy_id):
			clear_slow(enemy_id)
	affected = inside


func clear_slow(enemy_id: int) -> void:
	var enemy := instance_from_id(enemy_id) as Node2D
	if enemy != null and enemy.get_meta(&"flower_field_id", 0) == get_instance_id():
		enemy.remove_meta(&"flower_field_id")
		enemy.remove_meta(&"flower_slow")


func _exit_tree() -> void:
	for enemy_id in affected:
		clear_slow(enemy_id)


func _draw() -> void:
	var reach := current_radius()
	if reach <= 0.1:
		return
	var opacity := 1.0 - smoothstep(DURATION - 0.75, DURATION, age)
	draw_circle(Vector2.ZERO, reach, Color("#367F77", 0.25 * opacity), true, -1.0, true)
	draw_circle(Vector2.ZERO, reach * 0.88, Color("#3C605F", 0.14 * opacity), true, -1.0, true)
	draw_arc(Vector2.ZERO, reach, 0.0, TAU, 72, Color("#A9D8DC", 0.43 * opacity), 1.4, true)
	var tile := Vector2(BLOSSOMS.get_width() / 4.0, BLOSSOMS.get_height())
	for index in range(petals.size()):
		var point := petals[index]
		var reveal := smoothstep(0.0, 23.0, reach - point.length())
		if reveal <= 0.01:
			continue
		var bob := sin(age * 3.0 + index * 1.6) * 1.5
		var flower_size := Vector2.ONE * (17.0 * reveal * sizes[index])
		var target := Rect2(point - flower_size * Vector2(0.5, 0.83) + Vector2(bob, 0.0), flower_size)
		draw_texture_rect_region(BLOSSOMS, target, Rect2(Vector2(tile.x * palettes[index], 0.0), tile), Color(1.0, 1.0, 1.0, opacity))
		if index % 7 == 0:
			var mote_phase := fposmod(age * 0.68 + index * 0.37, 1.0)
			var mote := point + Vector2(bob * 2.0, -9.0 - 25.0 * mote_phase)
			draw_rect(Rect2(mote, Vector2.ONE * 2.0), Color("#E5FCDE", sin(PI * mote_phase) * 0.54 * opacity))
