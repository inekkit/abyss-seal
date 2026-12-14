extends Node2D

signal classic_ultimate_requested
signal experimental_ultimate_requested
signal ability_committed
signal rune_burst_requested
signal fire_cataclysm_requested
signal gojo_purple_requested
signal ram_gale_requested
signal flower_field_requested
signal marin_showcase_requested

const Characters = preload("res://scripts/player/characters.gd")
const EvaController = preload("res://scripts/player/eva_controller.gd")
const FROST_RADIUS := 310.0
const WARD_RADIUS := 155.0
const LIGHTNING_REACH := 320.0
const ICE_WAVE_TIME := 0.75
const RUNE_FIELD_TIME := 5.0
const MARIN_SHOWCASE_DURATION := 8.0

const BAT_ART = preload("res://resources/inactive_effect_texture.tres")
const NAZUNA_SWARM_RADIUS := 195.0
const NAZUNA_SLASH_DURATION := 0.26
const NAZUNA_SLASH_HALF_ANGLE := deg_to_rad(70.0)
const REM_ICE_ART = preload("res://resources/inactive_effect_texture.tres")
const REM_FLAIL_HEAD = preload("res://resources/inactive_effect_texture.tres")
const REM_SPIN_DURATION := 0.78
const REM_FLAIL_RADIUS := 14.0
const REM_ICE_WAVE_TIME := 0.44
const REM_ICE_DURATION := 0.9
const REM_ICE_RADIUS := 224.0
const REM_ICE_DAMAGE := 63.0

var rem_spin_left := 0.0
var rem_spin_angle := 0.0
var ultimate_power_scale := 1.0
var rem_spin_damage := 0.0
var rem_previous_flail := Vector2.ZERO
var rem_contacts := {}
var rem_spin_turns := 1
var rem_spin_duration := REM_SPIN_DURATION
var rem_flail_radius := REM_FLAIL_RADIUS
var nazuna_swarm_enhanced := false
var rem_ice_hits := {}
var rem_enemy_positions := {}
var rem_spin_reach := 0.0
var rem_ice_origin := Vector2.ZERO
var slash_left := 0.0
var slash_local_reach := 0.0
var slash_two_sided := false
var slash_direction := Vector2.RIGHT
var slash_origin := Vector2.ZERO

var kind: int
var profile: Dictionary
var cooldown_left := 0.0
var cooldown_multiplier := 1.0
var event_cooldown_rate := 1.0
var frost_radius := FROST_RADIUS
var ward_radius := WARD_RADIUS
var lightning_limit := 5
var effect_left := 0.0
var ward_center := Vector2.ZERO
var classic_power: Callable
var frost_hits: Dictionary[int, bool] = {}
var cast_origin := Vector2.ZERO
var rune_pulse_left := 0.0
var lightning_points := PackedVector2Array()
var caster: CharacterBody2D
var can_prepare_ultimate: Callable
var raise_shadows: Callable
var capri_overload: Callable
var eva: EvaController


func _ready() -> void:
	caster = get_parent()
	kind = Characters.selected
	profile = Characters.profile_for(kind)
	if kind == Characters.Kind.EVA:
		eva = EvaController.new()
		eva.variant = Characters.eva_variant
		eva.caster = caster
		eva.ability = self
		add_child(eva)
	caster.get_node("AnimatedSprite2D").self_modulate = profile["tint"]
	z_index = 2
	process_physics_priority = 10


func _process(delta: float) -> void:
	cooldown_left = maxf(0.0, cooldown_left - delta * cooldown_rate())
	if slash_left > 0.0:
		slash_left = maxf(0.0, slash_left - delta)
		queue_redraw()
	if kind != Characters.Kind.REM and effect_left > 0.0:
		effect_left = maxf(0.0, effect_left - delta)
		if kind == Characters.Kind.ICE:
			advance_ice_wave()
		elif kind == Characters.Kind.RUNES:
			advance_rune_field(delta)
		queue_redraw()


func cancel_effect() -> void:
	if eva != null:
		eva.cancel()
	effect_left = 0.0
	rem_spin_left = 0.0
	rem_enemy_positions.clear()
	slash_left = 0.0
	queue_redraw()


