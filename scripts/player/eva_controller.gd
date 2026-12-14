extends Node2D

signal spear_released(direction: Vector2, target: Node2D, cast_scale: float)
signal mode_started
signal attack_rate_changed

const Characters = preload("res://scripts/player/characters.gd")
const SPEAR_ART = preload("res://resources/inactive_effect_texture.tres")
const WINDUP := 2.0 / 12.0
const BERSERK_THRESHOLD := 0.30
const BERSERK_REARM_HEALTH := 0.55
const BERSERK_DURATION := 6.0
const MAX_BERSERK_DURATION := 8.0
const BERSERK_RECOVERY := 32.0
const FIELD_DURATION := 4.5
const FIELD_BUDGET := 28.0
const FIELD_ABSORPTION := 0.42
const BEAST_DURATION := 6.0
const ACTIVATION_ANIMATIONS := [&"at_field", &"berserk", &"beast_mode"]

var variant: int
var caster: CharacterBody2D
var ability: Node
var active_left := 0.0
var active_duration := 0.0
var berserk_armed := true
var berserk_duration := BERSERK_DURATION
var berserk_recovery := 0.0
var shield_budget := 0.0
var form_relic := false
var throw_left := 0.0
var throw_power := 1.0
var throw_direction := Vector2.ZERO
var throw_target: Node2D
var track_throw_target := true
var dash_available := false
var dash_hits := {}
var aura_age := 0.0


func _ready() -> void:
	z_index = -1


func start_recharge() -> void:
	if variant != Characters.EvaVariant.UNIT_01:
		ability.cooldown_left = ability.get_cooldown()


func cancel() -> void:
	active_left = 0.0
	shield_budget = 0.0
	dash_available = false
	throw_left = 0.0
	throw_target = null
	queue_redraw()


func _physics_process(delta: float) -> void:
	if caster.get("is_dead"):
		return
	if throw_left > 0.0:
		throw_left = maxf(0.0, throw_left - delta)
		queue_redraw()
		if throw_left <= 0.0:
			var target: Node2D = throw_target if is_instance_valid(throw_target) and not throw_target.is_queued_for_deletion() else null
			if track_throw_target and target != null:
				var heading := caster.global_position.direction_to(target.global_position)
				if not heading.is_zero_approx():
					throw_direction = heading
			spear_released.emit(throw_direction, target, throw_power)
			throw_target = null
	if active_left > 0.0:
		active_left = maxf(0.0, active_left - delta)
		aura_age += delta
		queue_redraw()
		if active_left == 0.0:
			end_mode()
		return

	if variant == Characters.EvaVariant.UNIT_01:
		berserk_recovery = maxf(0.0, berserk_recovery - delta)
		var ratio: float = caster.health / caster.max_health
		if ratio >= BERSERK_REARM_HEALTH:
			berserk_armed = true
		elif ratio < BERSERK_THRESHOLD and berserk_armed and berserk_recovery <= 0.0:
			berserk_armed = false
			berserk_recovery = BERSERK_RECOVERY
			activate_mode(berserk_duration)
	elif ability.cooldown_left <= 0.0:
		activate_mode(FIELD_DURATION if variant == Characters.EvaVariant.UNIT_00 else BEAST_DURATION)


func extend_berserk(multiplier: float) -> void:
	berserk_duration = minf(berserk_duration * multiplier, MAX_BERSERK_DURATION)
	if active_left > 0.0:
		active_left += berserk_duration - active_duration
		active_duration = berserk_duration


func activate_mode(duration: float) -> void:
	active_duration = duration
	active_left = duration
	mode_started.emit()
	aura_age = 0.0
	shield_budget = FIELD_BUDGET + (5.0 if form_relic else 0.0) if variant == Characters.EvaVariant.UNIT_00 else 0.0
	dash_available = variant == Characters.EvaVariant.UNIT_02
	if throw_left <= 0.0 and caster.dash_left <= 0.0:
		caster.play_special_animation(ACTIVATION_ANIMATIONS[variant])
	if variant == Characters.EvaVariant.UNIT_00:
		repel_enemies()
	else:
		attack_rate_changed.emit()
	queue_redraw()


func end_mode() -> void:
	active_left = 0.0
	shield_budget = 0.0
	dash_available = false
	start_recharge()
	if variant != Characters.EvaVariant.UNIT_00:
		attack_rate_changed.emit()
	queue_redraw()


