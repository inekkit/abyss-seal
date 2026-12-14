extends Node2D

const ART = preload("res://resources/inactive_effect_texture.tres")
const TILE := 96
const PINK := Color("#FF77CE")
const LIME := Color("#B2FF82")

var radius := 175.0
var age := 0.0
var lifetime := 0.66
var burst := false


static func region(index: int) -> Rect2:
	return Rect2(index % 2 * TILE, floori(index / 2.0) * TILE, TILE, TILE)


func _ready() -> void:
	z_index = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if burst:
		lifetime = 0.40


func _process(delta: float) -> void:
	age += delta
	if age >= lifetime:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var phase := age / lifetime
	var fade := 1.0 - smoothstep(0.19, 1.0, phase)
	var reach := radius * lerpf(0.48, 1.0, smoothstep(0.0, 0.37, phase))
	var frame := 3 if burst else 2
	draw_texture_rect_region(ART, Rect2(Vector2.ONE * -reach, Vector2.ONE * reach * 2.0), region(frame), Color(1.0, 1.0, 1.0, fade))
	if not burst:
		draw_arc(Vector2.ZERO, radius, 0, TAU, 72, Color(LIME, fade * 0.62), 1.8, true)
	for index in range(13):
		var direction := Vector2.from_angle(index * TAU / 13.0 + phase)
		var block := direction * reach * (0.58 + float(index % 4) * 0.10)
		draw_rect(Rect2(block, Vector2(4.0 + (index % 3) * 2.0, 2.0)), Color(LIME if index % 3 == 0 else PINK, fade * 0.74))