func activate() -> bool:
	if eva != null:
		return not caster.get("is_dead") and not get_tree().paused and eva.try_beast_dash()
	if cooldown_left > 0.0 or caster.get("is_dead") or get_tree().paused:
		return false

	if kind == Characters.Kind.THUNDER and find_lightning_targets().is_empty():
		return false
	if can_prepare_ultimate.is_valid() and not can_prepare_ultimate.call():
		return false

	cooldown_left = get_cooldown()
	if Characters.is_classic(kind):
		classic_ultimate_requested.emit()
	elif kind == Characters.Kind.GOJO:
		gojo_purple_requested.emit()
	else:
		experimental_ultimate_requested.emit()
	return true


func release_experimental_ultimate() -> void:
	if caster.is_dead:
		return
	match kind:
		Characters.Kind.NAZUNA:
			caster.call("start_nazuna_dash")
		Characters.Kind.RAM:
			ram_gale_requested.emit()
		Characters.Kind.FRIEREN:
			flower_field_requested.emit()
		Characters.Kind.MARIN:
			effect_left = MARIN_SHOWCASE_DURATION
			marin_showcase_requested.emit()
		Characters.Kind.REM:
			rem_ice_origin = global_position
			rem_ice_hits.clear()
			if rem_spin_left <= 0.0:
				capture_rem_enemy_positions()
			effect_left = REM_ICE_DURATION
		Characters.Kind.JINWOO:
			effect_left = raise_shadows.call()
			if effect_left <= 0.0:
				cooldown_left = 0.0
		Characters.Kind.CAPRI:
			if not capri_overload.call():
				cooldown_left = 0.0
	if cooldown_left > 0.0:
		ability_committed.emit()
	queue_redraw()


func release_classic_ultimate() -> void:
	if caster.is_dead:
		return
	caster.play_special_animation(&"cast")
	match kind:
		Characters.Kind.ARCANIST:
			fire_cataclysm_requested.emit()
		Characters.Kind.ICE:
			frost_hits.clear()
			effect_left = ICE_WAVE_TIME
			cast_origin = global_position
		Characters.Kind.THUNDER:
			var targets := find_lightning_targets()
			if targets.is_empty():
				cooldown_left = 0.0
			else:
				launch_lightning(targets)
		Characters.Kind.RUNES:
			effect_left = RUNE_FIELD_TIME
			ward_center = global_position
			rune_pulse_left = 0.0
	if cooldown_left > 0.0:
		ability_committed.emit()
	queue_redraw()


func get_cooldown() -> float:
	return maxf(minimum_cooldown(), float(profile["cooldown"]) * cooldown_multiplier)


func cooldown_rate() -> float:
	var minimum := minimum_cooldown()
	return minf(event_cooldown_rate, get_cooldown() / minimum) if minimum > 0.0 else event_cooldown_rate


func minimum_cooldown() -> float:
	return float(profile.get("min_cooldown", 0.0))


func shorten_cooldown(factor: float) -> void:
	var previous := get_cooldown()
	cooldown_multiplier *= factor
	if previous > 0.0:
		cooldown_left *= get_cooldown() / previous


func damage_after_ability(amount: float, commit := true) -> float:
	if eva != null:
		return eva.absorb_damage(amount, commit)
	if effect_left <= 0.0:
		return amount
	if kind == Characters.Kind.RUNES:
		return amount * 0.78
	return amount


func advance_ice_wave() -> void:
	var radius := frost_radius * clampf(1.0 - effect_left / ICE_WAVE_TIME, 0.0, 1.0)
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		var id := enemy.get_instance_id()
		if enemy.is_queued_for_deletion() or frost_hits.has(id) or cast_origin.distance_squared_to(enemy.global_position) > radius * radius:
			continue
		frost_hits[id] = true
		enemy.call("take_damage", classic_power.call(2.25))
		if enemy.is_in_group("enemies") and not enemy.is_queued_for_deletion():
			if enemy.is_in_group("bosses"):
				slow_boss_with_frost(enemy)
			else:
				freeze_enemy(enemy, 2.6)


