extends Node2D

const AttackArt = preload("res://scripts/enemies/boss_attack_art.gd")

const ForgeArt = preload("res://scripts/enemies/forge_attack_art.gd")

signal impacted(at: Vector2, strength: float)

enum Shape { BURST, FAULT, RING }

var shape := Shape.BURST
var tint := Color("#D699FF")
var target: Node2D
var boss: Node2D
var eclipse := false
var special := false
var attack_variant := 0
var rich_effects := true
var warning := 1.0
var active_time := 0.60
var radius := 60.0
var inner_radius := 0.0
var length := 0.0
var damage := 24.0
var shake := 0.0
var age := 0.0
var travel_time := 0.0
var damage_debug := false
var hit_target := false
var heat_distortion: Node2D
const FRONT_HALF_WIDTH := 18.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rich_effects = AttackArt.high_detail(self)
	if rich_effects and not eclipse and travel_time > 0.0 and (shape == Shape.RING or attack_variant == 5):
		heat_distortion = ForgeArt.create_air_distortion(self, shape == Shape.RING)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or target.get("is_dead") or not is_instance_valid(boss) or boss.get("dying"):
		queue_free()
		return
	if boss.get_meta(&"frozen", false):
		return

	var previous := age
	age += delta
	var activated := previous < warning and age >= warning
	if activated:
		impacted.emit(global_position, shake)
	var moving := travel_time > 0.0 and age >= warning and previous < warning + travel_time
	if not hit_target and (activated or moving) and contains(target.global_position):
		if not moving or front_contains(target.global_position, previous - warning, age - warning):
			hit_target = true
			target.call("take_damage", damage, false, "Особая атака босса" if eclipse else ForgeArt.attack_name(attack_variant))
	if heat_distortion != null:
		heat_distortion.visible = age >= warning and age < warning + travel_time
		if heat_distortion.visible:
			heat_distortion.queue_redraw()
	if age >= warning + active_time:
		queue_free()
		return
	queue_redraw()


func is_threat_pending() -> bool:
	return age < warning + travel_time


func front_offset(elapsed: float) -> float:
	var start := inner_radius if shape == Shape.RING else -length * 0.5
	var finish := radius if shape == Shape.RING else length * 0.5
	return lerpf(start, finish, clampf(elapsed / travel_time, 0.0, 1.0))


func front_contains(point: Vector2, from: float, to: float) -> bool:
	var local := to_local(point)
	var coordinate := local.length() if shape == Shape.RING else local.x
	return coordinate >= front_offset(from) - FRONT_HALF_WIDTH and coordinate <= front_offset(to) + FRONT_HALF_WIDTH


func contains(point: Vector2) -> bool:
	var local := to_local(point)
	if shape == Shape.FAULT:
		return absf(local.x) <= length * 0.5 and absf(local.y) <= radius
	var distance_squared := local.length_squared()
	return distance_squared <= radius * radius and distance_squared >= inner_radius * inner_radius


func _draw() -> void:
	if age < warning:
		draw_warning(clampf(age / warning, 0.0, 1.0))
	elif eclipse:
		draw_impact(clampf((age - warning) / active_time, 0.0, 1.0))
	else:
		draw_forge_impact(age - warning)
	if damage_debug:
		draw_geometry(Color("#A9FFEE"), 1.3)


func draw_warning(progress: float) -> void:
	if not eclipse:
		draw_forge_warning(progress)
		return
	var fill := Color(tint, 0.12 + progress * 0.18)
	var edge := Color(tint.lightened(0.20), 0.84)
	if shape == Shape.FAULT:
		var area := Rect2(-length * 0.5, -radius, length, radius * 2.0)
		draw_rect(area, fill)
		AttackArt.lane(self, eclipse, length, radius, progress, 0.18 + progress * 0.24, special, rich_effects, attack_variant)
		draw_rect(area, edge, false, 2.0)
		var front := lerpf(-length * 0.5, length * 0.5, progress)
		draw_line(Vector2(front, -radius), Vector2(front, radius), edge.lightened(0.3), 2.0, true)
	elif shape == Shape.RING:
		draw_arc(Vector2.ZERO, (radius + inner_radius) * 0.5, 0.0, TAU, 96, fill, radius - inner_radius, true)
		AttackArt.ring(self, eclipse, inner_radius, radius, progress, (0.26 + progress * 0.25) * progress, false, special)
		draw_arc(Vector2.ZERO, inner_radius, 0.0, TAU, 72, edge, 2.0, true)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, edge, 2.0, true)
		draw_arc(Vector2.ZERO, radius - 8.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 72, edge.lightened(0.45), 2.6, true)
	else:
		draw_circle(Vector2.ZERO, radius, fill, true, -1.0, true)
		AttackArt.stamp(self, eclipse, 7 if eclipse else 8, Vector2.ZERO, radius * 1.60, progress * 0.64, 0.13 + progress * 0.32)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 72, edge, 2.0, true)
		draw_arc(Vector2.ZERO, radius - 7.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 72, edge.lightened(0.45), 2.6, true)


