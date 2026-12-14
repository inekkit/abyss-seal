extends Node2D

const BuildArt = preload("res://scripts/ui/build_art.gd")

var radius := 42.0
var damage := 9.0
var ice := false
var art_slot := 1
var ground_pulse: Callable
var age := 0.0
var delay := 0.0
var until_tick := 0.0
var sprite := Sprite2D.new()


func _ready() -> void:
	add_to_group("evolved_spell_zones")
	sprite.texture = BuildArt.effect(art_slot)
	sprite.scale = Vector2(radius * 2.0, radius * 1.2) / sprite.texture.get_size()
	sprite.modulate.a = 0.15 if delay > 0.0 else 0.62
	sprite.z_index = -1
	add_child(sprite)
	set_process(ground_pulse.is_valid())


func _process(delta: float) -> void:
	if delay > 0.0:
		delay -= delta
		return
	age += delta
	if age >= 1.8:
		queue_free()
		return
	sprite.modulate.a = (0.72 if GameSettings.values["screen_flashes"] else 0.44) * (1.0 - age / 1.8)
	until_tick -= delta
	if until_tick > 0.0:
		return
	until_tick = 0.6
	ground_pulse.call(global_position, radius, damage, 0.0)
	if not ice:
		return
	for enemy: Node2D in get_tree().get_nodes_in_group("regular_enemies"):
		if enemy.is_queued_for_deletion() or enemy.global_position.distance_squared_to(global_position) > radius ** 2:
			continue
		if enemy.has_method("apply_evolution_slow"):
			enemy.apply_evolution_slow(0.67)

