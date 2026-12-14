extends CharacterBody2D

const Characters = preload("res://scripts/player/characters.gd")
const CharacterAbility = preload("res://scripts/player/character_ability.gd")
const HealingFeedback = preload("res://scripts/ui/healing_feedback.gd")
const HEAL_FEEDBACK_INTERVAL := 0.40

signal health_changed(current_health: float, max_health: float)
signal player_died
signal death_animation_finished
signal revive_state_changed
signal revived
signal attack_dodged
signal damage_received(amount: float)

const HURT_FLASH_SHADER = preload("res://resources/player-hurt-flash.gdshader")
var hurt_flash: ShaderMaterial
var hurt_flash_tween: Tween

@export var move_speed: float = 230.0
@export var max_health: float = 100.0
@export var invulnerability_duration: float = 0.75

const ARENA_HALF_WIDTH: float = 1500.0
const ARENA_HALF_HEIGHT: float = 1000.0
const ENEMY_COLLISION_LAYER := 2

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: CollisionShape2D = $CollisionShape2D

var ability := CharacterAbility.new()
var enemy_contact := PhysicsShapeQueryParameters2D.new()
var incoming_damage_multiplier := 1.0
var event_guard_multiplier := 1.0
var vow_guard_multiplier := 1.0
var vow_move_multiplier := 1.0
var event_move_multiplier := 1.0
var dash_left := 0.0
var dash_direction := Vector2.ZERO
var health: float
var healing_received := 0.0
var pending_heal_feedback := 0.0
var heal_feedback_left := 0.0
var damage_taken := 0.0
var death_source := ""
var revive_available := false:
	set(value):
		if revive_available != value:
			revive_available = value
			revive_state_changed.emit()
var revive_spent := false
var revive_guard_left := 0.0
var dodge_chance := 0.0
signal combat_feedback(message: String)
var invulnerability_timer: float = 0.0
var is_dead: bool = false

# Пока true, обычная ходьба не перебивает hurt или attack.
var is_playing_special_animation: bool = false


func _ready() -> void:
	if not Characters.is_classic(Characters.selected):
		Characters.selected = Characters.Kind.ARCANIST
	health = max_health

	# Слой и маска столкновений.
	collision_layer = 4
	collision_mask = 1
	# Check melee contact after enemy movement in the same physics tick.
	process_physics_priority = 1
	enemy_contact.shape = hitbox.shape
	enemy_contact.collision_mask = ENEMY_COLLISION_LAYER
	enemy_contact.margin = 0.05

	# Настройка камеры.
	var camera: Camera2D = $Camera2D
	camera.enabled = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0

	camera.limit_left = -int(ARENA_HALF_WIDTH)
	camera.limit_right = int(ARENA_HALF_WIDTH)
	camera.limit_top = -int(ARENA_HALF_HEIGHT)
	camera.limit_bottom = int(ARENA_HALF_HEIGHT)

	# Подключаем сигнал окончания анимации.
	if not animated_sprite.animation_finished.is_connected(
		_on_animation_finished
	):
		animated_sprite.animation_finished.connect(
			_on_animation_finished
		)

	# Начальное состояние.
	var custom_frames := Characters.frames_for(Characters.selected)
	if custom_frames != null:
		animated_sprite.sprite_frames = custom_frames
		animated_sprite.scale = Vector2.ONE * 0.59
		animated_sprite.position = Vector2(0, -13 if Characters.selected in [Characters.Kind.REM, Characters.Kind.RAM, Characters.Kind.FRIEREN] else -10)
		if Characters.selected in [Characters.Kind.MARIN, Characters.Kind.JINWOO, Characters.Kind.FRIEREN, Characters.Kind.CAPRI]:
			animated_sprite.position.y = -18.0
		if Characters.is_classic(Characters.selected):
			animated_sprite.scale = Vector2.ONE
			animated_sprite.position = Vector2(0.0, -27.0)
		animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		animated_sprite.play("idle")
	else:
		animated_sprite.play("walk")
		animated_sprite.stop()
	animated_sprite.frame = 0

	ability.name = "CharacterAbility"
	add_child(ability)
	hurt_flash = ShaderMaterial.new()
	hurt_flash.shader = HURT_FLASH_SHADER
	animated_sprite.material = hurt_flash

	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	elite_curse_left = maxf(0.0, elite_curse_left - delta)
	if is_dead:
		velocity = Vector2.ZERO
		return

	update_heal_feedback(delta)

	# Обновляем время неуязвимости.
	invulnerability_timer = maxf(0.0, invulnerability_timer - delta)
	revive_guard_left = maxf(0.0, revive_guard_left - delta)

	if dash_left > 0.0:
		dash_left = maxf(0.0, dash_left - delta)
		velocity = dash_direction * 760.0
		var previous := global_position
		move_and_slide()
		if ability.eva != null:
			ability.eva.hit_dash(previous, global_position)
		if ability.kind != Characters.Kind.NAZUNA:
			check_enemy_contact()
		if is_dead:
			return
		if dash_left <= 0.0 or is_on_wall():
			dash_left = 0.0
			if ability.kind == Characters.Kind.NAZUNA:
				ability.finish_nazuna_dash()
		return

	# Получаем направление движения.
	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	# Персонаж может двигаться во время attack и hurt.
	var form_speed := ability.eva.movement_scale() if ability.eva != null else 1.0
	velocity = direction * move_speed * event_move_multiplier * vow_move_multiplier * form_speed * (0.80 if elite_curse_left > 0.0 else 1.0)
	move_and_slide()
	check_enemy_contact()
	if is_dead:
		return

	# Разворачиваем спрайт по направлению движения.
	var is_throwing := ability.eva != null and animated_sprite.animation == &"spear_throw" and animated_sprite.is_playing()
	var uses_directional_cast := Characters.is_classic(ability.kind) or ability.kind in [Characters.Kind.RAM, Characters.Kind.FRIEREN, Characters.Kind.MARIN, Characters.Kind.CAPRI]
	var is_staff_casting := uses_directional_cast and animated_sprite.animation == &"cast" and animated_sprite.is_playing()
	if not is_throwing and not is_staff_casting and not is_zero_approx(direction.x):
		animated_sprite.flip_h = direction.x < 0.0

	# Специальная анимация должна доиграть до конца.
	# Не переключаем её на walk или walk_alt.
	if is_playing_special_animation and animated_sprite.is_playing():
		return
	is_playing_special_animation = false

	if ability.eva != null or Characters.SPRITE_FRAMES.has(ability.kind):
		var movement := &"walk" if ability.kind == Characters.Kind.NAZUNA else &"run"
		var animation := &"idle" if direction.is_zero_approx() else movement
		if animated_sprite.animation != animation or not animated_sprite.is_playing():
			animated_sprite.play(animation)
		return

	# Обычные анимации ходьбы.
	if direction == Vector2.ZERO:
		if animated_sprite.animation != "walk":
			animated_sprite.play("walk")
		elif not animated_sprite.is_playing():
			animated_sprite.play("walk")
	else:
		if animated_sprite.animation != "walk_alt":
			animated_sprite.play("walk_alt")
		elif not animated_sprite.is_playing():
			animated_sprite.play("walk_alt")


