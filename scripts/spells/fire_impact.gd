extends Node2D

const HOT := Color("#FF8E45")
const CORE := Color("#FFE49A")
var life := 0.0
var angle := 0.0
var hot_color := HOT
var core_color := CORE
var radius_scale := 1.0
var arcane := false
var blast_radius := 0.0
var blast_core_offset := Vector2.ZERO
var flashes_enabled := true


func _ready() -> void:
	z_index = 5


func _process(delta: float) -> void:
	life += delta
	if life > impact_duration():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var phase := clampf(life / impact_duration(), 0.0, 1.0)
	var alpha := 1.0 - phase
	if blast_radius > 0.0:
		draw_purple_blast(phase, alpha)
		return
	draw_arc(Vector2.ZERO, (4.0 + 23.0 * sqrt(phase)) * radius_scale, 0.0, TAU, 24, Color(hot_color, 0.68 * alpha), 2.7 * alpha, true)
	if arcane:
		var radius := (8.0 + 17.0 * phase) * radius_scale
		draw_arc(Vector2.ZERO, radius, angle + phase, angle + phase + TAU * 0.8, 28, Color(core_color, 0.52 * alpha), 2.0, true)
		draw_circle(Vector2.ZERO, radius * 0.86, Color(hot_color, 0.10 * alpha))
	for index in range(8):
		var direction := Vector2.from_angle(angle + index * 2.399)
		var spark := direction * (8.0 + sqrt(phase) * (12.0 + index % 3 * 6.0)) * radius_scale
		draw_line(spark - direction * 7.0 * alpha, spark, Color(core_color if index % 3 == 0 else hot_color, alpha), 1.5 + alpha, true)


func impact_duration() -> float:
	return 0.53 if blast_radius > 0.0 else 0.35


func draw_purple_blast(phase: float, alpha: float) -> void:
	var shockwave := lerpf(18.0, blast_radius, 1.0 - pow(1.0 - phase, 3.4))
	draw_circle(Vector2.ZERO, shockwave, Color(hot_color, alpha * 0.15), true, -1.0, true)
	draw_arc(Vector2.ZERO, shockwave, 0.0, TAU, 80, Color(hot_color, alpha * 0.68), 7.0 * alpha + 1.0, true)
	draw_arc(Vector2.ZERO, shockwave, 0.0, TAU, 80, Color(core_color, alpha * 0.92), 1.8, true)
	var rays := 10
	for index in range(rays):
		var axis := Vector2.from_angle(angle + TAU * index / rays)
		var point := blast_core_offset + axis * shockwave * (0.69 + 0.04 * (index % 4))
		draw_line(point - axis * (8.0 + alpha * 23.0), point, Color(hot_color, alpha * 0.58), 4.0 * alpha, true)
		draw_line(point - axis * (6.0 + alpha * 17.0), point, Color(core_color, alpha * 0.86), 1.2, true)
	var core_radius := (13.0 + 28.0 * phase) * alpha
	var light := 1.0 if flashes_enabled else 0.50
	draw_circle(blast_core_offset, core_radius * 2.4, Color(hot_color, alpha * 0.30 * light), true, -1.0, true)
	draw_circle(blast_core_offset, core_radius, Color(core_color, alpha * 0.80 * light), true, -1.0, true)
