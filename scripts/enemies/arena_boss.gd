extends CharacterBody2D

const Moonwell = preload("res://scripts/quests/moonwell.gd")

signal defeated(at: Vector2)
signal impact(at: Vector2, strength: float)

const AttackArt = preload("res://scripts/enemies/boss_attack_art.gd")
const BlinkWake = preload("res://scripts/enemies/eclipse_blink_wake.gd")
enum Style { FORGE, ECLIPSE }
enum ForgeAttack { BARRAGE, HAMMER, FISSURE, WAVE, ERUPTION, JET }
const ForgeArt = preload("res://scripts/enemies/forge_attack_art.gd")

const CombatStats = preload("res://scripts/combat_stats.gd")
const DamageMarker = preload("res://scripts/ui/damage_marker.gd")
const MeteorStrike = preload("res://scripts/quests/meteor_strike.gd")
const Hazard = preload("res://scripts/enemies/boss_hazard.gd")
const FORGE_NAME := "Владыка Пепельной Кузни"
const ECLIPSE_NAME := "Ткачиха Затмения"
const FORGE_ARMOR := 0.76
const FORGE_EXPOSED := 1.30
const EXPOSE_DURATION := 1.45
const SPECIAL_RECOVERY := 13.0

@export var boss_name := FORGE_NAME
@export var fight_style := Style.FORGE
@export var max_health := 1360.0
@export var move_speed := 124.0
@export var strike_damage := 48.0
@export var accent := Color("#FFAE70")
@export var marker_height := 150.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: CollisionShape2D = $CollisionShape2D

var health: float
var dying := false
var target: Node2D
var arena: Node2D
var attack_left := 2.2
var warning_left := 0.0
var impact_left := 0.0
var exposed_left := 0.0
var blink_destination := Vector2.INF
var attack_number := 0
var attack_pattern := 0
var previous_pattern := -1
var counter_window := 0.0
var pattern_cooldowns := PackedFloat32Array([0.0, 0.0, 0.0])
var combat_rng := RandomNumberGenerator.new()
var warning_scale := 1.0
var recovery_scale := 1.0
var phase_started := false
var special_recovery_left := 0.0
var special_recovery_scale := 1.0
var phase_left := 0.0
var volley_left := 0.0
var phase_volley := 0
var phase_angle := 0.0
var attack_rehearsal := false
var show_damage_geometry := false
var forge_heat := 0.0
var forge_overlay: Node2D


func _ready() -> void:
	health = max_health
	if fight_style == Style.FORGE:
		pattern_cooldowns.resize(6)
		forge_overlay = ForgeArt.create_overheat(self, marker_height)
	combat_rng.randomize()
	add_to_group("enemies")
	add_to_group("bosses")
	play_animation(&"idle")
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or target.get("is_dead"):
		velocity = Vector2.ZERO
		return

	var frozen: bool = get_meta(&"frozen", false)
	if frozen:
		sprite.speed_scale = 0.0
	elif fight_style == Style.ECLIPSE or sprite.speed_scale <= 0.0:
		sprite.speed_scale = 1.0
	if frozen:
		velocity = Vector2.ZERO
		return

	if forge_overlay != null:
		var glow := 0.0
		if phase_left > 0.0:
			glow = smoothstep(0.0, 1.1, 6.65 - phase_left) * smoothstep(0.0, 0.78, phase_left)
		forge_heat = move_toward(forge_heat, maxf(glow, 0.32 if warning_left > 0.0 else 0.0), delta * 2.1)
		forge_overlay.visible = not dying and forge_heat > 0.01
		forge_overlay.queue_redraw()
	exposed_left = maxf(0.0, exposed_left - delta)
	counter_window = maxf(0.0, counter_window - delta)
	for index in range(pattern_cooldowns.size()):
		pattern_cooldowns[index] = maxf(0.0, pattern_cooldowns[index] - delta)
	impact_left = maxf(0.0, impact_left - delta)
	if phase_left > 0.0:
		update_special_phase(delta)
		return
	special_recovery_left = maxf(0.0, special_recovery_left - delta)
	if not attack_rehearsal and special_recovery_left <= 0.0 and health <= max_health * 0.5 and warning_left <= 0.0 and impact_left <= 0.0 and counter_window <= 0.0:
		if not has_pending_warning():
			begin_special_phase()
		return
	if warning_left > 0.0:
		warning_left = maxf(0.0, warning_left - delta)
		if warning_left <= 0.0:
			resolve_attack()
	elif not attack_rehearsal:
		attack_left -= delta
		var distance := global_position.distance_to(target.global_position)
		var chase_range := 235.0 if fight_style == Style.FORGE else 350.0
		if impact_left <= 0.0 and counter_window <= 0.0 and distance > chase_range:
			var direction := global_position.direction_to(target.global_position)
			if is_instance_valid(arena):
				direction = arena.steer_around_pits(global_position, target.global_position, body_radius() + 5.0)
			velocity = direction * move_speed * minf(minf(float(get_meta(&"chill_speed", 1.0)), Moonwell.slow_at(self)), float(get_meta(&"frost_wave_slow", 1.0)))
			move_and_slide()
			if absf(direction.x) > 0.01:
				sprite.flip_h = direction.x < 0.0
			play_animation(&"move")
		else:
			velocity = Vector2.ZERO
			play_animation(&"idle")
		if attack_left <= 0.0 and counter_window <= 0.0 and (fight_style != Style.FORGE or not has_pending_warning()) and distance <= (660.0 if fight_style == Style.FORGE else 810.0):
			prepare_attack()
	queue_redraw()