func check_enemy_contact() -> void:
	if invulnerability_timer > 0.0 or hitbox.disabled:
		return
	enemy_contact.transform = hitbox.global_transform
	var source: Node2D
	var damage := 0.0
	for hit in get_world_2d().direct_space_state.intersect_shape(enemy_contact, 16):
		var enemy := hit["collider"] as CollisionObject2D
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion() or not enemy.is_in_group("enemies"):
			continue
		if enemy.get_meta(&"frozen", false) or not enemy.has_method("get_contact_damage"):
			continue
		var shape_owner := enemy.shape_find_owner(hit["shape"])
		var enemy_hitbox := enemy.shape_owner_get_owner(shape_owner) as CollisionShape2D
		if enemy_hitbox == null or enemy_hitbox.disabled:
			continue
		# Ignore stale physics candidates when a body was moved in this tick.
		if not hitbox.shape.collide(hitbox.global_transform, enemy_hitbox.shape, enemy_hitbox.global_transform):
			continue
		var amount: float = enemy.get_contact_damage()
		if amount > damage:
			source = enemy
			damage = amount
	if source == null:
		return
	var previous := health
	var damage_before := damage_taken
	var source_name := str(source.get_meta(&"damage_name", "Столкновение с врагом"))
	take_damage(damage, false, source_name)
	if damage_taken > damage_before and source.has_method("on_contact_dealt"):
		source.on_contact_dealt(self, damage_taken - damage_before)
	if health < previous and source.has_method("play_contact_attack"):
		source.play_contact_attack()


func start_nazuna_dash() -> void:
	start_character_dash(0.24)


func start_eva_dash() -> void:
	start_character_dash(0.21)


func start_character_dash(duration: float) -> void:
	dash_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dash_direction.is_zero_approx():
		dash_direction = Vector2.LEFT if animated_sprite.flip_h else Vector2.RIGHT
	if absf(dash_direction.x) > 0.01:
		animated_sprite.flip_h = dash_direction.x < 0.0
	dash_left = duration
	play_special_animation("dash")


var healing_multiplier := 1.0
var elite_curse_left := 0.0


