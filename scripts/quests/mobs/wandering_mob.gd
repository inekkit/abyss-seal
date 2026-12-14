extends CharacterBody2D

var practice := false

const Moonwell = preload("res://scripts/quests/moonwell.gd")

const Bolt = preload("res://scripts/enemies/enemy_bolt.gd")
const ATTACK_RANGE := 405.0
const WINDUP := 0.48
const CombatStats = preload("res://scripts/combat_stats.gd")
const DamageMarker = preload("res://scripts/ui/damage_marker.gd")

@export var move_speed: float = 65.0
@export var max_health: float = 100.0
@export var contact_damage: float = 10.0
@export var experience_reward: int = 2

@export_range(0, 2) var school := 0
@export var mage_title := "Маг испытания"

var health: float
var target: Node2D

var wander_direction: Vector2 = Vector2.ZERO
var wander_time_left: float = 0.0
var attack_left := 0.0
var windup_left := 0.0
var attack_direction := Vector2.RIGHT

@onready var animation: AnimatedSprite2D = $Animation
@onready var health_bar: ProgressBar = $HealthBarPivot/HealthBar


func _ready() -> void:
	health = max_health
	set_meta(&"damage_name", mage_title)

	add_to_group("enemies")
	add_to_group("quest_mobs")

	collision_layer = 2
	collision_mask = 1

	health_bar.max_value = max_health
	health_bar.value = health

	if animation.sprite_frames != null:
		if animation.sprite_frames.has_animation("walk"):
			animation.play("walk")

	_choose_wander_direction()
	attack_left = randf_range(1.8, 3.1)


func _physics_process(delta: float) -> void:
	if get_meta(&"frozen", false):
		velocity = Vector2.ZERO
		return

	if windup_left > 0.0:
		windup_left = maxf(0.0, windup_left - delta)
		if windup_left <= 0.0:
			shoot_bolt()
		queue_redraw()
		return
	attack_left -= delta
	if attack_left <= 0.0 and is_instance_valid(target) and not target.is_dead and global_position.distance_to(target.global_position) <= ATTACK_RANGE:
		var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position, 1)
		if get_world_2d().direct_space_state.intersect_ray(query).is_empty():
			attack_direction = global_position.direction_to(target.global_position)
			if not attack_direction.is_zero_approx():
				animation.flip_h = attack_direction.x < 0.0
				windup_left = WINDUP
				queue_redraw()
				return
	_wander(delta)


func shoot_bolt() -> void:
	attack_left = randf_range(3.0, 4.5)
	if not is_instance_valid(target) or target.is_dead:
		return
	var bolt := Bolt.new()
	bolt.player = target
	bolt.direction = attack_direction
	bolt.school = school
	bolt.speed = 302.0
	bolt.damage = 0.0 if practice else contact_damage * 0.72
	bolt.source_name = mage_title
	bolt.position = (get_parent() as Node2D).to_local(global_position + attack_direction * 16.0)
	get_parent().add_child(bolt)


func _draw() -> void:
	if windup_left <= 0.0:
		return
	var glow := 1.0 - windup_left / WINDUP
	var at := Vector2(attack_direction.x * 15.0, -29.0)
	var tint: Color = Bolt.SCHOOL_TINTS[school]
	draw_circle(at, 8.0 + glow * 8.0, Color(tint, 0.24 + glow * 0.25), true, -1.0, true)
	draw_arc(at, 11.0 + 3.0 * glow, 0.0, TAU, 24, Color(tint, 0.82), 2.0, true)


func get_contact_damage() -> float:
	return 0.0 if practice else contact_damage


func _wander(delta: float) -> void:
	wander_time_left -= delta

	if wander_time_left <= 0.0:
		_choose_wander_direction()

	var slow := minf(float(get_meta(&"chill_speed", 1.0)), float(get_meta(&"flower_slow", 1.0)))
	velocity = wander_direction * move_speed * minf(slow, Moonwell.slow_at(self))

	if velocity.x != 0.0:
		animation.flip_h = velocity.x < 0.0

	move_and_slide()

	if is_on_wall():
		_choose_wander_direction()


func _choose_wander_direction() -> void:
	wander_direction = Vector2.from_angle(
		randf_range(0.0, TAU)
	).normalized()

	wander_time_left = randf_range(1.5, 4.0)


func take_damage(amount: float, bonus_crit := 0.0) -> void:
	if is_queued_for_deletion() or amount <= 0.0:
		return
	var result := Vector2(amount, 0.0) if practice else CombatStats.resolve_hit(self, amount, bonus_crit)
	amount = result.x
	DamageMarker.spawn(self, minf(health, amount), 76.0, false, result.y > 0.0)
	if not practice:
		get_tree().call_group("game_manager", "record_enemy_hit", minf(health, amount), amount >= health)
	health -= amount
	health = maxf(health, 0.0)

	health_bar.value = health

	if health <= 0.0:
		die()
	else:
		var flash := create_tween()
		animation.self_modulate = Color(1.55, 1.22, 1.3)
		flash.tween_property(animation, "self_modulate", Color.WHITE, 0.17)


func die() -> void:
	if is_queued_for_deletion():
		return
	queue_free()
	if not practice:
		get_tree().call_group("game_manager", "drop_experience_orb", global_position, experience_reward)
	get_tree().call_group("game_manager", "on_quest_mob_died", self)