func has_pending_warning() -> bool:
	for child in get_children():
		if child.is_queued_for_deletion():
			continue
		if child is Hazard and child.is_threat_pending():
			return true
		if fight_style == Style.FORGE and child is MeteorStrike and not child.did_land:
			return true
	return false


func body_radius() -> float:
	return (hitbox.shape as CircleShape2D).radius


func get_contact_damage() -> float:
	return strike_damage * 0.45


func prepare_attack(forced_pattern := -1) -> void:
	var toward := global_position.direction_to(target.global_position)
	if toward.is_zero_approx():
		toward = Vector2.RIGHT
	var body := target as CharacterBody2D
	var target_velocity := Vector2.ZERO if body == null else body.velocity
	var distance := global_position.distance_to(target.global_position)
	var lead := (target_velocity * combat_rng.randf_range(0.20, 0.34)).limit_length(96.0)
	var predicted := target.global_position + lead
	var enraged := health <= max_health * 0.5
	warning_left = 1.12 if fight_style == Style.FORGE else 1.0
	if enraged:
		warning_left -= 0.11
	warning_left = maxf(0.87, warning_left * warning_scale)
	attack_pattern = forced_pattern if forced_pattern >= 0 else pick_pattern(distance, toward, target_velocity, enraged)
	if attack_pattern < 0:
		warning_left = 0.0
		attack_left = 0.26
		return
	attack_number += 1
	velocity = Vector2.ZERO
	previous_pattern = attack_pattern
	pattern_cooldowns[attack_pattern] = 5.2 if attack_pattern == 0 else 4.3

	if fight_style == Style.FORGE:
		if is_instance_valid(arena) and not arena.is_clear(predicted, 25.0):
			predicted = target.global_position
		var aim := global_position.direction_to(predicted)
		prepare_forge(toward if aim.is_zero_approx() else aim, predicted, enraged)
	else:
		prepare_eclipse(toward, predicted, enraged)

	if absf(toward.x) > 0.01:
		sprite.flip_h = toward.x < 0.0
	var frames := sprite.sprite_frames
	var cast_speed := float(frames.get_frame_count(&"cast")) / (frames.get_animation_speed(&"cast") * warning_left)
	play_animation(&"cast", cast_speed)
	queue_redraw()


func pick_pattern(distance: float, toward: Vector2, motion: Vector2, enraged: bool) -> int:
	# Набор включает дальнюю атаку, опасную зону и атаку по линии. У босса затмения дальнюю атаку заменяет телепортация.
	var close := distance < (195.0 if fight_style == Style.FORGE else 225.0)
	var far := distance > 395.0
	var kiting := motion.dot(toward) > 55.0
	var weights := PackedFloat32Array([4.0 if far or kiting else 1.0, 5.0 if close else (0.0 if far else 0.5),
		2.6 if not close else 1.5])
	if fight_style == Style.FORGE:
		weights.append(2.6 if not far else 0.7)
		weights.append(2.2 if close else 1.5)
		weights.append(3.7 if far else (0.0 if close else 1.8))
		if is_instance_valid(arena) and is_instance_valid(target) and not arena.is_clear(target.global_position + toward * 110.0, 32.0):
			weights[2] *= 0.55
			weights[5] *= 0.35
	if enraged:
		weights[0] *= 1.25
		weights[2] *= 1.12
	for index in range(weights.size()):
		if pattern_cooldowns[index] > 0.0:
			weights[index] = 0.0
		elif index == previous_pattern:
			weights[index] *= 0.12
	for weight in weights:
		if weight > 0.0:
			return combat_rng.rand_weighted(weights)
	return -1





