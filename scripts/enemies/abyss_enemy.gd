extends "res://scripts/enemies/animated_melee.gd"

const Hazard = preload("res://scripts/enemies/ground_threat.gd")
const Effects = preload("res://scripts/enemies/abyss_effects.gd")
const DASH_TIME := 0.41
const DASH_SPEED := 590.0
const DASH_WINDUP := 0.65
const CAST_TIME := 0.85

enum Form { KNIGHT, NECROMANCER, BLIGHT, SENTINEL }
@export var kind := Form.KNIGHT
var special_left := 2.0
var dash_left := 0.0
var summoning := false
var impact_left := 0.0


func _ready() -> void:
	super()
	sprite.frame_changed.connect(_on_pose_changed)
	add_to_group("abyss_" + str(kind))
	special_left = randf_range(1.0, 3.0)


func _physics_process(delta: float) -> void:
	if defeated or not is_instance_valid(target) or target.is_dead:
		return
	if get_meta(&"frozen", false):
		sprite.speed_scale = 0.0
		return
	if sprite.speed_scale == 0.0:
		sprite.speed_scale = 1.0
	impact_left = maxf(0.0, impact_left - delta)
	if dash_left > 0.0:
		impact_left = 0.07
		velocity = aim * DASH_SPEED
		if move_and_collide(velocity * minf(delta, dash_left)) != null:
			dash_left = 0.0
		dash_left = maxf(0.0, dash_left - delta)
		if dash_left <= 0.0:
			play_animation(&"recover")
		route_left = 0.0
		queue_redraw()
		return
	special_left -= delta
	if special_left <= 0.0 and windup_left <= 0.0:
		var distance := global_position.distance_to(target.global_position)
		var dash := kind == Form.KNIGHT and distance > 90.0 and distance < 275.0
		summoning = kind == Form.NECROMANCER and distance < 420.0
		if dash or summoning:
			aim = global_position.direction_to(target.global_position)
			sprite.flip_h = aim.x < 0
			velocity = Vector2.ZERO
			windup_left = CAST_TIME if summoning else DASH_WINDUP
			special_left = 8.0 if summoning else 5.2
			play_animation(&"cast" if summoning else &"windup")
	var facing := sprite.flip_h
	super(delta)
	if sprite.is_playing() and (sprite.animation in ATTACKS or sprite.animation in [&"recover", &"release"]):
		sprite.flip_h = facing
	if sprite.animation == &"walk":
		sprite.speed_scale = clampf(velocity.length() / maxf(move_speed, 1.0), 0.5, 1.45)


func play_animation(animation: StringName) -> bool:
	# Урон и касание не должны прерывать показ уже намеченного рывка или призыва.
	if animation in [&"attack", &"hurt"] and (windup_left > 0.0 or dash_left > 0.0):
		return false
	if sprite.animation in [&"recover", &"release"] and sprite.is_playing() and animation in [&"idle", &"walk"]:
		return true
	if animation == &"attack" and is_instance_valid(target):
		var dx := target.global_position.x - global_position.x
		if absf(dx) > 1.0:
			sprite.flip_h = dx < 0
	var played := super(animation)
	if played and sprite.animation != &"walk":
		sprite.speed_scale = 1.0
	return played


func _on_pose_changed() -> void:
	var attack := ATTACKS.find(sprite.animation)
	if attack < 0 or attack >= attack_impact_frames.size() or sprite.frame != attack_impact_frames[attack]:
		return
	var effect := Effects.new()
	var side := -1.0 if sprite.flip_h else 1.0
	effect.scale.x = side
	match kind:
		Form.KNIGHT:
			effect.position = Vector2(30 * side, -24)
		Form.NECROMANCER:
			effect.position = Vector2(35 * side, -30)
			effect.extent = Vector2(42, 42)
			effect.modulate = Color(0.7, 1.3, 0.55)
		Form.BLIGHT:
			effect.position = Vector2(24 * side, -12)
			effect.extent = Vector2(40, 32)
			effect.first_frame = Effects.STONE
			effect.modulate = Color(0.62, 1.55, 0.36)
		Form.SENTINEL:
			effect.first_frame = Effects.STONE
			effect.position = Vector2(8 * side, -5) if attack == 1 else Vector2(41 * side, -33)
			effect.extent = Vector2(96, 65) if attack == 1 else Vector2(62, 62)
			effect.lifetime = 0.33
	add_child(effect)