func slow_boss_with_frost(enemy: Node2D) -> void:
	enemy.set_meta(&"frost_wave_slow", 0.72)
	var timer := get_tree().create_timer(2.0, false)
	timer.timeout.connect(func() -> void:
		if is_instance_valid(enemy):
			enemy.remove_meta(&"frost_wave_slow")
	)


func advance_rune_field(delta: float) -> void:
	ward_center = global_position
	rune_pulse_left -= delta
	if rune_pulse_left > 0.0 and effect_left > 0.0:
		return
	rune_pulse_left = 1.0
	var radius := ward_radius * (1.24 if effect_left <= 0.0 else 1.0)
	var damage: float = classic_power.call(1.65 if effect_left <= 0.0 else 0.55)
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if not enemy.is_queued_for_deletion() and global_position.distance_squared_to(enemy.global_position) <= radius * radius:
			enemy.call("take_damage", damage)
	if effect_left <= 0.0:
		rune_burst_requested.emit()


func freeze_enemy(enemy: Node2D, duration: float = 3.0) -> void:
	var frost := enemy.get_node_or_null("FrostStatus") as Timer
	if frost == null:
		frost = Timer.new()
		frost.name = "FrostStatus"
		frost.one_shot = true
		var normal_color := enemy.modulate
		frost.timeout.connect(func() -> void:
			enemy.modulate = normal_color
			enemy.set_meta(&"frozen", false)
			frost.queue_free()
		)
		enemy.add_child(frost)
	enemy.set_meta(&"frozen", true)
	enemy.modulate = Color(0.62, 0.93, 1.35)
	frost.start(duration)


func find_lightning_targets() -> Array[Node2D]:
	var candidates: Array[Node] = get_tree().get_nodes_in_group("enemies")
	var targets: Array[Node2D] = []
	var origin := global_position
	for jump in range(lightning_limit):
		var nearest: Node2D
		var best_distance := LIGHTNING_REACH
		for enemy: Node2D in candidates:
			if enemy.is_queued_for_deletion():
				continue
			var distance := origin.distance_to(enemy.global_position)
			if distance <= best_distance:
				best_distance = distance
				nearest = enemy
		if nearest == null:
			break
		candidates.erase(nearest)
		targets.append(nearest)
		origin = nearest.global_position
	return targets


func launch_lightning(targets: Array[Node2D]) -> void:
	effect_left = 0.48
	lightning_points = PackedVector2Array([global_position])
	var power := 3.0
	var links: Array[int] = []
	for enemy in targets:
		links.append(enemy.get_instance_id())
	for id in links:
		if caster.is_dead:
			return
		var enemy := instance_from_id(id) as Node2D
		if enemy != null and enemy.is_in_group("enemies") and not enemy.is_queued_for_deletion():
			lightning_points.append(enemy.global_position)
			enemy.call("take_damage", classic_power.call(power))
			effect_left = 0.48
		power *= 0.76
		await get_tree().create_timer(0.08, false).timeout


func _draw() -> void:
	if slash_left > 0.0:
		var fade := slash_left / NAZUNA_SLASH_DURATION
		draw_nazuna_slash(slash_direction, fade)
		if slash_two_sided:
			draw_nazuna_slash(-slash_direction, fade)
	if rem_spin_left > 0.0:
		draw_rem_spin()
	if effect_left <= 0.0:
		return

	var accent: Color = profile["color"]
	match kind:
		Characters.Kind.ICE:
			var radius := frost_radius * (1.0 - effect_left / ICE_WAVE_TIME)
			var center := to_local(cast_origin)
			draw_circle(center, radius, Color(accent, 0.15 * effect_left / ICE_WAVE_TIME))
			draw_arc(center, radius, 0, TAU, 80, Color(accent, maxf(0.28, effect_left / ICE_WAVE_TIME)), 4.0, true)
		Characters.Kind.THUNDER:
			for index in range(1, lightning_points.size()):
				var start := to_local(lightning_points[index - 1])
				var end := to_local(lightning_points[index])
				var bend := (end - start).orthogonal().normalized() * 15.0
				var bolt := PackedVector2Array([start, start.lerp(end, 0.35) + bend, start.lerp(end, 0.65) - bend, end])
				draw_polyline(bolt, Color(accent, effect_left / 0.48), 7.0, true)
				draw_polyline(bolt, Color(Color.WHITE, effect_left / 0.48), 2.5, true)
		Characters.Kind.RUNES:
			var center := to_local(ward_center)
			draw_circle(center, ward_radius, Color(accent, 0.12))
			draw_arc(center, ward_radius, 0, TAU, 80, accent, 2.8, true)
			for index in range(12):
				var direction := Vector2.from_angle(TAU * index / 12.0 + effect_left * 1.4)
				var point := center + direction * ward_radius
				var edge := direction.orthogonal() * 6.0
				draw_polyline(PackedVector2Array([point + direction * 10, point + edge, point - direction * 10, point - edge, point + direction * 10]), accent, 2.0, true)
		Characters.Kind.MARIN:
			draw_marin_aura(accent)
		Characters.Kind.NAZUNA:
			draw_nazuna_swarm(accent)
		Characters.Kind.REM:
			draw_rem_ice(accent)


