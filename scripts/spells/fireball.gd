extends Area2D

signal purple_detonated(at: Vector2)

const BuildArt = preload("res://scripts/ui/build_art.gd")
const SPELL_ART = preload("res://art/spells/spell-effects.png")
const FireImpact = preload("res://scripts/spells/fire_impact.gd")
const SpellTrajectory = preload("res://scripts/spells/spell_trajectory.gd")
const CapriVisual = preload("res://scripts/spells/capri_effect.gd")
const CapriTrace = preload("res://scripts/spells/capri_trace.gd")
const Characters = preload("res://scripts/player/characters.gd")
const GOJO_TEXTURES := [
	preload("res://resources/inactive_effect_texture.tres"),
	preload("res://resources/inactive_effect_texture.tres"),
	preload("res://resources/inactive_effect_texture.tres"),
]
const GOJO_COLORS := [Color("#4B93FF"), Color("#FF456F"), Color("#AD64FF")]
const GOJO_CORES := [Color("#C7EDFF"), Color("#FFE0EA"), Color("#F5DDFF")]
const PURPLE_RADIUS := 33.0
const PURPLE_BLAST_RADIUS := 138.0

@export var speed := 450.0
@export var damage := 25.0
@export var lifetime := 3.0

var direction := Vector2.ZERO
var rune_curve := 0.0
var guided_target_id := 0
var kind: int = Characters.Kind.ARCANIST
var elapsed_time := 0.0
var trajectory: SpellTrajectory
var gojo_spell := Characters.GojoSpell.BLUE
var flashes_enabled := true
var wind_hits_left := 3
var capri_trace_duration := 5.0
var wind_falloff := 0.78
var wind_retention_bonus := 0.0
var cinder_radius := 40.0
var cinder_power := 0.14
var chill_time := 2.0
var chill_speed := 0.55
var red_radius_scale := 1.0
var purple_radius_scale := 1.0
var trace_bonus := 0.22
var evolution := ""
var art_evolution_override := -1
var ignore_body_id := 0
var returning := false
var evolution_hits: Dictionary[int, bool] = {}
var evolution_impact: Callable
var wind_hit_ids: Dictionary[int, bool] = {}


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	rotation = direction.angle()
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if kind == Characters.Kind.GOJO:
		var shape := CircleShape2D.new()
		shape.radius = PURPLE_RADIUS if gojo_spell == Characters.GojoSpell.PURPLE else 15.0
		$CollisionShape2D.shape = shape
	elif kind == Characters.Kind.RAM:
		var blade := CapsuleShape2D.new()
		blade.radius = 10.0
		blade.height = 52.0
		$CollisionShape2D.shape = blade
		wind_falloff = minf(0.97, (0.90 if wind_hits_left > 3 else 0.78) + wind_retention_bonus)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	var step := minf(delta, lifetime - elapsed_time)
	elapsed_time += step
	var guide := instance_from_id(guided_target_id) as Node2D
	if guide != null and not guide.is_queued_for_deletion():
		var heading := global_position.direction_to(guide.global_position)
		if rune_curve != 0.0 and global_position.distance_squared_to(guide.global_position) > 55.0 ** 2:
			heading = heading.rotated(rune_curve * 0.55 * sin(PI * elapsed_time / lifetime))
		if not heading.is_zero_approx():
			direction = heading
			rotation = direction.angle()
		if global_position.distance_to(guide.global_position) <= speed * step + 8.0:
			_on_body_entered(guide)
			if not is_queued_for_deletion():
				guided_target_id = 0
			return
	elif rune_curve != 0.0:
		direction = SpellTrajectory.spiral_direction(direction, rune_curve, step / lifetime)
		rotation = direction.angle()
	if returning:
		var caster: Node2D = get_tree().get_first_node_in_group("game_manager").player
		if caster == null or global_position.distance_squared_to(caster.global_position) < 22.0 ** 2:
			queue_free()
			return
		direction = global_position.direction_to(caster.global_position)
		rotation = direction.angle()
	global_position += direction * speed * step
	if elapsed_time >= lifetime:
		if evolution == "endless_vortex" and not returning:
			returning = true
			guided_target_id = 0
			rune_curve = 0.0
			damage *= 0.50
			elapsed_time = 0.0
			lifetime = minf(1.6, lifetime + 0.5)
			evolution_hits.clear()
			return
		if kind == Characters.Kind.GOJO and gojo_spell == Characters.GojoSpell.PURPLE:
			var offset := trajectory.offset_at(18.0 + elapsed_time * speed) if trajectory != null else Vector2.ZERO
			detonate_purple(global_position, global_position + offset)
		queue_free()
		return
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if is_queued_for_deletion() or body.is_queued_for_deletion() or body.get_instance_id() == ignore_body_id or not body.is_in_group("enemies"):
		return
	var guide := instance_from_id(guided_target_id) as Node2D
	if guide != null and not guide.is_queued_for_deletion() and body != guide:
		return
	if kind == Characters.Kind.RAM:
		hit_with_wind(body)
		return
	if kind == Characters.Kind.CAPRI:
		hit_with_signal(body)
		return
	if evolution in ["phoenix_flame", "endless_vortex"]:
		if evolution_hits.has(body.get_instance_id()):
			return
		evolution_hits[body.get_instance_id()] = true
	var hit_center := SpellTrajectory.body_center(body)
	var target_ground := body.global_position
	var bonus := 1.25 if kind == Characters.Kind.ICE and body.get_meta(&"frozen", false) else 1.0
	body.call("take_damage", damage * bonus)
	if kind == Characters.Kind.ARCANIST:
		show_impact(hit_center)
		splash_damage(target_ground, cinder_radius, cinder_power, body)
	elif kind == Characters.Kind.GOJO:
		if gojo_spell == Characters.GojoSpell.PURPLE:
			detonate_purple(target_ground, hit_center, body)
		else:
			apply_gojo_impact(body, hit_center)
	if kind == Characters.Kind.ICE and not body.is_queued_for_deletion():
		apply_chill(body)
	if evolution_impact.is_valid() and not evolution.is_empty():
		evolution_impact.call_deferred(evolution, target_ground, direction, damage, body.get_instance_id())
	if evolution == "endless_vortex":
		return
	if evolution == "phoenix_flame" and evolution_hits.size() < 3:
		damage *= 0.76
		return
	queue_free()