func begin_special_phase() -> void:
	phase_started = true
	phase_left = 6.65 if fight_style == Style.FORGE else 5.3
	phase_volley = 0
	phase_angle = global_position.angle_to_point(target.global_position)
	volley_left = 1.20 if fight_style == Style.FORGE else 0.90
	velocity = Vector2.ZERO
	var frames := sprite.sprite_frames
	var cast_speed := float(frames.get_frame_count(&"cast")) / (frames.get_animation_speed(&"cast") * volley_left)
	play_animation(&"cast", cast_speed)
	if fight_style == Style.FORGE:
		add_hazard(Hazard.Shape.BURST, global_position, Vector2.RIGHT, 151.0, 0.0, volley_left, 0.95, 16.0, 0.0, false, ForgeAttack.HAMMER)
	else:
		add_hazard(Hazard.Shape.RING, global_position, Vector2.RIGHT, 545.0, 0.0, volley_left, 0.78, 11.0, 220.0, true)
	queue_redraw()


func update_special_phase(delta: float) -> void:
	phase_left = maxf(0.0, phase_left - delta)
	volley_left -= delta
	if volley_left <= 0.0 and phase_volley < (4 if fight_style == Style.FORGE else 3):
		if phase_volley == 0:
			play_animation(&"strike")
			if fight_style == Style.ECLIPSE:
				impact.emit(global_position, 12.0)
		if fight_style == Style.FORGE:
			spawn_forge_volley()
		else:
			spawn_eclipse_volley()
		phase_volley += 1
		volley_left = [1.22, 1.04, 1.24, 1.55][phase_volley - 1] if fight_style == Style.FORGE else 1.10
	if phase_left <= 0.0:
		special_recovery_left = SPECIAL_RECOVERY * special_recovery_scale
		attack_left = 1.60
		counter_window = 1.48
		if fight_style == Style.FORGE:
			exposed_left = 2.10
			counter_window = 2.10
		play_animation(&"idle")
	queue_redraw()


func spawn_forge_volley() -> void:
	var axis := Vector2.from_angle(phase_angle)
	match phase_volley:
		0:
			# Пока два боковых разлома движутся вперёд, центральный проход остаётся открыт.
			for side in [-1.0, 1.0]:
				var direction := axis.rotated(side * 0.64)
				forge_lane(direction, 148.0, 480.0, 36.0, 0.91, 0.76, ForgeAttack.FISSURE)
		1:
			add_phase_meteor(target.global_position, 0.99, true)
			for index in range(3):
				var at := global_position + axis.rotated(TAU * index / 3.0 + 0.79) * 240.0
				forge_eruption(at, 76.0, 0.83 + 0.23 * index, 0.73)
		2:
			add_hazard(Hazard.Shape.RING, global_position, Vector2.RIGHT, 318.0, 0.0, 0.95, 0.78, 11.0, 100.0, false, ForgeAttack.WAVE)
		3:
			var aim := target.global_position
			var side := global_position.direction_to(aim).orthogonal()
			add_phase_meteor(aim, 0.90, true)
			for direction in [-1.0, 1.0]:
				add_phase_meteor(aim + side * direction * 150.0, 1.18, false)


