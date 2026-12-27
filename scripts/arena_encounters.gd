extends RefCounted

const Hazard = preload("res://scripts/enemies/ground_threat.gd")
const Director = preload("res://scripts/arena_event_director.gd")
const Kind = Director.Kind
const Icons = preload("res://scripts/ui/seal_icons.gd")
const Night = preload("res://resources/eclipse_event.gdshader")

var shade: ColorRect
var marked: Array[WeakRef] = []
var cracks: Array[WeakRef] = []
var raiders: Array[WeakRef] = []
var side := Vector2.RIGHT
var remaining := 0
var cooldown := 0.0
var bounty := 0
var preview := false


func begin(game, plan: Dictionary, practice: bool) -> String:
	preview = practice
	cooldown = 1.0
	side = Vector2.from_angle(float(plan.variant) * PI / 2.0)
	match plan.kind:
		Kind.ECLIPSE:
			game.event_experience_bonus += 2
			shade = ColorRect.new()
			shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var material := ShaderMaterial.new()
			material.shader = Night
			shade.material = material
			game.hud.hud_canvas.add_child(shade)
			game.hud.hud_canvas.move_child(shade, 0)
			shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			shade.modulate.a = 0.0
			update_center(game.player)
			shade.create_tween().tween_property(shade, "modulate:a", 1.0, 0.85)
			return "+2 опыта с каждой сферы"
		Kind.GOLD_RUSH:
			bounty = maxi(3, roundi(float(plan.reward) * 0.55))
			remaining = int(plan.count) + 2
			for enemy in game.get_tree().get_nodes_in_group("regular_enemies"):
				mark(game, enemy)
				if remaining == 0:
					break
			return "За метку +%d эссенции" % bounty
		Kind.INVASION:
			remaining = 4
			return "Четыре волны · скорость +18%, щит 20%"
		Kind.FRACTURE:
			return "Удар через 1,35 с · −%d%% макс. HP" % roundi(plan.strength * 100.0)
	return ""


func update_center(hero: Node2D) -> void:
	var material := shade.material as ShaderMaterial
	material.set_shader_parameter("center", hero.get_global_transform_with_canvas().origin / shade.size.max(Vector2.ONE))
	material.set_shader_parameter("aspect", shade.size.x / maxf(1, shade.size.y))


func mark(game, enemy) -> void:
	if not is_instance_valid(game) or remaining <= 0 or enemy.defeated or enemy.experience_reward <= 0 or enemy.is_in_group("champions") or enemy.has_node("Bounty"):
		return
	var badge := Sprite2D.new()
	badge.name = "Bounty"
	badge.texture = Icons.menu("diamond")
	badge.position = Vector2(0, -68)
	badge.z_index = 5
	enemy.add_child(badge)
	enemy.slain.connect(collect.bind(game), CONNECT_ONE_SHOT)
	marked.append(weakref(enemy))
	remaining -= 1


func collect(at: Vector2, game) -> void:
	if not preview:
		game.essence_earned += bounty
	game.hud.show_cache_loot(at, false, 0, bounty, preview)


func update(game, plan: Dictionary, delta: float, rng: RandomNumberGenerator) -> void:
	if plan.kind == Kind.ECLIPSE:
		update_center(game.player)
		return
	cooldown -= delta
	if cooldown > 0.0:
		return
	if plan.kind == Kind.FRACTURE:
		cooldown = float(plan.interval)
		var crack := Hazard.new()
		crack.fissure = true
		crack.player = game.player
		crack.damage = game.player.max_health * float(plan.strength)
		crack.position = game.to_local(game.player.global_position)
		crack.rotation = rng.randf_range(0, PI)
		game.add_child(crack)
		cracks.append(weakref(crack))
	elif plan.kind == Kind.INVASION and remaining > 0 and not is_instance_valid(game.active_boss):
		cooldown = 4.0
		remaining -= 1
		var occupied: Array[Vector2] = []
		for i in range(int(plan.count) + 1):
			if game.get_tree().get_node_count_in_group("enemies") >= game.max_enemies:
				break
			var anchor := occupied[0] if not occupied.is_empty() else Vector2.INF
			var point: Vector2 = game.get_enemy_spawn_position(anchor, occupied, side)
			if not point.is_finite():
				break
			occupied.append(point)
			var enemy: Node2D = game.spawn_regular_enemy(point, false, preview)
			raiders.append(weakref(enemy))
			enemy.event_speed_scale = 1.18
			enemy.event_health_buffer = enemy.max_health * 0.20
			enemy.modulate = Color("#D7BEFF")
			if preview:
				enemy.add_to_group("arena_test_effects")
		side = side.rotated(PI if remaining % 2 == 1 else PI * 0.5)


func finish() -> void:
	if is_instance_valid(shade) and shade.is_inside_tree():
		var fade := shade.create_tween()
		fade.tween_property(shade, "modulate:a", 0.0, 0.45)
		fade.tween_callback(shade.queue_free)
		shade = null
	for ref in marked:
		var mob = ref.get_ref()
		if is_instance_valid(mob):
			if mob.slain.is_connected(collect):
				mob.slain.disconnect(collect)
			var badge = mob.get_node_or_null("Bounty")
			if badge:
				badge.queue_free()
	for ref in raiders:
		var mob = ref.get_ref()
		if is_instance_valid(mob):
			if preview:
				mob.queue_free()
			else:
				mob.event_speed_scale = 1.0
				mob.event_health_buffer = 0.0
				mob.modulate = Color.WHITE
	raiders.clear()
	for ref in cracks:
		var crack = ref.get_ref()
		if is_instance_valid(crack):
			crack.queue_free()
	marked.clear()
	cracks.clear()
	remaining = 0
