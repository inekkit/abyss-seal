extends Node2D

const SpellTrajectory = preload("res://scripts/spells/spell_trajectory.gd")
const LIFETIME := 0.27
const BLUE := Color("#8DDCFF")
const CORE := Color("#F1FDFF")

var length := 380.0
var width_scale := 1.0
var strikes := PackedFloat32Array()
var age := 0.0
var muzzle_distance := 16.0
var trajectory: SpellTrajectory


func _ready() -> void:
	z_index = 3


func _process(delta: float) -> void:
	age += delta
	if age >= LIFETIME:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var phase := clampf(age / LIFETIME, 0.0, 1.0)
	var fade := 1.0 - phase
	var line := PackedVector2Array([Vector2.ZERO])
	if trajectory != null:
		var bend := trajectory.target_distance - muzzle_distance
		if bend > 0.0 and bend < length:
			line.append(visual_point(bend))
	line.append(visual_point(length))
	draw_polyline(line, Color(BLUE, 0.26 * fade), (22.0 * fade + 3.0) * width_scale, true)
	draw_polyline(line, Color(BLUE, 0.88 * fade), (9.0 * fade + 1.0) * width_scale, true)
	draw_polyline(line, Color(CORE, fade), 4.0 * fade + 0.75, true)
	var ring := 11.0 + phase * 19.0
	draw_arc(Vector2.ZERO, ring, 0.0, TAU, 22, Color(CORE, 0.78 * fade), 1.6, true)
	draw_arc(Vector2.ZERO, ring * 0.68, phase, TAU + phase, 22, Color(BLUE, 0.67 * fade), 1.2, true)
	for strike in strikes:
		var point := visual_point(strike)
		var cross := 7.0 + phase * 15.0
		draw_circle(point, cross, Color(BLUE, 0.19 * fade), true, -1.0, true)
		draw_line(point - Vector2(0, cross), point + Vector2(0, cross), Color(CORE, fade), 1.5, true)
		draw_line(point - Vector2(cross, 0), point + Vector2(cross, 0), Color(CORE, fade), 1.5, true)
	for index in range(10):
		var x := fposmod(0.094 * index + phase * 0.40, 1.0) * length
		var y := sin(index * 2.9 + phase * 5.0) * (8.0 + 18.0 * phase)
		draw_rect(Rect2(visual_point(x) + Vector2(0.0, y), Vector2(3.5, 2.0)), Color(CORE, 0.60 * fade))


func visual_point(distance: float) -> Vector2:
	if trajectory == null:
		return Vector2(distance, 0.0)
	var offset := trajectory.offset_at(distance + muzzle_distance) - trajectory.offset_at(muzzle_distance)
	return Vector2(distance, 0.0) + offset.rotated(-rotation)