func add_phase_meteor(at: Vector2, delay: float, tracks_player: bool) -> void:
	if not tracks_player and is_instance_valid(arena) and not arena.is_clear(at, 24.0):
		return
	var meteor := MeteorStrike.new()
	meteor.name = "ForgeMeteor"
	meteor.top_level = true
	meteor.position = at
	meteor.warning = delay
	meteor.forge_variant = (phase_volley + attack_number + int(tracks_player) + roundi(delay * 100.0)) % 2
	meteor.radius = 74.0 if tracks_player else 87.0
	meteor.damage_debug = show_damage_geometry
	meteor.forge_owner = self
	if phase_left <= 0.0:
		meteor.forge_launch_origin = global_position - Vector2(0, marker_height * 0.57)
	if tracks_player:
		meteor.aim_target = target
		if is_instance_valid(arena):
			meteor.track_allowed = arena.is_clear.bind(24.0)
	meteor.landed.connect(func(point: Vector2) -> void:
		if dying or not is_instance_valid(target) or target.is_dead:
			return
		impact.emit(point, 8.0)
		if point.distance_squared_to(target.global_position) <= meteor.radius * meteor.radius:
			target.take_damage(strike_damage * (0.75 if phase_left > 0.0 else 0.82), false, "Пепельный обстрел")
	)
	add_child(meteor)


func spawn_eclipse_volley() -> void:
	# Клинки доходят до границы скал. Положение проходов для уклонения меняется от залпа к залпу.
	const SPOKES := 8
	const INNER_SAFE := 225.0
	var offset := phase_angle + phase_volley * PI / SPOKES
	for index in range(SPOKES):
		var axis := Vector2.from_angle(offset + index * TAU / SPOKES)
		var end := 1180.0
		if is_instance_valid(arena) and not arena.perimeter.is_empty():
			var from: Vector2 = arena.to_local(global_position)
			for edge in range(arena.perimeter.size()):
				var intersection: Variant = Geometry2D.segment_intersects_segment(from, from + axis * 3400.0,
					arena.perimeter[edge], arena.perimeter[(edge + 1) % arena.perimeter.size()])
				if intersection != null:
					end = minf(end, from.distance_to(intersection))
		var span := end - INNER_SAFE
		if span > 30.0:
			add_hazard(Hazard.Shape.FAULT, global_position + axis * (INNER_SAFE + span * 0.5), axis,
				78.0 + phase_volley * 9.0, span, 0.90, 0.95, 8.0, 0.0, true)
	if phase_volley > 0:
		add_hazard(Hazard.Shape.BURST, global_position, Vector2.RIGHT, 104.0, 0.0, 1.00, 0.75, 8.0, 0.0, true)


func prepare_forge(toward: Vector2, predicted: Vector2, enraged: bool) -> void:
	match attack_pattern:
		ForgeAttack.BARRAGE:
			add_phase_meteor(predicted, warning_left, false)
			for side in [-1.0, 1.0]:
				add_phase_meteor(predicted + toward.orthogonal() * side * 145.0, warning_left + 0.44, false)
		ForgeAttack.HAMMER:
			add_hazard(Hazard.Shape.BURST, global_position, Vector2.RIGHT, 158.0, 0.0, warning_left, 1.0, 16.0)
			add_hazard(Hazard.Shape.RING, global_position, Vector2.RIGHT, 264.0 if enraged else 234.0, 0.0,
				warning_left + 0.6, 0.65, 6.0, 144.0)
		ForgeAttack.FISSURE:
			forge_lane(toward, 60.0, 657.0, 42.0, warning_left, 0.95, ForgeAttack.FISSURE)
			if enraged:
				var second := toward.rotated(-0.65 if attack_number % 2 == 0 else 0.65)
				forge_lane(second, 54.0, 410.0, 34.0, warning_left + 0.56, 0.66, ForgeAttack.FISSURE)
		ForgeAttack.WAVE:
			add_hazard(Hazard.Shape.RING, global_position, Vector2.RIGHT, 370.0 if enraged else 320.0, 0.0,
				warning_left, 0.88, 9.0, 98.0)
		ForgeAttack.ERUPTION:
			var side := toward.orthogonal() * 148.0
			forge_eruption(predicted, 78.0, warning_left, 0.86)
			forge_eruption(predicted + side, 72.0, warning_left + 0.41, 0.74)
			forge_eruption(predicted - side, 72.0, warning_left + 0.61, 0.74)
		ForgeAttack.JET:
			forge_lane(toward, 66.0, 723.0, 51.0 if enraged else 43.0, warning_left, 0.97, ForgeAttack.JET)


func forge_eruption(at: Vector2, radius: float, delay: float, power: float) -> void:
	if not is_instance_valid(arena) or arena.is_clear(at, 25.0):
		add_hazard(Hazard.Shape.BURST, at, Vector2.RIGHT, radius, 0.0, delay, power, 7.0, 0.0, false, ForgeAttack.ERUPTION)


