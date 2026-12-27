extends Node2D

# Короткие всплески рисуются поверх оружия, предупреждения — под ногами противника.
const STRIKES := preload("res://art/enemies/refresh/abyss_strikes.png")
const PATHS := preload("res://art/enemies/refresh/abyss_paths.png")
const SLASH := 0
const SEAL := 4
const POISON := 8
const STONE := 12
const DASH_LANE := 0
const CRACK := 1
const ERUPTION := 2

var first_frame := SLASH
var lifetime := 0.26
var age := 0.0
var extent := Vector2(68, 68)


static func stamp(canvas: Node2D, index: int, center: Vector2, size: Vector2, opacity := 1.0) -> void:
	var cell := Vector2(index % 4, floori(index / 4.0)) * 128
	canvas.draw_texture_rect_region(STRIKES, Rect2(center - size * 0.5, size),
			Rect2(cell, Vector2(128, 128)), Color(1, 1, 1, opacity))


static func lane(canvas: Node2D, row: int, center: Vector2, size: Vector2, tint: Color) -> void:
	# Убираем прозрачные поля по краям, чтобы концы совпадали с дальностью удара.
	canvas.draw_texture_rect_region(PATHS, Rect2(center - size * 0.5, size),
			Rect2(7, 96 * row, 492, 96), tint)


func _process(delta: float) -> void:
	age += delta
	if age >= lifetime:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	var t := minf(1.0, age / lifetime)
	var size := extent * (0.72 + 0.32 * ease(t, 0.4))
	var phase := minf(t * 4.0, 3.0)
	var frame := floori(phase)
	var mix := smoothstep(0.55, 1.0, phase - frame)
	var fade := 1.0 - smoothstep(0.69, 1.0, t)
	stamp(self, first_frame + frame, Vector2.ZERO, size, fade * (1.0 - mix))
	if mix > 0.0:
		stamp(self, first_frame + frame + 1, Vector2.ZERO, size, fade * mix)