func draw_marin_aura(accent: Color) -> void:
	var phase := effect_left * 1.8
	var fade := minf(effect_left * 2.0, 1.0)
	for index in range(3):
		var offset := phase + index * TAU / 3.0
		draw_arc(Vector2(0, -3), 26, offset, offset + 0.65, 12, Color(accent, fade * 0.65), 1.7, true)
		var point := Vector2.from_angle(offset) * Vector2(28, 14)
		draw_line(point - Vector2(3, 0), point + Vector2(3, 0), Color("#FFEDBC", fade), 1.6, true)
		draw_line(point - Vector2(0, 3), point + Vector2(0, 3), Color(accent, fade), 1.6, true)


func find_rem_target_center(reach: float) -> Vector2:
	var nearest := Vector2.INF
	var nearest_edge := reach
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_queued_for_deletion():
			continue
		var hitbox := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
		var center := hitbox.global_position if hitbox != null else enemy.global_position
		var distance_to_edge := global_position.distance_to(center) - enemy_contact_radius(hitbox)
		if distance_to_edge <= nearest_edge:
			nearest_edge = distance_to_edge
			nearest = center
	return nearest


func enemy_contact_radius(hitbox: CollisionShape2D) -> float:
	if hitbox != null and hitbox.shape is CircleShape2D:
		return hitbox.shape.radius * maxf(absf(hitbox.global_scale.x), absf(hitbox.global_scale.y))
	return 16.0


func start_rem_spin(direction: Vector2, reach: float, damage: float, playback_speed: float = 1.0) -> void:
	if rem_spin_left > 0.0:
		return
	if effect_left <= 0.0:
		capture_rem_enemy_positions()
	rem_spin_angle = direction.angle()
	rem_spin_reach = reach
	rem_spin_damage = damage
	rem_contacts.clear()
	rem_spin_duration = rem_unscaled_spin_duration() / playback_speed
	rem_previous_flail = global_position + rem_flail_offset(0.0)
	rem_spin_left = rem_spin_duration
	queue_redraw()


func rem_unscaled_spin_duration() -> float:
	return REM_SPIN_DURATION + 0.50 * (rem_spin_turns - 1)


func capture_rem_enemy_positions() -> void:
	rem_enemy_positions.clear()
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if not enemy.is_queued_for_deletion():
			var hitbox := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
			rem_enemy_positions[enemy.get_instance_id()] = hitbox.global_position if hitbox != null else enemy.global_position