func forge_lane(axis: Vector2, offset: float, reach: float, width: float, delay: float, power: float, kind: int) -> void:
	if is_instance_valid(arena):
		var origin: Vector2 = arena.to_local(global_position)
		var outline: PackedVector2Array = arena.perimeter
		for edge in range(outline.size()):
			var hit: Variant = Geometry2D.segment_intersects_segment(origin, origin + axis * (reach + offset),
				outline[edge], outline[(edge + 1) % outline.size()])
			if hit != null:
				reach = minf(reach, origin.distance_to(hit) - offset)
	if reach >= 44.0:
		add_hazard(Hazard.Shape.FAULT, global_position + axis * (offset + reach * 0.5), axis,
			width, reach, delay, power, 9.0, 0.0, false, kind)


func prepare_eclipse(toward: Vector2, predicted: Vector2, enraged: bool) -> void:
	match attack_pattern:
		1:
			add_hazard(Hazard.Shape.RING, global_position, Vector2.RIGHT, 254.0, 0.0, warning_left, 0.92, 13.0, 107.0)
			if predicted.distance_to(global_position) < 255.0:
				add_hazard(Hazard.Shape.BURST, global_position, Vector2.RIGHT, 96.0, 0.0, warning_left + 0.45, 0.76, 7.0)
				predicted = global_position + toward * 272.0
			var axes := 4 if enraged else 3
			for index in range(axes):
				var axis := toward.rotated(TAU * index / axes + attack_number * 0.49)
				var star := predicted + axis * (158.0 if enraged else 140.0)
				add_hazard(Hazard.Shape.BURST, star, Vector2.RIGHT, 66.0, 0.0, warning_left + 0.36 + (index % 2) * 0.29, 0.79, 6.0)
		2:
			var axis := toward.rotated(0.40)
			add_hazard(Hazard.Shape.FAULT, predicted, axis, 36.0, 450.0, warning_left, 1.0, 13.0)
			add_hazard(Hazard.Shape.FAULT, predicted, axis.orthogonal(), 34.0, 400.0, warning_left + 0.44, 0.84, 9.0)
			if enraged:
				add_hazard(Hazard.Shape.RING, predicted, Vector2.RIGHT, 183.0, 0.0, warning_left + 0.92, 0.82, 9.0, 103.0)
		0:
			blink_destination = choose_blink(toward)
			if blink_destination == Vector2.INF:
				add_hazard(Hazard.Shape.BURST, predicted, Vector2.RIGHT, 98.0, 0.0, warning_left, 1.0, 13.0)
				return
			add_hazard(Hazard.Shape.BURST, blink_destination, Vector2.RIGHT, 82.0, 0.0, warning_left, 0.82, 13.0)
			var ray := blink_destination.direction_to(predicted)
			if not ray.is_zero_approx():
				add_hazard(Hazard.Shape.FAULT, blink_destination + ray * 204.0, ray, 42.0, 408.0, warning_left + 0.55, 1.0, 15.0)


func choose_blink(toward: Vector2) -> Vector2:
	if not is_instance_valid(arena):
		return Vector2.INF
	for index in range(8):
		var direction := toward.rotated((index + 0.5) * PI / 4.0)
		var candidate := target.global_position + direction * 252.0
		if candidate.distance_to(global_position) >= 152.0 and arena.is_clear(candidate, body_radius() + 16.0):
			return candidate
	return Vector2.INF


func add_hazard(kind: int, at: Vector2, axis: Vector2, radius: float, length: float, delay: float,
		damage_scale: float, shake: float, inner_radius: float = 0.0, woven := false, forge_kind := -1) -> void:
	var effect := Hazard.new()
	effect.top_level = true
	effect.z_index = -1
	effect.position = at
	effect.rotation = axis.angle()
	effect.shape = kind
	effect.target = target
	effect.boss = self
	effect.radius = radius
	effect.inner_radius = inner_radius
	effect.length = length
	effect.warning = delay
	effect.damage = strike_damage * damage_scale
	effect.tint = accent
	effect.eclipse = fight_style == Style.ECLIPSE
	effect.special = woven or phase_left > 0.0
	effect.attack_variant = attack_pattern if forge_kind < 0 else forge_kind
	effect.damage_debug = show_damage_geometry
	if not effect.eclipse:
		effect.travel_time = 0.78 if kind == Hazard.Shape.RING else (length / 930.0 if kind == Hazard.Shape.FAULT else 0.0)
		effect.active_time = effect.travel_time + (0.82 if kind == Hazard.Shape.BURST else 0.62)
	effect.shake = shake
	effect.impacted.connect(impact.emit)
	add_child(effect)


