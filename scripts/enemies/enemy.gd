extends CharacterBody2D

const EliteBurst = preload("res://scripts/enemies/elite_burst.gd")
const BuildArt = preload("res://scripts/ui/build_art.gd")
const CombatStats = preload("res://scripts/combat_stats.gd")
const DamageMarker = preload("res://scripts/ui/damage_marker.gd")
const Bolt = preload("res://scripts/enemies/enemy_bolt.gd")
const ARCHER_SPACING := 115.0
const ARCHER_MIN_RANGE := 190.0
const EnemyCrowd = preload("res://scripts/enemies/enemy_crowd.gd")
const Moonwell = preload("res://scripts/quests/moonwell.gd")

@export var ranged := false
@export var move_speed := 100.0
@export var max_health := 40.0
@export var experience_reward := 3
@export var contact_damage := 10.0
@export var attack_interval := 1.15

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var target: Node2D
var arena: Node2D
var crowd: EnemyCrowd
var health: float
var defeated := false
var event_health_buffer := 0.0
var event_speed_scale := 1.0
var event_damage_scale := 1.0
var attack_left := 0.0
var elite_affix := ""
var armor_scale := 1.0
var enraged := false
signal slain(at: Vector2)
var elite_cooldown := 0.0
var elite_barrier := 0.0
var evolution_slow_left := 0.0
var windup_left := 0.0
var aim := Vector2.ZERO
var flank_bias := 0.0
var route_left := 0.0
var route := PackedVector2Array()
var route_version := -1
var last_route_probe := Vector2.INF
var stuck_checks := 0
var sight_left := 0.0
var shot_visible := false


func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	if ranged:
		add_to_group("spectral_archers")
	collision_layer = 2
	collision_mask = 35
	route_left = (get_instance_id() % 19) * 0.014
	play_animation(&"idle")
	if not elite_affix.is_empty():
		var badge := Sprite2D.new()
		badge.texture = BuildArt.icon(elite_affix)
		badge.scale = Vector2(28.0, 28.0) / badge.texture.get_size()
		badge.position = Vector2(0, -67)
		badge.z_index = 4
		add_child(badge)
		elite_cooldown = 4.0
		if elite_affix == "shielded":
			elite_barrier = max_health * 0.15
		var halo := Sprite2D.new()
		halo.texture = badge.texture
		halo.scale = Vector2(50, 22) / halo.texture.get_size()
		halo.modulate.a = 0.23
		halo.position = Vector2(0, 7)
		halo.z_index = -1
		add_child(halo)


func _physics_process(delta: float) -> void:
	if get_meta(&"frozen", false) or not is_instance_valid(target) or target.get("is_dead"):
		velocity = Vector2.ZERO
		return

	evolution_slow_left = maxf(0.0, evolution_slow_left - delta)
	if elite_cooldown > 0.0:
		elite_cooldown -= delta
	elif elite_affix == "regenerating":
		health = minf(max_health, health + max_health * 0.03 * delta)
	elif elite_affix == "shielded":
		elite_barrier = max_health * 0.15
		elite_cooldown = 6.0
	var distance := global_position.distance_to(target.global_position)
	attack_left = maxf(0.0, attack_left - delta)
	if windup_left > 0.0:
		windup_left = maxf(0.0, windup_left - delta)
		if windup_left == 0.0:
			resolve_attack()
		queue_redraw()
		return

	var clear_shot := false
	if ranged and distance <= 380.0:
		sight_left -= delta
		if sight_left <= 0.0:
			var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position, 1)
			shot_visible = get_world_2d().direct_space_state.intersect_ray(query).is_empty()
			sight_left = 0.07 + (get_instance_id() % 7) * 0.009 if is_instance_valid(crowd) and crowd.dense else 0.0
		clear_shot = shot_visible
	var away := target.global_position.direction_to(global_position)
	var spacing := archer_spacing(away) if ranged and clear_shot and (not is_instance_valid(crowd) or not crowd.dense) else Vector2.ZERO
	if clear_shot and distance >= ARCHER_MIN_RANGE and attack_left <= 0.0 and spacing.is_zero_approx():
		aim = global_position.direction_to(target.global_position)
		if absf(aim.x) > 0.01:
			sprite.flip_h = aim.x < 0.0
		velocity = Vector2.ZERO
		play_animation(&"attack")
		windup_left = attack_windup()
		queue_redraw()
		return

	var goal := target.global_position
	if not ranged and is_instance_valid(crowd) and not is_in_group("champions"):
		goal = crowd.melee_goal(self, flank_bias)
	if ranged and clear_shot:
		if distance < ARCHER_MIN_RANGE:
			goal = global_position + (away + spacing * 0.60) * 140.0
		elif not spacing.is_zero_approx():
			goal = global_position + spacing * 125.0
		else:
			goal = global_position

	if is_instance_valid(crowd):
		var mask := 33 if crowd.dense else 35
		if collision_mask != mask:
			collision_mask = mask
		var separation := crowd.separation(self, 87.0 if ranged else 68.0)
		goal += separation * (62.0 if distance < 70.0 else 105.0)
	if goal.distance_squared_to(global_position) < 16.0:
		velocity = Vector2.ZERO
		play_animation(&"idle")
		return
	var direction := global_position.direction_to(goal)
	if is_instance_valid(arena):
		direction = path_direction(goal, delta)
	var slow := minf(float(get_meta(&"chill_speed", 1.0)), float(get_meta(&"flower_slow", 1.0)))
	slow = minf(minf(slow, Moonwell.slow_at(self)), 0.61 if evolution_slow_left > 0.0 else 1.0)
	if elite_affix == "unstoppable":
		slow = lerpf(1.0, slow, 0.4)
	velocity = direction * move_speed * event_speed_scale * slow * (1.45 if enraged else 1.0)
	if absf(direction.x) > 0.01:
		sprite.flip_h = direction.x < 0.0
	move_and_slide()
	play_animation(&"walk")