func restore_health(amount: float) -> void:
	amount *= healing_multiplier
	if is_dead or amount <= 0.0 or health >= max_health:
		return
	var restored := minf(amount, max_health - health)
	health += restored
	healing_received += restored
	pending_heal_feedback += restored
	if heal_feedback_left <= 0.0:
		if restored >= 1.0:
			show_heal_feedback()
		else:
			heal_feedback_left = HEAL_FEEDBACK_INTERVAL
	health_changed.emit(health, max_health)


func update_heal_feedback(delta: float) -> void:
	if heal_feedback_left <= 0.0:
		return
	heal_feedback_left = maxf(0.0, heal_feedback_left - delta)
	if heal_feedback_left == 0.0 and pending_heal_feedback > 0.0:
		show_heal_feedback()


func show_heal_feedback() -> void:
	HealingFeedback.spawn(self, pending_heal_feedback)
	pending_heal_feedback = 0.0
	heal_feedback_left = HEAL_FEEDBACK_INTERVAL


func take_slime_wall_hit() -> void:
	take_damage(max_health * 0.5, true, "Волна слаймов")


func play_hurt_flash() -> void:
	if hurt_flash_tween != null:
		hurt_flash_tween.kill()
	var intensity := GameSettings.hit_effect_strength()
	hurt_flash.set_shader_parameter("flash_amount", intensity)
	if intensity <= 0.0:
		return
	hurt_flash_tween = create_tween()
	hurt_flash_tween.tween_interval(0.08)
	hurt_flash_tween.tween_property(hurt_flash, "shader_parameter/flash_amount", 0.0, 0.13)


func take_damage(amount: float, ignore_defenses: bool = false, source: String = "Атака") -> void:
	if is_dead or revive_guard_left > 0.0:
		return

	# Не принимаем урон во время неуязвимости.
	if not ignore_defenses:
		if invulnerability_timer > 0.0 or (dash_left > 0.0 and ability.kind == Characters.Kind.NAZUNA):
			return
		amount *= incoming_damage_multiplier * event_guard_multiplier * vow_guard_multiplier
		if dodge_chance > 0.0 and ability.damage_after_ability(amount, false) > 0.0 and randf() < dodge_chance:
			invulnerability_timer = 0.32
			attack_dodged.emit()
			return
		amount = ability.damage_after_ability(amount)
	if amount <= 0.0:
		return

	var actual := minf(health, amount)
	damage_taken += actual
	health -= actual
	play_hurt_flash()
	damage_received.emit(actual)
	invulnerability_timer = invulnerability_duration

	health_changed.emit(health, max_health)

	if health <= 0.0:
		if revive_available:
			revive_spent = true
			revive_available = false
			revive_guard_left = 1.6
			invulnerability_timer = revive_guard_left
			restore_health(max_health * 0.40)
			revived.emit()
			combat_feedback.emit("Второй шанс · здоровье восстановлено")
			return
		death_source = source
		die()
		return
	combat_feedback.emit("%s · −%d HP" % [source, ceili(actual)])

	# Проигрываем hurt при получении урона.
	play_special_animation("hurt")


func die() -> void:
	if is_dead:
		return

	is_dead = true
	dash_left = 0.0
	ability.cancel_effect()
	is_playing_special_animation = true
	velocity = Vector2.ZERO

	# Арена ставится на паузу, а спрайт продолжает анимацию смерти.
	var frames := animated_sprite.sprite_frames
	var has_death_animation := frames.has_animation(&"death") and frames.get_frame_count(&"death") > 0
	if has_death_animation:
		animated_sprite.process_mode = Node.PROCESS_MODE_ALWAYS
		animated_sprite.play(&"death")

	player_died.emit()
	if not has_death_animation:
		death_animation_finished.emit()
	print("Персонаж погиб!")


func play_quest_attack_animation() -> void:
	if is_dead:
		return

	match ability.kind:
		Characters.Kind.NAZUNA:
			play_special_animation("attack_slash")
		Characters.Kind.REM, Characters.Kind.EVA:
			pass
		Characters.Kind.GOJO, Characters.Kind.RAM, Characters.Kind.FRIEREN, Characters.Kind.MARIN, Characters.Kind.CAPRI:
			play_special_animation("cast")
		_:
			play_special_animation("attack")


func play_special_animation(animation_name: String, playback_speed: float = 1.0) -> void:
	if is_dead:
		return

	if not animated_sprite.sprite_frames.has_animation(animation_name):
		push_warning(
			"У AnimatedSprite2D отсутствует анимация: "
			+ animation_name
		)
		return

	is_playing_special_animation = true
	animated_sprite.play(animation_name, playback_speed)


func _on_animation_finished() -> void:
	if not is_dead:
		is_playing_special_animation = false
	elif animated_sprite.animation == &"death":
		death_animation_finished.emit()