func resolve_attack() -> void:
	impact_left = 0.34
	counter_window = [1.30, 1.54, 1.13, 1.48, 1.64, 1.55][attack_pattern]
	if fight_style == Style.FORGE:
		exposed_left = EXPOSE_DURATION
	if blink_destination != Vector2.INF:
		var wake := BlinkWake.new()
		wake.top_level = true
		wake.position = global_position
		wake.travel = blink_destination - global_position
		add_child(wake)
		global_position = blink_destination
		blink_destination = Vector2.INF
		var x := target.global_position.x - global_position.x
		if absf(x) > 0.01:
			sprite.flip_h = x < 0.0
	play_animation(&"strike")
	var base_interval := 2.27 if fight_style == Style.FORGE else 2.05
	attack_left = base_interval * recovery_scale * (0.79 if health <= max_health * 0.5 else 1.0)


func play_animation(animation: StringName, rate: float = 1.0) -> void:
	if sprite.sprite_frames == null:
		return
	if animation in [&"idle", &"move"] and (impact_left > 0.0 or (sprite.animation == &"hurt" and sprite.is_playing())):
		return
	if sprite.sprite_frames.has_animation(animation) and sprite.sprite_frames.get_frame_count(animation) > 0:
		if sprite.animation != animation or not sprite.is_playing():
			sprite.play(animation, rate)


func take_damage(amount: float, bonus_crit := 0.0) -> void:
	if dying or is_queued_for_deletion() or amount <= 0.0:
		return
	if fight_style == Style.FORGE:
		amount *= FORGE_EXPOSED if exposed_left > 0.0 else FORGE_ARMOR
	var result := CombatStats.resolve_hit(self, amount, bonus_crit)
	amount = result.x
	DamageMarker.spawn(self, minf(health, amount), marker_height, true, result.y > 0.0)
	get_tree().call_group("game_manager", "record_enemy_hit", minf(health, amount), amount >= health)
	health = maxf(0.0, health - amount)
	if health > 0.0:
		if warning_left <= 0.0 and impact_left <= 0.0 and counter_window <= 0.0:
			play_animation(&"hurt")
		return

	dying = true
	for child in get_children():
		if child is Hazard or child is MeteorStrike:
			child.queue_free()
	remove_from_group("enemies")
	remove_from_group("bosses")
	set_physics_process(false)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	queue_redraw()
	sprite.speed_scale = 1.0
	var at := global_position
	play_animation(&"death")
	if sprite.animation == &"death":
		await sprite.animation_finished
	defeated.emit(at)
	queue_free()


func _draw() -> void:
	if hitbox == null:
		return
	var radius := body_radius()
	if fight_style == Style.FORGE and forge_heat > 0.02:
		ForgeArt.stamp(self, false, 14, Vector2.ZERO, radius * 2.55, 0.0, forge_heat * 0.60)
	elif phase_left > 0.0:
		var span := fposmod(phase_left * 1.8, 1.0)
		AttackArt.stamp(self, fight_style == Style.ECLIPSE, 7, Vector2.ZERO, radius * 2.45, phase_left * 0.52, 0.28 + span * 0.17)
		draw_arc(Vector2.ZERO, radius + 25.0 + span * 13.0, 0.0, TAU, 64, Color(accent, 0.52 * (1.0 - span)), 3.5, true)
	draw_set_transform(Vector2(0, 10), 0.0, Vector2(1.0, 0.34))
	draw_circle(Vector2.ZERO, radius * 1.26, Color("#080511", 0.72), true, -1.0, true)
	if not dying and fight_style == Style.FORGE and exposed_left > 0.0:
		draw_arc(Vector2.ZERO, radius * 1.21, 0.0, TAU, 48, Color(accent, 0.76), 2.8, true)
	draw_set_transform(Vector2.ZERO)