func hit_with_signal(body: Node2D) -> void:
	var hit_center := SpellTrajectory.body_center(body)
	var traced := CapriTrace.get_mark(body) != null
	body.call("take_damage", damage * (1.0 + trace_bonus if traced else 1.0))
	if not body.is_queued_for_deletion() and body.is_in_group("enemies"):
		CapriTrace.attach_to(body, capri_trace_duration)
	var hit := CapriVisual.new()
	hit.radius = 27.0
	hit.burst = true
	hit.position = (get_parent() as Node2D).to_local(hit_center)
	get_parent().add_child(hit)
	queue_free()


func hit_with_wind(body: Node2D) -> void:
	var id := body.get_instance_id()
	if wind_hit_ids.has(id):
		return
	wind_hit_ids[id] = true
	var hit_center := SpellTrajectory.body_center(body)
	body.call("take_damage", damage)
	var impact := FireImpact.new()
	impact.position = (get_parent() as Node2D).to_local(hit_center)
	impact.angle = rotation
	impact.hot_color = Color("#F598CE")
	impact.core_color = Color("#D8FFEC")
	impact.radius_scale = 0.72
	impact.arcane = true
	get_parent().add_child(impact)
	wind_hits_left -= 1
	damage *= wind_falloff
	if wind_hits_left == 0:
		queue_free()


func show_impact(hit_center: Vector2) -> void:
	var impact := FireImpact.new()
	impact.position = (get_parent() as Node2D).to_local(hit_center)
	impact.angle = rotation
	if kind == Characters.Kind.ARCANIST:
		impact.radius_scale = cinder_radius / 27.0
	if kind == Characters.Kind.GOJO:
		impact.hot_color = GOJO_COLORS[gojo_spell]
		impact.core_color = GOJO_CORES[gojo_spell]
		impact.radius_scale = 1.05 if gojo_spell == Characters.GojoSpell.BLUE else 2.25 * red_radius_scale
		impact.arcane = true
	get_parent().add_child(impact)


func apply_gojo_impact(primary: Node2D, hit_center: Vector2) -> void:
	show_impact(hit_center)
	if gojo_spell == Characters.GojoSpell.BLUE:
		if not primary.is_queued_for_deletion() and primary.is_in_group("enemies"):
			apply_chill(primary)
		return
	splash_damage(global_position, 65.0 * red_radius_scale, 0.42, primary)


