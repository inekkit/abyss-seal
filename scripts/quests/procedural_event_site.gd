extends Node2D

signal ground_point_moved

const ALTAR_RADIUS := 104.0
const WARD_GLYPH_PIVOT := Vector2(0.50, 0.38)

const Art = preload("res://scripts/ui/event_art.gd")
const Events = preload("res://scripts/arena_event_director.gd")
const Kind = Events.Kind
const MERCHANT_SHEET := preload("res://art/quests/ancient_merchant.png")

var radius := 100.0
var tint := Color("#AB82FF")
var warning := 1.45
var kind := Kind.POWER_SOURCE
var duration := 30.0
var age := 0.0
var pulse_left := 0.0
var fading := false
var consumed := false
var fade_age := 0.0
var nearby := false
var prompt := ""


func _ready() -> void:
	z_index = -1
	if kind == Kind.ALTAR:
		set_notify_transform(true)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and is_inside_tree():
		ground_point_moved.emit()


func pulse() -> void:
	pulse_left = 0.39 if GameSettings.values["screen_flashes"] else 0.21


func retire(was_used: bool) -> void:
	consumed = consumed or was_used
	fading = true
	nearby = false


func _process(delta: float) -> void:
	age += delta
	pulse_left = maxf(0.0, pulse_left - delta)
	if fading:
		fade_age += delta
		if fade_age >= 0.72:
			queue_free()
			return
	queue_redraw()


func _draw() -> void:
	var opening := smoothstep(0.0, 0.45, age)
	var alpha := opening * (1.0 - smoothstep(0.14, 0.72, fade_age))
	var charge := sin(age * 4.2) * 0.5 + 0.5
	var flash := minf(pulse_left * 2.5, 1.0)
	if not fading and kind == Kind.ANOMALY:
		draw_anomaly(alpha, charge, flash)
	elif kind == Kind.MERCHANT:
		var sprite := Art.prop(10)
		draw_texture_rect(sprite, Rect2(-57, -26, 114, 52), false, Color(1, 0.84, 0.48, alpha * 0.7))
		var frame := int(age * 8.0) % 8
		var region := Rect2((frame % 4) * 128, floori(frame / 4.0) * 128, 128, 128)
		draw_texture_rect_region(MERCHANT_SHEET, Rect2(-64, -115, 128, 128), region, Color(1, 1, 1, alpha))
		if nearby:
			draw_prompt(alpha)
		return
	elif kind == Kind.ALTAR:
		draw_altar(alpha, charge)
		if nearby and not prompt.is_empty():
			draw_prompt(alpha)
		return
	elif kind == Kind.RIFTS:
		paint(3 if fading else (2 if pulse_left > 0.0 else 1), Vector2(96.0 * maxf(0.11, opening - fade_age), 116), Vector2(0, -44), alpha)
		if pulse_left > 0.0:
			paint(12, Vector2.ONE * 104, Vector2(0, -34), flash * 0.61)
		return
	if kind == Kind.ANOMALY:
		paint(4, Vector2.ONE * (radius * (0.88 + 0.14 * charge)), Vector2(0, -20), alpha * (0.72 if age >= warning else 0.27))
		return

	var slot: int = {Kind.CACHE: 7 if consumed else 6,
		Kind.CURSED_CACHE: 11 if consumed else 6}.get(kind, 0)
	var bob := sin(age * 3.0) * 5.0 if kind == Kind.POWER_SOURCE else 0.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.33))
	draw_circle(Vector2.ZERO, 31.0, Color(0.02, 0.01, 0.05, 0.48 * alpha), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	var sprite := Art.icon(18) if kind == Kind.CURSED_CACHE and not consumed else Art.prop(slot)
	var extent := Vector2.ONE * (114.0 if nearby else 101.0)
	draw_texture_rect(sprite, Rect2(Vector2(0.0, -27.0 + bob) - extent * 0.5, extent), false, Color(1, 1, 1, alpha))
	if consumed or nearby:
		paint(12, Vector2.ONE * (124.0 + charge * 14.0), Vector2(0, -29), alpha * (0.67 if consumed else 0.34))
	if nearby and not prompt.is_empty():
		draw_prompt(alpha)


func draw_altar(alpha: float, charge: float) -> void:
	var glyph_extent := Vector2.ONE * (ALTAR_RADIUS * 1.86)
	var ward_alpha := alpha * (1.0 - smoothstep(0.12, 0.48, fade_age))
	draw_texture_rect(Art.prop(10), Rect2(-glyph_extent * WARD_GLYPH_PIVOT, glyph_extent), false, Color(1, 1, 1, ward_alpha * (0.37 + charge * 0.16)))
	draw_arc(Vector2.ZERO, ALTAR_RADIUS, 0.0, TAU, 72, Color("#E5BDFF", ward_alpha * 0.63), 2.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.37))
	draw_circle(Vector2.ZERO, 39.0, Color("#0A050F", 0.63 * alpha), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	var transition := smoothstep(0.0, 0.30, fade_age) if consumed else 0.0
	var illuminate := 1.14 if nearby else 1.0
	for spent in [false, true]:
		var opacity := alpha * (transition if spent else 1.0 - transition)
		if opacity <= 0.0:
			continue
		var sprite := Art.altar(spent)
		var extent := sprite.get_size() * (151.0 / sprite.get_height())
		var feet := Art.altar_anchor(spent) * extent
		draw_texture_rect(sprite, Rect2(-feet, extent), false, Color(illuminate, illuminate, illuminate, opacity))
	if consumed or nearby:
		paint(12, Vector2.ONE * (111.0 + charge * 14.0), Vector2(0, -54), alpha * (0.61 if consumed else 0.24))


func draw_anomaly(alpha: float, charge: float, flash: float) -> void:
	var active := age >= warning
	var color := Color("#FF826E", alpha * (0.81 if active else 0.58))
	draw_circle(Vector2.ZERO, radius, Color("#A71544", (0.09 + flash * 0.22) * alpha), true, -1.0, true)
	paint(5, Vector2.ONE * radius * 2.0, Vector2.ZERO, alpha * (0.45 + 0.20 * charge))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 72, color, 2.6, true)
	if not active:
		draw_arc(Vector2.ZERO, radius - 5.0, -PI / 2, -PI / 2 + TAU * clampf(age / warning, 0.0, 1.0), 52, Color("#FFE0B1", alpha), 3.1, true)
	elif flash > 0.0:
		draw_arc(Vector2.ZERO, radius * (1.0 - flash * 0.54), 0.0, TAU, 60, Color("#FFB5D9", flash), 4.0, true)


func paint(index: int, extent: Vector2, center: Vector2, alpha: float) -> void:
	draw_texture_rect(Art.prop(index), Rect2(center - extent * 0.5, extent), false, Color(1, 1, 1, alpha))


func draw_prompt(alpha: float) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var position := Vector2(-width * 0.5, -133 if kind == Kind.ALTAR else -95)
	draw_rect(Rect2(position - Vector2(10, 19), Vector2(width + 20, 27)), Color("#171020", alpha * 0.93))
	draw_string(font, position, prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#F6DCFF", alpha))