func request_throw(at: Vector2, playback_speed: float = 1.0, target: Node2D = null, track_target := true, cast_scale := 1.0) -> void:
	if throw_left > 0.0:
		return
	throw_target = target
	throw_power = cast_scale
	track_throw_target = track_target
	var sprite: AnimatedSprite2D = caster.animated_sprite
	throw_direction = caster.global_position.direction_to(at)
	if throw_direction.is_zero_approx():
		throw_direction = Vector2.LEFT if sprite.flip_h else Vector2.RIGHT
	if absf(throw_direction.x) > 0.01:
		sprite.flip_h = throw_direction.x < 0.0
	throw_left = WINDUP / playback_speed
	queue_redraw()
	if caster.dash_left <= 0.0:
		caster.play_special_animation(&"spear_throw", playback_speed)


func absorb_damage(amount: float, commit := true) -> float:
	if active_left <= 0.0 or shield_budget <= 0.0 or amount <= 0.0:
		return amount
	var absorbed := minf(shield_budget, amount * FIELD_ABSORPTION)
	if commit:
		shield_budget -= absorbed
		if shield_budget <= 0.001:
			end_mode()
	return amount - absorbed


func attack_power() -> float:
	if variant == Characters.EvaVariant.UNIT_01:
		return 1.08 * ((1.34 if form_relic else 1.28) if active_left > 0.0 else 1.0)
	return 1.0


func attack_interval_scale() -> float:
	if active_left <= 0.0:
		return 1.0
	match variant:
		Characters.EvaVariant.UNIT_01:
			return 1.0 / 1.32
		Characters.EvaVariant.UNIT_02:
			return 1.0 / 1.30
	return 1.0


func movement_scale() -> float:
	return 1.12 if variant == Characters.EvaVariant.UNIT_01 and active_left > 0.0 else 1.0


func is_beast() -> bool:
	return variant == Characters.EvaVariant.UNIT_02 and active_left > 0.0


func try_beast_dash() -> bool:
	if not is_beast() or not dash_available or caster.dash_left > 0.0:
		return false
	dash_available = false
	dash_hits.clear()
	caster.start_eva_dash()
	return true


func hit_dash(from: Vector2, to: Vector2) -> void:
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		var id := enemy.get_instance_id()
		if enemy.is_queued_for_deletion() or dash_hits.has(id):
			continue
		var on_path := Geometry2D.get_closest_point_to_segment(enemy.global_position, from, to)
		if enemy.global_position.distance_squared_to(on_path) <= 42.0 * 42.0:
			dash_hits[id] = true
			enemy.call("take_damage", 34.0)


func repel_enemies() -> void:
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if not enemy is CharacterBody2D or enemy.is_queued_for_deletion():
			continue
		var offset := enemy.global_position - caster.global_position
		if offset.length_squared() > 160.0 * 160.0:
			continue
		var away := offset.normalized() if not offset.is_zero_approx() else Vector2.RIGHT
		(enemy as CharacterBody2D).move_and_collide(away * (18.0 if enemy.is_in_group("bosses") else 67.0))


func _draw() -> void:
	if throw_left > 0.0:
		var grip := throw_direction * 10.0 + Vector2(0.0, -16.0)
		draw_set_transform(grip, throw_direction.angle())
		draw_texture_rect(SPEAR_ART, Rect2(-34, -6, 64, 12), false)
		draw_set_transform(Vector2.ZERO)
	if active_left <= 0.0:
		return
	var radius := 39.0 + 3.0 * sin(aura_age * 8.0)
	var alpha := minf(active_left * 2.0, 1.0) * minf(aura_age * 8.0, 1.0)
	var center := Vector2(0.0, -12.0)
	if variant == Characters.EvaVariant.UNIT_00:
		draw_circle(center, radius, Color(0.35, 0.8, 1.0, 0.13 * alpha), true, -1.0, true)
		for ring in range(2):
			var points := PackedVector2Array()
			for corner in range(7):
				points.append(center + Vector2.from_angle(TAU * corner / 6.0 + PI / 6.0) * (radius + ring * 6.0))
			draw_polyline(points, Color(0.52, 0.9, 1.0, 0.62 * alpha / (ring + 1.0)), 2.1, true)
	else:
		var color := Color("#AD66FF") if variant == Characters.EvaVariant.UNIT_01 else Color("#FF563E")
		draw_circle(center, radius * 1.05, Color(color, alpha * 0.21), true, -1.0, true)
		for segment in range(4):
			var angle := aura_age * 4.4 + segment * TAU / 4.0
			draw_arc(center, radius + segment % 2 * 5, angle, angle + 0.86, 12, Color(color, alpha * 0.83), 2.8, true)
			var ember := center + Vector2.from_angle(angle + 0.18) * (radius + 9.0)
			draw_rect(Rect2(ember, Vector2(3.0, 3.0)), Color(color.lightened(0.54), alpha))
