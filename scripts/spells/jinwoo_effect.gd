extends Node2D

enum Kind { SLASH, GATE, RISE }

const SHEET = preload("res://resources/inactive_effect_texture.tres")
const TILE := 96
const HALF_ANGLE := deg_to_rad(61.0)
const JADE := Color("#83FBC4")
const VIOLET := Color("#9A6BFF")

var kind := Kind.SLASH
var reach := 118.0
var arc_scale := 1.0
var age := 0.0
var lifespan := 0.38


static func tile(index: int) -> Rect2:
	return Rect2((index % 2) * TILE, floori(index / 2.0) * TILE, TILE, TILE)


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 3
	if kind == Kind.GATE:
		lifespan = 0.82
	elif kind == Kind.RISE:
		lifespan = 0.62


func _process(delta: float) -> void:
	age += delta
	if age >= lifespan:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var phase := age / lifespan
	var fade := 1.0 - smoothstep(0.14, 1.0, phase)
	match kind:
		Kind.SLASH:
			var arc_radius := reach * lerpf(0.62, 1.0, smoothstep(0.0, 0.32, phase))
			draw_arc(Vector2.ZERO, arc_radius, -HALF_ANGLE * arc_scale, HALF_ANGLE * arc_scale, 34, Color(JADE, fade * 0.78), 2.0, true)
			var art_size := Vector2(arc_radius * 0.90, arc_radius * 1.72)
			draw_texture_rect_region(SHEET, Rect2(Vector2(arc_radius * 0.13, -art_size.y * 0.50), art_size), tile(0), Color(1.0, 1.0, 1.0, fade * 0.88))
			var point := Vector2(arc_radius * phase * 0.75, 0)
			draw_texture_rect_region(SHEET, Rect2(point - Vector2(22, 18), Vector2(44, 36)), tile(1), Color(1.0, 1.0, 1.0, fade))
		Kind.GATE:
			var radius := reach * lerpf(0.22, 1.0, smoothstep(0.0, 0.32, phase))
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 90, Color(VIOLET, fade), 2.2, true)
			draw_texture_rect_region(SHEET, Rect2(Vector2.ONE * -radius, Vector2.ONE * radius * 2.0), tile(2), Color(1.0, 1.0, 1.0, fade * 0.78))
		Kind.RISE:
			var height := 62.0 + 38.0 * phase
			draw_circle(Vector2.ZERO, 24.0 * phase, Color(VIOLET, fade * 0.23), true, -1.0, true)
			draw_texture_rect_region(SHEET, Rect2(-32.0, -height + 10.0, 64.0, height), tile(3), Color(1.0, 1.0, 1.0, fade))
