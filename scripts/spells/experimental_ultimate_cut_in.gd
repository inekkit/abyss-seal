extends Control

signal finished

const Characters = preload("res://scripts/player/characters.gd")
const INK = preload("res://scripts/spells/gojo_domain_portrait.gdshader")
const SHEET_A = preload("res://resources/inactive_effect_texture.tres")
const SHEET_B = preload("res://resources/inactive_effect_texture.tres")
const BAT = preload("res://resources/inactive_effect_texture.tres")
const DURATION := 1.14
const HEROES := [
	Characters.Kind.NAZUNA, Characters.Kind.REM, Characters.Kind.RAM, Characters.Kind.FRIEREN,
	Characters.Kind.MARIN, Characters.Kind.JINWOO, Characters.Kind.CAPRI,
]
const MOTION := [
	Vector2(-64, 22), Vector2(60, 18), Vector2(-58, 0), Vector2(0, 40),
	Vector2(28, 20), Vector2(0, 36), Vector2(64, -16),
]
const TINTS := [
	Color("#D58BFF"), Color("#ACEDFF"), Color("#B0F8C5"), Color("#FFF1BD"),
	Color("#FFC6E4"), Color("#A59BFF"), Color("#FE639F"),
]

var kind := Characters.Kind.NAZUNA
var flashes_enabled := true
var age := 0.0
var opacity := 0.0
var hero := 0
var portrait := TextureRect.new()
var energy := Control.new()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	hero = HEROES.find(kind)
	assert(hero >= 0)
	var sheet := SHEET_A if hero < 4 else SHEET_B
	var index := hero % 4
	var cell := sheet.get_size() * 0.5
	var frame := AtlasTexture.new()
	frame.atlas = sheet
	frame.region = Rect2(Vector2(index % 2, floori(index / 2.0)) * cell, cell)
	frame.filter_clip = true
	portrait.texture = frame
	portrait.mouse_filter = MOUSE_FILTER_IGNORE
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.modulate.a = 0.0
	var ink := ShaderMaterial.new()
	ink.shader = INK
	portrait.material = ink
	add_child(portrait)
	energy.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(energy)
	energy.draw.connect(draw_energy)


func _process(delta: float) -> void:
	age = minf(age + delta, DURATION)
	var entrance := smoothstep(0.0, 0.29, age)
	var exit := smoothstep(0.72, DURATION, age)
	opacity = entrance * (1.0 - exit)
	var span := minf(size.y * 0.94, size.x * 0.86)
	portrait.size = Vector2.ONE * span * lerpf(0.90, 1.08, smoothstep(0.0, DURATION, age))
	var drift: Vector2 = MOTION[hero]
	portrait.position = (size * Vector2(0.50, 0.49) - portrait.size * 0.5 + drift * (1.0 - entrance - exit * 0.45)).round()
	portrait.modulate.a = opacity * 0.68
	queue_redraw()
	energy.queue_redraw()
	if age >= DURATION:
		set_process(false)
		finished.emit()
		queue_free()


func _draw() -> void:
	if opacity <= 0.0:
		return
	var tint: Color = TINTS[hero]
	var center := portrait.get_rect().get_center()
	var radius := portrait.size.y * 0.46
	draw_rect(Rect2(Vector2.ZERO, size), Color(tint.darkened(0.93), opacity * 0.21))
	draw_circle(center, radius, Color(tint, opacity * 0.065), true, -1.0, true)
	for index in range(24):
		var phase := fposmod(index * 0.618 + age * 0.65, 1.0)
		var ray := Vector2.from_angle(index * 2.4 + age * 0.30)
		var point := center + ray * radius * (0.68 + phase * 0.55)
		draw_rect(Rect2(point.round(), Vector2(2.0, 2.0)), Color(tint, sin(phase * PI) * opacity * 0.44))