func splash_damage(ground: Vector2, radius: float, power: float, primary: Node2D) -> void:
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if enemy != primary and not enemy.is_queued_for_deletion() and ground.distance_squared_to(enemy.global_position) <= radius * radius:
			enemy.call("take_damage", damage * power)


func detonate_purple(ground: Vector2, core_at: Vector2, primary: Node2D = null) -> void:
	var impact := FireImpact.new()
	impact.position = (get_parent() as Node2D).to_local(ground)
	impact.blast_radius = PURPLE_BLAST_RADIUS * purple_radius_scale
	impact.blast_core_offset = core_at - ground
	impact.flashes_enabled = flashes_enabled
	impact.hot_color = GOJO_COLORS[Characters.GojoSpell.PURPLE]
	impact.core_color = GOJO_CORES[Characters.GojoSpell.PURPLE]
	impact.angle = rotation
	get_parent().add_child(impact)
	splash_damage(ground, impact.blast_radius, 0.70, primary)
	purple_detonated.emit(ground)


func apply_chill(enemy: Node2D) -> void:
	var chill := enemy.get_node_or_null("ChillStatus") as Timer
	if chill == null:
		chill = Timer.new()
		chill.name = "ChillStatus"
		chill.one_shot = true
		enemy.add_child(chill)

		var frost_ring := Line2D.new()
		frost_ring.default_color = Color("#8FE5FA", 0.70)
		frost_ring.width = 2.0
		frost_ring.closed = true
		frost_ring.antialiased = true
		for index in range(8):
			frost_ring.add_point(Vector2.from_angle(TAU * index / 8.0) * Vector2(25.0, 14.0) + Vector2(0, 8))
		enemy.add_child(frost_ring)

		chill.timeout.connect(func() -> void:
			enemy.remove_meta(&"chill_speed")
			frost_ring.queue_free()
			chill.queue_free()
		)
	enemy.set_meta(&"chill_speed", chill_speed)
	chill.start(chill_time)


func _draw() -> void:
	var slot := art_evolution_override
	if slot < 0:
		slot = {"meteor_barrage": 0, "phoenix_flame": 1, "endless_vortex": 6, "rune_storm": 7}.get(evolution, -1)
	if slot >= 0:
		var span := Vector2(68, 44) if evolution == "meteor_barrage" else Vector2(46, 31)
		if evolution == "phoenix_flame":
			for index in range(3, 0, -1):
				var span_fade := span * (1.0 - index * 0.16)
				var at := Vector2(-index * 13, 0) - span_fade * 0.5
				draw_texture_rect(BuildArt.effect(1), Rect2(at, span_fade), false, Color(1, 0.62, 0.31, 0.36 / index))
		draw_texture_rect(BuildArt.effect(slot), Rect2(-span * 0.5, span), false, Color(1, 1, 1, 0.84))
		return
	var frame := int(elapsed_time * 19.0) % 8
	var offset := Vector2.ZERO
	if trajectory != null:
		offset = trajectory.offset_at(18.0 + elapsed_time * speed).rotated(-rotation)
	draw_set_transform(offset)
	match kind:
		Characters.Kind.CAPRI:
			if trajectory != null and 18.0 + elapsed_time * speed < trajectory.target_distance:
				var axis := direction * trajectory.target_distance + trajectory.target_offset - trajectory.muzzle_offset
				draw_set_transform(offset, angle_difference(rotation, axis.angle()))
			draw_texture_rect_region(CapriVisual.ART, Rect2(-42, -20, 54, 40), CapriVisual.region(0))
			var flicker := 0.55 + 0.40 * sin(elapsed_time * 27.0)
			draw_line(Vector2(-39, 3), Vector2(1, 0), Color("#EB7BCB", flicker), 1.4, true)
		Characters.Kind.GOJO:
			draw_gojo_sphere(offset)
		Characters.Kind.RAM:
			draw_wind_blade()
		Characters.Kind.ARCANIST:
			draw_circle(Vector2(-4.0, 0.0), 18.0, Color(1.0, 0.27, 0.10, 0.11), true, -1.0, true)
			draw_circle(Vector2(-0.5, 0.0), 12.0, Color(1.0, 0.54, 0.18, 0.12), true, -1.0, true)
			draw_texture_rect_region(SPELL_ART, Rect2(-46, -22, 67, 44), Rect2(frame * 48, 0, 48, 32))
		Characters.Kind.ICE:
			draw_texture_rect_region(SPELL_ART, Rect2(-32, -20, 61, 40), Rect2(0, 32, 48, 32))
		Characters.Kind.RUNES:
			draw_circle(Vector2.ZERO, 13, Color(0.48, 1.0, 0.79, 0.15), true, -1.0, true)
			draw_texture_rect_region(SPELL_ART, Rect2(-29, -19, 57, 38), Rect2(frame * 48, 64, 48, 32))


