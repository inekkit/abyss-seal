extends Node2D

signal landed(at: Vector2)

const AttackArt = preload("res://scripts/enemies/boss_attack_art.gd")
const ForgeArt = preload("res://scripts/enemies/forge_attack_art.gd")
const ATLAS = preload("res://art/quests/arena_pickups.png")
const FALL_TIME := 0.46
const IMPACT_TIME := 0.68
const FIRE := Color("#FF784D")
const GOLD := Color("#FFD38B")

var radius := 95.0
var warning := 1.55
var age := 0.0
var did_land := false
var aim_target: Node2D
var tracking_time := INF
var track_allowed: Callable
var slant := Vector2(-125, -385)
var forge_variant := -1
var forge_owner: Node2D
var forge_launch_origin := Vector2.INF
var damage_debug := false
var rich_effects := true


func _ready() -> void:
	z_index = -1
	process_physics_priority = 2
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slant.x *= [-1.0, 1.0].pick_random()
	if forge_variant >= 0:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		rich_effects = AttackArt.high_detail(self)


func _physics_process(delta: float) -> void:
	if forge_variant >= 0 and is_instance_valid(forge_owner) and forge_owner.get_meta(&"frozen", false):
		return
	if age < minf(tracking_time, warning - FALL_TIME) and is_instance_valid(aim_target):
		var point := aim_target.global_position
		if not track_allowed.is_valid() or track_allowed.call(point):
			global_position = point
	age += delta
	if not did_land and age >= warning:
		did_land = true
		landed.emit(global_position)
	if age >= warning + IMPACT_TIME:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if not did_land:
		var progress := clampf(age / warning, 0.0, 1.0)
		draw_circle(Vector2.ZERO, radius, Color(FIRE, 0.075 + progress * 0.10), true, -1.0, true)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 56, Color(FIRE, 0.65), 2.0, true)
		draw_arc(Vector2.ZERO, radius - 7.0, -PI / 2.0, -PI / 2.0 + TAU * progress, 56, Color(GOLD, 0.88), 3.0, true)
		if is_instance_valid(aim_target):
			var reticle := 10.0 if age < minf(tracking_time, warning - FALL_TIME) else 6.0
			draw_line(Vector2.LEFT * reticle, Vector2.RIGHT * reticle, GOLD, 2.0, true)
			draw_line(Vector2.UP * reticle, Vector2.DOWN * reticle, GOLD, 2.0, true)
		if forge_variant >= 0:
			ForgeArt.stamp(self, false, 14, Vector2.ZERO, radius * 1.58, 0.0, 0.22 + progress * 0.32)
			if damage_debug:
				draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color("#A9FFEE"), 2.0, true)
		var flight_time := forge_flight_time()
		var fall := clampf((age - warning + flight_time) / flight_time, 0.0, 1.0)
		if fall > 0.0:
			var head := slant * (1.0 - pow(fall, 1.45))
			var trail := slant.normalized()
			if forge_variant >= 0:
				if forge_launch_origin != Vector2.INF:
					var origin := to_local(forge_launch_origin)
					head = origin * (1.0 - fall) - Vector2(0, sin(PI * fall) * 135.0)
					trail = (origin - Vector2(0, cos(PI * fall) * PI * 135.0)).normalized()
				ForgeArt.projectile(self, head, trail, fall, age, forge_variant, rich_effects)
				return
			draw_line(head + trail * 128.0, head, Color(FIRE, 0.31), 25.0, true)
			draw_line(head + trail * 87.0, head, Color(GOLD, 0.91), 7.0, true)
			for index in range(7):
				var flicker := phase_offset(index, age)
				var point := head + trail * (16.0 + index * 14.0) + trail.orthogonal() * flicker * 15.0
				draw_rect(Rect2(point, Vector2(3, 3)), Color(GOLD, 0.8 - index * 0.08))
			draw_texture_rect_region(ATLAS, Rect2(head - Vector2(18, 18), Vector2(36, 36)), Rect2(48, 0, 24, 24))
		return

	var phase := clampf((age - warning) / IMPACT_TIME, 0.0, 1.0)
	var fade := 1.0 - phase
	if forge_variant >= 0:
		ForgeArt.impact(self, radius, phase, rich_effects, false)
		if phase < 0.25:
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 56, Color(GOLD, 0.73 * (1.0 - phase / 0.25)), 2.6, true)
		if damage_debug:
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color("#A9FFEE"), 2.0, true)
		return
	var shock := radius * lerpf(0.16, 1.08, sqrt(phase))
	draw_circle(Vector2.ZERO, radius * 0.53, Color(0.18, 0.065, 0.08, 0.50 * fade), true, -1.0, true)
	draw_arc(Vector2.ZERO, shock, 0.0, TAU, 56, Color(GOLD, fade), lerpf(8.0, 1.0, phase), true)
	for index in range(19):
		var direction := Vector2.from_angle(index * 2.399)
		var distance := lerpf(8.0, radius * (0.36 + index % 4 * 0.20), sqrt(phase))
		var point := direction * distance
		var ember := GOLD if index % 3 == 0 else FIRE
		draw_line(point * 0.77, point, Color(ember, fade), 2.0 + index % 3, true)


func forge_flight_time() -> float:
	return minf(warning * 0.64, 0.72) if forge_launch_origin != Vector2.INF else FALL_TIME


func phase_offset(index: int, time: float) -> float:
	return sin(index * 5.27 + time * 19.0)