func _physics_process(delta: float) -> void:
	if kind != Characters.Kind.REM or (rem_spin_left <= 0.0 and effect_left <= 0.0):
		return

	var spinning := rem_spin_left > 0.0
	var ice_age := REM_ICE_DURATION - effect_left
	var ice_advancing := effect_left > 0.0 and ice_age < REM_ICE_WAVE_TIME
	rem_spin_left = maxf(0.0, rem_spin_left - delta)
	effect_left = maxf(0.0, effect_left - delta)
	var new_flail := global_position + rem_flail_offset(1.0 - rem_spin_left / rem_spin_duration)
	var old_wave := REM_ICE_RADIUS * clampf(ice_age / REM_ICE_WAVE_TIME, 0.0, 1.0)
	var new_wave := REM_ICE_RADIUS * clampf((ice_age + delta) / REM_ICE_WAVE_TIME, 0.0, 1.0)

	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_queued_for_deletion():
			continue
		var id := enemy.get_instance_id()
		var hitbox := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
		var position_now := hitbox.global_position if hitbox != null else enemy.global_position
		var position_before: Vector2 = rem_enemy_positions.get(id, position_now)
		rem_enemy_positions[id] = position_now
		var body_radius := enemy_contact_radius(hitbox)

		if spinning:
			var first := rem_previous_flail - position_before
			var last := new_flail - position_now
			var contact := Geometry2D.get_closest_point_to_segment(Vector2.ZERO, first, last)
			var contact_radius := rem_flail_radius + body_radius
			var touching := rem_contacts.has(id)
			if not touching and contact.length_squared() <= contact_radius * contact_radius:
				rem_contacts[id] = true
				enemy.call("take_damage", rem_spin_damage)
			var release_radius := contact_radius + 3.0
			if last.length_squared() > release_radius * release_radius:
				rem_contacts.erase(id)

		if ice_advancing and not enemy.is_queued_for_deletion() and not rem_ice_hits.has(id):
			var distance_before := position_before.distance_to(rem_ice_origin) - old_wave
			var distance_now := position_now.distance_to(rem_ice_origin) - new_wave
			if minf(distance_before, distance_now) <= body_radius and maxf(distance_before, distance_now) >= -body_radius:
				rem_ice_hits[id] = true
				freeze_enemy(enemy, 3.5)
				enemy.call("take_damage", REM_ICE_DAMAGE * ultimate_power_scale)

	rem_previous_flail = new_flail
	if rem_spin_left <= 0.0 and effect_left <= 0.0:
		rem_enemy_positions.clear()
	queue_redraw()


func rem_flail_offset(progress: float) -> Vector2:
	var nominal_duration := rem_unscaled_spin_duration()
	var age := progress * nominal_duration
	var retract_at := nominal_duration - 0.11
	var extension := smoothstep(0.0, 0.13, age) * (1.0 - smoothstep(retract_at, nominal_duration, age))
	var turn := rem_spin_turns * clampf((age - 0.17) / (retract_at - 0.17), 0.0, 1.0)
	var radius := lerpf(15.0, rem_spin_reach - rem_flail_radius, extension)
	return Vector2.from_angle(rem_spin_angle + TAU * turn) * radius


func draw_rem_spin() -> void:
	const TRAIL_SEGMENTS := 14
	var progress := 1.0 - rem_spin_left / rem_spin_duration
	var scale_factor := absf(global_scale.x)
	var weapon_center := rem_flail_offset(progress) / scale_factor
	var previous := weapon_center
	for index in range(1, TRAIL_SEGMENTS + 1):
		var strength := 1.0 - float(index) / (TRAIL_SEGMENTS + 1)
		var point := rem_flail_offset(maxf(0.0, progress - index * 0.0094 / rem_spin_duration)) / scale_factor
		draw_line(previous, point, Color(0.32, 0.63, 1.0, strength * 0.35), 10.0 * strength + 1.0, true)
		draw_line(previous, point, Color(0.78, 0.92, 1.0, strength * 0.9), 3.0 * strength + 0.6, true)
		previous = point

	draw_line(Vector2.ZERO, weapon_center, Color("#29364B"), 3.4, true)
	draw_dashed_line(Vector2.ZERO, weapon_center, Color("#A9C0D6"), 1.6, 3.0, true, true)
	var weapon_size := Vector2.ONE * (rem_flail_radius * 2.0 / scale_factor)
	draw_texture_rect(REM_FLAIL_HEAD, Rect2(weapon_center - weapon_size * 0.5, weapon_size), false)


