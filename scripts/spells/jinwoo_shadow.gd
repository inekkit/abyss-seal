extends Node2D

const SHADOW_SHADER = preload("res://scripts/spells/jinwoo_shadow.gdshader")
const SHEET = preload("res://resources/inactive_effect_texture.tres")
const Effects = preload("res://scripts/spells/jinwoo_effect.gd")
const ATTACK_DURATION := 0.42
const ATTACK_RANGE := 53.0
const TILE := 96

var caster: Node2D
var arena: Node2D
var target: Node2D
var damage := 18.0
var remaining := 8.0
var age := 0.0
var cooldown := 0.0
var strike_left := 0.0
var retarget_left := 0.0
var facing := 1.0
var moving := false
var likeness: AnimatedSprite2D


func copy_appearance(source: AnimatedSprite2D) -> void:
	if source.sprite_frames == null:
		return
	likeness = AnimatedSprite2D.new()
	likeness.sprite_frames = source.sprite_frames
	likeness.position = source.position
	likeness.offset = source.offset
	likeness.centered = source.centered
	likeness.scale = source.scale
	likeness.flip_h = source.flip_h
	var ink := ShaderMaterial.new()
	ink.shader = SHADOW_SHADER
	likeness.material = ink
	likeness.modulate.a = 0.0
	add_child(likeness)


func _ready() -> void:
	add_to_group("jinwoo_shadows")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 1


func _physics_process(delta: float) -> void:
	remaining -= delta
	age += delta
	if remaining <= 0.0 or not is_instance_valid(caster) or caster.get("is_dead"):
		queue_free()
		return
	cooldown = maxf(0.0, cooldown - delta)
	moving = false
	if strike_left > 0.0:
		var old := strike_left
		strike_left = maxf(0.0, strike_left - delta)
		if old > 0.22 and strike_left <= 0.22 and has_target() and global_position.distance_to(target.global_position) <= ATTACK_RANGE + 21.0:
			target.call("take_damage", damage)
		update_likeness(&"attack")
		queue_redraw()
		return

	retarget_left -= delta
	if retarget_left <= 0.0 or not has_target():
		target = find_target()
		retarget_left = 0.24

	var goal := caster.global_position
	if has_target():
		goal = target.global_position
		if global_position.distance_to(goal) <= ATTACK_RANGE:
			var offset_x := goal.x - global_position.x
			if absf(offset_x) > 1.0:
				facing = signf(offset_x)
			if cooldown <= 0.0:
				cooldown = 1.10
				strike_left = ATTACK_DURATION
			update_likeness(&"attack" if strike_left > 0.0 else &"idle")
			queue_redraw()
			return

	if global_position.distance_to(goal) > (13.0 if has_target() else 85.0):
		var direction := global_position.direction_to(goal)
		if is_instance_valid(arena):
			direction = arena.steer_around_pits(global_position, goal, 16.0)
		if absf(direction.x) > 0.04:
			facing = signf(direction.x)
		global_position += direction * 208.0 * delta
		moving = true
	update_likeness(&"walk" if moving else &"idle")
	queue_redraw()


func update_likeness(motion: StringName) -> void:
	if likeness == null:
		return
	likeness.flip_h = facing < 0.0
	likeness.modulate.a = minf(1.0, minf(age * 5.5, remaining * 2.5))
	var frames := likeness.sprite_frames
	if motion == &"walk" and not frames.has_animation(motion):
		motion = &"run"
	if not frames.has_animation(motion):
		motion = &"idle" if frames.has_animation(&"idle") else likeness.animation
	if frames.has_animation(motion) and (motion != likeness.animation or not likeness.is_playing()):
		likeness.play(motion, 1.3 if motion == &"attack" else 1.0)


func has_target() -> bool:
	return is_instance_valid(target) and not target.is_queued_for_deletion() and target.is_in_group("enemies") and target.global_position.distance_squared_to(caster.global_position) <= 500.0 * 500.0


func find_target() -> Node2D:
	var closest: Node2D
	var best := INF
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_queued_for_deletion() or enemy.global_position.distance_squared_to(caster.global_position) > 500.0 * 500.0:
			continue
		var distance := global_position.distance_squared_to(enemy.global_position)
		if distance < best:
			best = distance
			closest = enemy
	return closest


func _draw() -> void:
	var fade := minf(1.0, minf(age * 5.5, remaining * 2.5))
	draw_ellipse_glow(fade)
	var striking := strike_left > 0.0
	var frame := mini(3, int((1.0 - strike_left / ATTACK_DURATION) * 4.0)) if striking else (int(age * 11.0) % 4 if moving else 1)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	var area := Rect2(frame * TILE, TILE if striking else 0, TILE, TILE)
	if likeness == null:
		draw_texture_rect_region(SHEET, Rect2(-46, -75, 92, 92), area, Color(1.0, 1.0, 1.0, fade))
	if striking and strike_left < 0.25 and strike_left > 0.11:
		draw_texture_rect_region(Effects.SHEET, Rect2(3, -47, 55, 53), Effects.tile(0), Color(0.58, 0.57, 1.0, fade * 0.74))


func draw_ellipse_glow(alpha: float) -> void:
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1, 0.56))
	draw_circle(Vector2.ZERO, 23, Color("#713CF8", alpha * 0.19), true, -1.0, true)
	draw_arc(Vector2.ZERO, 21, age * 2.5, age * 2.5 + PI, 19, Color("#8D81FF", alpha * 0.57), 1.4, true)
	draw_set_transform(Vector2.ZERO)
