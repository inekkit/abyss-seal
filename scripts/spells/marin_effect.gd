extends Node2D

enum Type { STITCH, FLASH }

const SHEET = preload("res://resources/inactive_effect_texture.tres")
const TILE := 96
const SIZES := [0.52, 0.86]
const ROSE := Color("#F98ABF")
const GOLD := Color("#FFF0BF")

var effect_type := Type.STITCH
var radius := 66.0
var age := 0.0
var duration := 0.48


static func region(index: int) -> Rect2:
	return Rect2(Vector2(index % 2, floori(index / 2.0)) * TILE, Vector2.ONE * TILE)


func _ready() -> void:
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	duration = SIZES[effect_type]


func _process(delta: float) -> void:
	age += delta
	if age >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var phase := age / duration
	var fade := 1.0 - smoothstep(0.19, 1.0, phase)
	var reach := radius * (0.37 + 0.63 * smoothstep(0.0, 0.38, phase))
	draw_arc(Vector2.ZERO, reach, 0.0, TAU, 52, Color(ROSE, 0.65 * fade), 2.0, true)
	draw_arc(Vector2.ZERO, reach * 0.93, phase * TAU, phase * TAU + PI, 32, Color(GOLD, 0.72 * fade), 1.4, true)
	var atlas_size := Vector2.ONE * reach * (2.0 if effect_type == Type.FLASH else 1.18)
	draw_texture_rect_region(SHEET, Rect2(-atlas_size / 2.0, atlas_size), region(2 if effect_type == Type.FLASH else 1), Color(1.0, 1.0, 1.0, fade))
	if effect_type == Type.FLASH:
		var apparition := Vector2.ONE * (92.0 + 20.0 * phase)
		draw_texture_rect_region(SHEET, Rect2(Vector2(-apparition.x * 0.5, -apparition.y - 13.0 - 35.0 * phase), apparition), region(3), Color(1.0, 0.82, 0.95, fade * 0.82))
	for index in range(14):
		var angle := TAU * index / 14.0 + phase * 0.23
		var ray := Vector2.from_angle(angle)
		var head := ray * (reach * (0.66 + 0.13 * (index % 3)))
		draw_line(head, head + ray.orthogonal() * (6.0 + 9.0 * phase), Color(GOLD if index % 3 == 0 else ROSE, fade), 1.8, true)