func draw_rem_ice(accent: Color) -> void:
	var age := REM_ICE_DURATION - effect_left
	var progress := clampf(age / REM_ICE_WAVE_TIME, 0.0, 1.0)
	var fade := 1.0 - smoothstep(REM_ICE_WAVE_TIME, REM_ICE_DURATION, age)
	var center := to_local(rem_ice_origin)
	var radius := REM_ICE_RADIUS * progress / absf(global_scale.x)
	var size := Vector2.ONE * (radius * 2.0 * 192.0 / 168.0)
	draw_arc(center, radius, 0.0, TAU, 80, Color(accent, fade * 0.85), 2.7, true)
	draw_texture_rect_region(REM_ICE_ART, Rect2(center - size * 0.5, size), Rect2(8 * 192, 0, 192, 192), Color(1.0, 1.0, 1.0, fade))


func finish_nazuna_dash() -> void:
	if kind != Characters.Kind.NAZUNA or caster.get("is_dead"):
		return
	effect_left = 0.65
	var swarm_radius := get_nazuna_swarm_radius()
	var victims: Array[Node2D] = []
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if not enemy.is_queued_for_deletion() and global_position.distance_to(enemy.global_position) <= swarm_radius:
			victims.append(enemy)
	caster.call("restore_health", minf(54.0 if nazuna_swarm_enhanced else 40.0, float(victims.size()) * 9.0) * ultimate_power_scale)
	caster.call("play_special_animation", "bat_swarm")
	for victim in victims:
		if not victim.is_queued_for_deletion():
			victim.call("take_damage", 72.0 * ultimate_power_scale)
	queue_redraw()


func show_nazuna_slash(direction: Vector2, reach: float, two_sided: bool) -> void:
	slash_origin = global_position
	slash_direction = direction
	slash_local_reach = reach / absf(global_scale.x)
	slash_two_sided = two_sided
	slash_left = NAZUNA_SLASH_DURATION
	queue_redraw()


func draw_nazuna_slash(direction: Vector2, fade: float) -> void:
	const SEGMENTS := 32
	var center := to_local(slash_origin)
	var start_angle := direction.angle() - NAZUNA_SLASH_HALF_ANGLE
	var sweep := 2.0 * NAZUNA_SLASH_HALF_ANGLE
	var edge := PackedVector2Array()
	var inner := PackedVector2Array()
	var edge_colors := PackedColorArray()
	var inner_colors := PackedColorArray()
	var highlight := 1.0 - fade

	for index in range(SEGMENTS + 1):
		var step := float(index) / SEGMENTS
		var ray := Vector2.from_angle(start_angle + sweep * step)
		var taper := pow(sin(PI * step), 0.7)
		var width := maxf(0.4, slash_local_reach * 0.18 * taper)
		var glint := 1.0 - smoothstep(0.03, 0.32, absf(step - highlight))
		edge.append(center + ray * slash_local_reach)
		inner.append(center + ray * (slash_local_reach - width))
		edge_colors.append(Color(0.99, 0.65 + 0.26 * glint, 1.0, fade))
		inner_colors.append(Color(0.54, 0.14, 0.83, 0.06 * fade))

	inner.reverse()
	inner_colors.reverse()
	draw_polyline(edge, Color(0.73, 0.28, 1.0, fade * 0.23), 7.0, true)
	draw_polygon(edge + inner, edge_colors + inner_colors)
	draw_polyline(edge, Color(1.0, 0.83, 1.0, fade * 0.82), 1.65, true)


func get_nazuna_swarm_radius() -> float:
	return NAZUNA_SWARM_RADIUS * (1.24 if nazuna_swarm_enhanced else 1.0)


func draw_nazuna_swarm(accent: Color) -> void:
	var progress := 1.0 - effect_left / 0.65
	var radius := lerpf(22.0, get_nazuna_swarm_radius(), sqrt(progress))
	var fade := 1.0 - progress
	draw_circle(Vector2.ZERO, radius, Color(accent, 0.09 * fade), true, -1.0, true)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color(accent, fade), 3.0, true)
	for index in range(8):
		var direction := Vector2.from_angle(index * TAU / 8.0 + progress * 0.63)
		var point := direction * radius * (0.8 + 0.14 * (index % 2))
		var flutter := 0.65 + 0.35 * absf(sin(progress * 19.0 + index))
		var size := Vector2(37.0, 18.0 * flutter)
		draw_texture_rect_region(BAT_ART, Rect2(point - size * 0.5, size), Rect2(40, 61, 80, 37), Color(1.0, 0.74, 0.96, fade))