func draw_energy() -> void:
	var strength := opacity * smoothstep(0.14, 0.48, age) * (0.76 if flashes_enabled else 0.42)
	if strength <= 0.0:
		return
	var tint := Color(TINTS[hero], strength)
	var center := portrait.position + portrait.size * Vector2(0.50, 0.66)
	var span := portrait.size.y * 0.40
	var sweep := smoothstep(0.18, 0.91, age)
	match kind:
		Characters.Kind.NAZUNA:
			var moon := center + Vector2(-0.29, -0.65) * span
			energy.draw_arc(moon, span * 0.79, 0.20, TAU - 0.27, 56, Color(tint, strength * 0.52), 2.0, true)
			for index in range(9):
				var axis := Vector2.from_angle(index * TAU / 9.0 + age)
				var at := moon + axis * span * (0.26 + sweep) * Vector2(1.5, 0.73)
				var bat_size := Vector2(0.23, 0.09 + 0.05 * absf(sin(age * 31.0 + index))) * span
				energy.draw_texture_rect_region(BAT, Rect2(at - bat_size * 0.5, bat_size), Rect2(40, 61, 80, 37), tint)
		Characters.Kind.REM:
			for index in range(8):
				var axis := Vector2.from_angle(index * TAU / 8.0 - age * 0.32)
				var root := center + axis * span * (0.33 + 0.54 * sweep)
				var tip := root + axis * span * (0.12 + 0.22 * sweep)
				var edge := axis.orthogonal() * span * 0.05
				energy.draw_colored_polygon(PackedVector2Array([root, root + edge, tip, root - edge]), Color(tint, strength * 0.48))
				energy.draw_line(root, tip, tint, 1.8, true)
		Characters.Kind.RAM:
			for index in range(3):
				var angle := TAU * index / 3.0 + age * 4.0
				var radius := span * (0.38 + 0.75 * sweep) * (0.65 + 0.14 * index)
				energy.draw_arc(center, radius, angle, angle + 1.30, 28, Color(tint, strength * 0.25), 11.0, true)
				energy.draw_arc(center, radius, angle + 0.20, angle + 1.35, 28, tint, 2.0, true)
		Characters.Kind.FRIEREN:
			for index in range(12):
				var angle := index * 2.4
				var ray := Vector2.from_angle(angle) * Vector2(1.35, 0.53)
				var at := center + ray * span * (0.24 + sweep * (0.5 + (index % 3) * 0.19))
				var petal := span * (0.017 + 0.019 * sweep)
				for part in range(5):
					energy.draw_circle(at + Vector2.from_angle(part * TAU / 5.0 + angle) * petal, petal * 0.65, Color(tint, strength * 0.63), true, -1.0, true)
				energy.draw_circle(at, petal * 0.48, Color("#F6D77C", strength), true, -1.0, true)
		Characters.Kind.MARIN:
			for index in range(6):
				var angle := index * TAU / 6.0 + age * 0.70
				var ray := Vector2.from_angle(angle)
				var thread := PackedVector2Array()
				for step in range(15):
					var t := step / 14.0
					thread.append(center + (ray * t * (1.08 - sweep * 0.16) + ray.orthogonal() * sin(t * PI) * 0.31) * span)
				energy.draw_polyline(thread, Color(tint, strength * 0.22), 6.0, true)
				energy.draw_polyline(thread, tint, 1.3, true)
		Characters.Kind.JINWOO:
			for index in range(7):
				var along := (index - 3) / 3.0
				var at := center + Vector2(along * 1.22, 0.58 - sweep * (0.2 + 0.24 * absf(along))) * span
				var height := span * (0.12 + sweep * 0.40)
				energy.draw_polyline(PackedVector2Array([at + Vector2(-6, 10), at - Vector2(11, height * 0.55), at - Vector2(-5, height), at + Vector2(9, -height * 0.38), at]), Color(tint, strength * 0.63), 2.1, true)
		Characters.Kind.CAPRI:
			for index in range(12):
				var offset := ((index % 2) * 2.0 - 1.0) * (0.62 + sweep * 0.77)
				var line := fposmod(index * 0.618 + age * 0.42, 1.0)
				var at := center + Vector2(offset, line - 0.78) * span
				var trim := Vector2(span * (0.12 + (index % 3) * 0.038), 2.0)
				energy.draw_rect(Rect2(at.round(), trim), Color(tint if index % 3 != 0 else Color("#ADFFA5"), strength * sin(line * PI)))