func path_direction(goal: Vector2, delta: float) -> Vector2:
	var provider = arena.routes
	route_left -= delta
	if route_version != provider.revision:
		route_left = minf(route_left, (get_instance_id() % 9) * 0.012)
	if route_left <= 0.0:
		var blocked := global_position.distance_squared_to(last_route_probe) < 8.0 ** 2
		stuck_checks = stuck_checks + 1 if blocked else 0
		last_route_probe = global_position
		route_left = 0.26 + (get_instance_id() % 9) * 0.012
		route_version = provider.revision
		var hitbox := get_node_or_null("CollisionShape2D") as CollisionShape2D
		var clearance := 23.0
		if hitbox != null and hitbox.shape is CircleShape2D:
			clearance = (hitbox.shape as CircleShape2D).radius * absf(global_scale.x) + 4.0
		route = provider.path(arena, global_position, goal, clearance, stuck_checks > 1)
	while route.size() > 1 and global_position.distance_squared_to(route[0]) < 17.0 ** 2:
		route.remove_at(0)
	if not route.is_empty():
		return global_position.direction_to(route[0])
	return Vector2.ZERO


func reposition_offscreen(point: Vector2) -> void:
	route.clear()
	route_left = 0.0
	last_route_probe = Vector2.INF
	stuck_checks = 0
	global_position = point
	reset_physics_interpolation()
	velocity = Vector2.ZERO
	windup_left = 0.0
	attack_left = maxf(attack_left, 0.5)
	play_animation(&"idle")


func archer_spacing(away: Vector2) -> Vector2:
	var side := away.orthogonal()
	var strongest := 0.0
	var lateral := 0.0
	var archers: Array = crowd.nearby_archers(global_position) if is_instance_valid(crowd) else get_tree().get_nodes_in_group(&"spectral_archers")
	for archer: Node2D in archers:
		if archer == self or not archer.is_in_group("enemies"):
			continue
		var offset := global_position - archer.global_position
		var distance := offset.length()
		if distance >= ARCHER_SPACING:
			continue
		var weight := 1.0 - distance / ARCHER_SPACING
		var projection := offset.dot(side)
		var flank := signf(projection) if absf(projection) > 2.0 else (1.0 if get_instance_id() > archer.get_instance_id() else -1.0)
		lateral += flank * weight
		strongest = maxf(strongest, weight)
	if strongest < 0.09:
		return Vector2.ZERO
	return (side * clampf(lateral, -1.0, 1.0) + away * strongest * 0.28).normalized()


func recruit_to_shadow() -> bool:
	if defeated or is_queued_for_deletion() or not is_in_group("regular_enemies"):
		return false
	defeated = true
	remove_from_group("enemies")
	remove_from_group("regular_enemies")
	set_physics_process(false)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	queue_free()
	return true


func attack_windup() -> float:
	return 0.48 if ranged else 0.32


func resolve_attack() -> void:
	attack_left = attack_interval
	var bolt := Bolt.new()
	bolt.direction = aim if aim != Vector2.ZERO else Vector2.RIGHT
	bolt.position = get_parent().to_local(global_position)
	bolt.player = target
	bolt.damage = contact_damage * event_damage_scale
	get_parent().add_child(bolt)