func draw_impact(phase: float) -> void:
	var alpha := 1.0 - smoothstep(0.55, 1.0, phase)
	var contact_edge := 0.61 * (1.0 - smoothstep(0.03, 0.29, phase))
	if shape == Shape.RING:
		var middle := (inner_radius + radius) * 0.5
		draw_arc(Vector2.ZERO, middle, 0.0, TAU, 96, Color(tint, alpha * 0.27), radius - inner_radius, true)
		draw_arc(Vector2.ZERO, lerpf(inner_radius, radius, phase), 0.0, TAU, 96, Color(tint.lightened(0.4), alpha), 4.0, true)
		AttackArt.ring(self, eclipse, inner_radius, radius, phase, alpha, rich_effects, special)
		if contact_edge > 0.01:
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 84, Color(tint.lightened(0.32), contact_edge), 2.3, true)
			draw_arc(Vector2.ZERO, inner_radius, 0.0, TAU, 68, Color(tint.lightened(0.32), contact_edge), 2.3, true)
	elif shape == Shape.FAULT:
		AttackArt.lane(self, eclipse, length, radius, 1.0, alpha, special, rich_effects, attack_variant)
	else:
		AttackArt.burst(self, eclipse, radius, phase, alpha, rich_effects, attack_variant, special)
		if contact_edge > 0.01:
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 68, Color(tint.lightened(0.29), contact_edge), 2.3, true)

func draw_forge_warning(progress: float) -> void:
	var fill := Color(tint, 0.055 + progress * 0.12)
	var edge := Color("#FFD49B", 0.78 + progress * 0.20)
	if shape == Shape.FAULT:
		draw_rect(Rect2(-length * 0.5, -radius, length, radius * 2.0), fill)
		ForgeArt.lane(self, length, radius, progress, 0.23 + progress * 0.31, 0.0, attack_variant == 5, rich_effects, false)
		var front := lerpf(-length * 0.5, length * 0.5, progress)
		draw_line(Vector2(front, -radius), Vector2(front, radius), edge, 2.3, true)
	elif shape == Shape.RING:
		draw_arc(Vector2.ZERO, (radius + inner_radius) * 0.5, 0.0, TAU, 96, fill, radius - inner_radius, true)
		draw_arc(Vector2.ZERO, inner_radius + 5.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 72, edge, 3.0, true)
	else:
		draw_circle(Vector2.ZERO, radius, fill, true, -1.0, true)
		ForgeArt.stamp(self, false, 14 if attack_variant != 4 else 0, Vector2.ZERO, radius * 1.65, 0.0, 0.20 + progress * 0.36)
		if attack_variant == 4:
			ForgeArt.stamp(self, true, 4 + int(progress > 0.72), Vector2(0.0, -radius * 0.19), radius * 1.34, 0.0, progress * 0.75)
		draw_arc(Vector2.ZERO, radius - 6.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 72, edge, 3.0, true)
	draw_geometry(edge, 2.0)


func draw_forge_impact(elapsed: float) -> void:
	var fade := 1.0 - smoothstep(travel_time, active_time, elapsed)
	if shape == Shape.BURST:
		ForgeArt.impact(self, radius, elapsed / active_time, rich_effects, attack_variant == 4)
		if elapsed < 0.20:
			draw_geometry(Color("#FFF0BD", 1.0 - elapsed / 0.20), 2.4)
		return
	var front := front_offset(elapsed)
	if shape == Shape.RING:
		ForgeArt.wave(self, front, radius, elapsed, fade, rich_effects)
		if elapsed <= travel_time:
			var lower := maxf(inner_radius, front - FRONT_HALF_WIDTH)
			var upper := minf(radius, front + FRONT_HALF_WIDTH)
			draw_arc(Vector2.ZERO, (lower + upper) * 0.5, 0.0, TAU, 96, Color("#FFD991", 0.16), upper - lower, true)
			if damage_debug:
				draw_arc(Vector2.ZERO, lower, 0.0, TAU, 96, Color("#A9FFEE"), 2.0, true)
				draw_arc(Vector2.ZERO, upper, 0.0, TAU, 96, Color("#A9FFEE"), 2.0, true)
	else:
		ForgeArt.lane(self, length, radius, clampf(elapsed / travel_time, 0.0, 1.0), fade, elapsed,
			attack_variant == 5, rich_effects, true)
		if elapsed <= travel_time:
			var lower := maxf(-length * 0.5, front - FRONT_HALF_WIDTH)
			var upper := minf(length * 0.5, front + FRONT_HALF_WIDTH)
			var live_area := Rect2(lower, -radius, upper - lower, radius * 2.0)
			var top_edge := Vector2(lower, -radius)
			var bottom_edge := Vector2(lower, radius)
			draw_line(top_edge, Vector2(upper, -radius), Color("#FFCE93", 0.66), 2.0, true)
			draw_line(bottom_edge, Vector2(upper, radius), Color("#FFCE93", 0.66), 2.0, true)
			if damage_debug:
				draw_rect(live_area, Color("#A9FFEE"), false, 2.0)


func draw_geometry(color: Color, width: float) -> void:
	if shape == Shape.FAULT:
		draw_rect(Rect2(-length * 0.5, -radius, length, radius * 2.0), color, false, width)
	else:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, color, width, true)
		if shape == Shape.RING:
			draw_arc(Vector2.ZERO, inner_radius, 0.0, TAU, 72, color, width, true)