func draw_wind_blade() -> void:
	var edge := PackedVector2Array()
	var core := PackedVector2Array()
	for index in range(17):
		var fraction := float(index) / 16.0
		var y := lerpf(-28.0, 28.0, fraction)
		var x := 9.0 - 21.0 * pow(absf(2.0 * fraction - 1.0), 1.75)
		edge.append(Vector2(x, y))
		core.append(Vector2(x - 5.0, y * 0.86))
	draw_polyline(edge, Color("#CE70AF", 0.26), 12.0, true)
	draw_polyline(edge, Color("#F6AADC", 0.84), 4.0, true)
	draw_polyline(edge, Color("#F2FFF5"), 2.0, true)
	draw_polyline(core, Color("#C3F7DD", 0.65), 1.7, true)
	for index in range(5):
		var phase := fposmod(elapsed_time * 4.0 + index * 0.2, 1.0)
		var mote := Vector2(-8.0 - 41.0 * phase, sin(index * 2.8) * (7.0 + phase * 18.0))
		draw_rect(Rect2(mote, Vector2(4.0, 2.0)), Color("#F6AADC", (1.0 - phase) * 0.8))


func draw_gojo_sphere(offset: Vector2) -> void:
	var purple := gojo_spell == Characters.GojoSpell.PURPLE
	var radius := PURPLE_RADIUS if purple else 15.0
	var color: Color = GOJO_COLORS[gojo_spell]
	var core: Color = GOJO_CORES[gojo_spell]
	var time := elapsed_time * (11.0 if purple else 16.0)
	for index in range(3):
		var phase := time + index * TAU / 3.0
		var wind := sin(phase) * radius
		var tail := Vector2(-radius * (2.2 + index * 0.45), wind * 0.45)
		draw_line(tail, Vector2(-radius * 0.16, wind * 0.17), Color(color, 0.30), 3.0 + radius * 0.15, true)
		draw_line(tail * 0.8, Vector2(-radius * 0.10, wind * 0.13), Color(core, 0.75), 1.8, true)
		var dot := tail * 0.68 + Vector2(0, cos(phase) * 8.0)
		draw_rect(Rect2(dot, Vector2.ONE * (3.5 if purple else 2.2)), Color(core, 0.7))
	draw_circle(Vector2.ZERO, radius * 1.45, Color(color, 0.16), true, -1.0, true)
	draw_circle(Vector2.ZERO, radius * 0.8, Color(color, 0.35), true, -1.0, true)
	var size := Vector2.ONE * (radius * 2.1)
	draw_set_transform(offset, time * 0.46)
	draw_texture_rect(GOJO_TEXTURES[gojo_spell], Rect2(-size * 0.5, size), false)
	draw_set_transform(offset)
	draw_arc(Vector2.ZERO, radius * 0.89, time, time + 1.38, 16, Color(core, 0.83), 1.6, true)
	if purple:
		for index in range(3):
			var phase := time * 1.42 + TAU * index / 3.0
			var hue := [Color("#7CC8FF"), Color("#FFA1DC"), Color("#DDB2FF")][index] as Color
			draw_arc(Vector2.ZERO, radius * (1.02 + index * 0.085), phase, phase + 1.20, 18, Color(hue, 0.62), 4.0, true)
			draw_arc(Vector2.ZERO, radius * (1.02 + index * 0.085), phase, phase + 1.20, 18, Color(core, 0.89), 1.25, true)
		draw_circle(Vector2.ZERO, radius * 0.14, Color(core, 0.84), true, -1.0, true)