func get_contact_damage() -> float:
	return contact_damage * event_damage_scale * (0.70 if ranged else 1.0)


func play_contact_attack() -> void:
	if not ranged:
		play_animation(&"attack")


func take_damage(amount: float, bonus_crit := 0.0) -> void:
	if defeated or amount <= 0.0:
		return
	var result := CombatStats.resolve_hit(self, amount, bonus_crit)
	amount = result.x * (0.75 if elite_affix == "armored" else armor_scale)
	if elite_affix == "regenerating":
		elite_cooldown = 2.0
	var elite_absorbed := minf(elite_barrier, amount)
	elite_barrier -= elite_absorbed
	amount -= elite_absorbed
	var absorbed := minf(event_health_buffer, amount)
	event_health_buffer -= absorbed
	amount -= absorbed
	DamageMarker.spawn(self, elite_absorbed + absorbed + minf(health, amount), 47.0, false, result.y > 0.0)
	get_tree().call_group("game_manager", "record_enemy_hit", absorbed + minf(health, amount), amount >= health)
	health -= amount
	if elite_affix == "frenzy" and not enraged and health > 0.0 and health <= max_health * 0.35:
		enraged = true
		sprite.modulate = Color("#FF947B")
	if health <= 0.0:
		die()


func apply_evolution_slow(duration: float) -> void:
	evolution_slow_left = maxf(evolution_slow_left, duration)


func on_contact_dealt(victim: Node2D, actual: float) -> void:
	if elite_affix == "vampiric":
		health = minf(max_health, health + actual * 0.68)
	elif elite_affix == "cursing":
		victim.elite_curse_left = 2.5


func die() -> void:
	if defeated:
		return
	defeated = true
	queue_redraw()
	remove_from_group("enemies")
	set_physics_process(false)
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	slain.emit(global_position)
	get_tree().call_group("game_manager", "drop_experience_orb", global_position, experience_reward)
	if elite_affix == "explosive":
		var burst := EliteBurst.new()
		burst.position = (get_parent() as Node2D).to_local(global_position)
		burst.player = target
		burst.damage = contact_damage * 1.35
		get_parent().add_child(burst)
	elif elite_affix == "split":
		get_tree().call_group("game_manager", "spawn_elite_fragments", global_position)
	if play_animation(&"death"):
		var frames := sprite.sprite_frames
		var duration := 0.0
		for index in range(frames.get_frame_count(&"death")):
			duration += frames.get_frame_duration(&"death", index)
		var fps := frames.get_animation_speed(&"death") * absf(sprite.get_playing_speed())
		await get_tree().create_timer(duration / maxf(fps, 1.0), false).timeout
	queue_free()


func play_animation(animation: StringName) -> bool:
	var frames := sprite.sprite_frames
	if frames == null or not frames.has_animation(animation) or frames.get_frame_count(animation) == 0:
		return false
	if sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)
	return true


func draw_foot_shadow(radius: float) -> void:
	draw_set_transform(Vector2(0, 1), 0.0, Vector2(1.0, 0.32))
	draw_circle(Vector2.ZERO, radius, Color("#0D081B", 0.48))
	draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	if defeated:
		return
	if sprite.sprite_frames != null and sprite.sprite_frames.get_frame_count(sprite.animation) > 0:
		draw_foot_shadow(19.0)
		return

	draw_circle(Vector2(0, 7), 18, Color(0.05, 0.04, 0.12, 0.45), true, -1.0, true)
	if ranged:
		var shape := PackedVector2Array([Vector2(0, -25), Vector2(18, -9), Vector2(13, 15), Vector2(-13, 15), Vector2(-18, -9), Vector2(0, -25)])
		draw_colored_polygon(shape, Color("#4C367F"))
		draw_polyline(shape, Color("#C096FA"), 2.0, true)
		draw_circle(Vector2(0, -7), 5, Color("#F1C5FF"), true, -1.0, true)
	else:
		draw_circle(Vector2.ZERO, 18, Color("#D95364"), true, -1.0, true)
		draw_arc(Vector2.ZERO, 18, 0, TAU, 40, Color("#FFB4C0"), 2.0, true)
		draw_circle(Vector2(-6, -3), 3, Color.WHITE, true, -1.0, true)
		draw_circle(Vector2(6, -3), 3, Color.WHITE, true, -1.0, true)
