extends Node2D

const GATE = preload("res://art/quests/rift/rift-transition.png")
const VIOLET := Color("#B581F8")
const SEALED := Color("#88EDD8")

var seal_radius := 110.0
var seal_progress := 0.0
var is_closing := false
var opening := 0.0
var closing_time := 0.0
var age := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	age += delta
	if is_closing:
		closing_time += delta
		opening = clampf(1.0 - closing_time / 0.75, 0.0, 1.0)
		if closing_time >= 0.75:
			queue_free()
			return
	else:
		opening = minf(1.0, opening + delta / 0.56)
	queue_redraw()


func close_rift() -> void:
	seal_progress = 1.0
	is_closing = true


func _draw() -> void:
	var glow := VIOLET.lerp(SEALED, seal_progress)
	draw_circle(Vector2.ZERO, seal_radius, Color(glow, 0.071 * opening), true, -1.0, true)
	draw_arc(Vector2.ZERO, seal_radius, 0.0, TAU, 88, Color(glow, 0.46 * opening), 2.0, true)
	if seal_progress > 0.0:
		draw_arc(Vector2.ZERO, seal_radius, -PI * 0.5, -PI * 0.5 + TAU * seal_progress, 88, Color(SEALED, 0.90 * opening), 4.0, true)
	for index in range(12):
		var direction := Vector2.from_angle(TAU * index / 12.0)
		var point := direction * (seal_radius - 12.0)
		draw_polyline(PackedVector2Array([point - direction.orthogonal() * 4.0, point - direction * 6.0, point + direction.orthogonal() * 4.0]), Color(glow, 0.58 * opening), 1.6, true)

	var sealing := is_closing or (opening >= 1.0 and seal_progress > 0.0)
	var sprite_progress := seal_progress if sealing else opening
	var frame := mini(3, int(sprite_progress * 4.0))
	var lift := sin(age * 2.9) * 1.5
	var w := 150.0
	var h := 150.0
	var center := Vector2(0.0, -58.0 + lift)
	for band in range(6, 0, -1):
		draw_set_transform(center, 0.0, Vector2(0.68, 1.0))
		draw_circle(Vector2.ZERO, 62.0 + band * 2.1, Color(glow, opening * 0.035), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	var tint := Color.WHITE.lerp(Color("#98FDEB"), seal_progress * 0.45)
	tint.a = clampf(opening * 4.0, 0.0, 1.0)
	var tile := Vector2(GATE.get_width() / 4.0, GATE.get_height() / 2.0)
	var source := Rect2(tile * Vector2(frame, int(sealing)), tile)
	draw_texture_rect_region(GATE, Rect2(center - Vector2(w, h) * 0.5, Vector2(w, h)), source, tint)
	for index in range(13):
		var angle := age * (0.8 + index * 0.06) + index * 2.399
		var point := center + Vector2.from_angle(angle) * Vector2(46.0 + index % 3 * 6.0, 53.0)
		var alpha := opening * (0.31 + 0.39 * maxf(0.0, sin(age * 4.0 + index)))
		draw_rect(Rect2(point, Vector2.ONE * (2.0 + index % 2)), Color(glow.lightened(0.5), alpha))