func reposition_offscreen(point: Vector2) -> void:
	sprite.stop()
	super(point)
	dash_left = 0.0
	summoning = false
	impact_left = 0.0
	queue_redraw()


func resolve_attack() -> void:
	if summoning:
		get_tree().call_group("game_manager", "summon_minions", self)
		summoning = false
		play_animation(&"release")
		var flare := Effects.new()
		flare.first_frame = Effects.SEAL
		flare.position = Vector2(-32 if sprite.flip_h else 32, -40)
		flare.extent = Vector2(52, 52)
		flare.lifetime = 0.36
		add_child(flare)
	else:
		dash_left = DASH_TIME
		play_animation(&"dash")


func get_contact_damage() -> float:
	return super() * (1.45 if impact_left > 0.0 else 1.0)


func die() -> void:
	if not defeated and kind == Form.BLIGHT and is_instance_valid(target):
		var poison := Hazard.new()
		poison.position = get_parent().to_local(global_position)
		poison.player = target
		poison.damage = contact_damage * 0.45
		if is_in_group("arena_test_effects"):
			poison.add_to_group("arena_test_effects")
		get_parent().add_child(poison)
	super()


func _draw() -> void:
	if defeated:
		return
	draw_foot_shadow(26.0 if kind == Form.SENTINEL else 19.0)
	if windup_left > 0.0 and summoning:
		var t := 1.0 - windup_left / CAST_TIME
		var size := Vector2(105, 68) * (0.65 + 0.35 * smoothstep(0.0, 0.55, t))
		var reveal := smoothstep(0.08, 0.42, t)
		var fire := smoothstep(0.54, 0.93, t)
		Effects.stamp(self, Effects.SEAL, Vector2.ZERO, size, 1.0 - reveal)
		Effects.stamp(self, Effects.SEAL + 1, Vector2.ZERO, size, reveal * (1.0 - fire))
		Effects.stamp(self, Effects.SEAL + 2, Vector2.ZERO, size, fire)
	elif windup_left > 0.0:
		var charge := 1.0 - windup_left / DASH_WINDUP
		var reach := DASH_TIME * DASH_SPEED
		draw_set_transform(Vector2.ZERO, aim.angle())
		var size := Vector2(reach, 56)
		var center := Vector2(reach * 0.5, 0)
		Effects.lane(self, Effects.DASH_LANE, center, size, Color(1, 1, 1, 0.67 + 0.33 * charge))
		var spark := Vector2(reach * charge, 0)
		Effects.stamp(self, Effects.STONE, spark, Vector2(35, 29), 0.85)
		draw_set_transform(Vector2.ZERO)
	elif dash_left > 0.0:
		var echo := sprite.sprite_frames.get_frame_texture(&"dash", sprite.frame)
		var trail := minf(1.0, (DASH_TIME - dash_left) * 11.0)
		for index in range(3, 0, -1):
			draw_set_transform(sprite.position - aim * 17.0 * index * trail, 0.0, Vector2(-1 if sprite.flip_h else 1, 1))
			draw_texture(echo, -echo.get_size() * 0.5, Color(0.32, 1.6, 2.0, 0.43 / index))
		draw_set_transform(Vector2.UP * 21, aim.angle())
		Effects.lane(self, Effects.DASH_LANE, Vector2(-18, 0), Vector2(126, 40), Color(1, 1, 1, 0.86))
		draw_set_transform(Vector2.ZERO)
