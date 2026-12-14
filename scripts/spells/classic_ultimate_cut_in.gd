extends Control

signal finished

const PORTRAITS = preload("res://art/player/classic-ultimates.png")
const INK = preload("res://scripts/spells/gojo_domain_portrait.gdshader")
const DURATION := 1.18
const PALETTE := [Color("#FF9B67"), Color("#9CE7FF"), Color("#FFE380"), Color("#91FFD2")]

var kind := 0
var flashes_enabled := true
var age := 0.0
var opacity := 0.0
var portrait := TextureRect.new()
var accents := Control.new()


static func portrait_for(index: int) -> AtlasTexture:
	var cell := PORTRAITS.get_size() * 0.5
	var texture := AtlasTexture.new()
	texture.atlas = PORTRAITS
	texture.region = Rect2(Vector2(index % 2, floori(index * 0.5)) * cell, cell)
	texture.filter_clip = true
	return texture


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	portrait.mouse_filter = MOUSE_FILTER_IGNORE
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.texture = portrait_for(kind)
	var shader := ShaderMaterial.new()
	shader.shader = INK
	portrait.material = shader
	portrait.modulate.a = 0.0
	add_child(portrait)
	accents.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(accents)
	accents.draw.connect(draw_motif)


func _process(delta: float) -> void:
	age = minf(age + delta, DURATION)
	opacity = smoothstep(0.0, 0.21, age) * (1.0 - smoothstep(0.78, DURATION, age))
	var scale_in := minf(size.y * 0.91, size.x * 0.63)
	portrait.size = Vector2(scale_in * 1.07, scale_in) * lerpf(0.93, 1.04, age / DURATION)
	portrait.position = size * Vector2(0.51, 0.51) - portrait.size * 0.5 + Vector2(28.0, 18.0) * (1.0 - smoothstep(0.0, 0.32, age))
	portrait.modulate.a = opacity * 0.64
	queue_redraw()
	accents.queue_redraw()
	if age >= DURATION:
		set_process(false)
		finished.emit()
		queue_free()


func _draw() -> void:
	if opacity <= 0.0:
		return
	var tint: Color = PALETTE[kind]
	var center := portrait.get_rect().get_center()
	var radius := portrait.size.y * 0.53
	draw_rect(Rect2(Vector2.ZERO, size), Color(tint.darkened(0.92), opacity * 0.28))
	draw_circle(center, radius, Color(tint, opacity * 0.11), true, -1.0, true)
	for index in range(8):
		var phase := index * TAU / 8.0 + age * 0.55
		draw_arc(center, radius, phase, phase + 0.48, 16, Color(tint, opacity * 0.56), 2.0, true)
		var axis := Vector2.from_angle(phase)
		draw_line(center + axis * (radius + 8.0), center + axis * (radius + 19.0), Color(tint, opacity * 0.65), 2.0, true)
	for index in range(26):
		var phase := fposmod(index * 0.618 - age * 0.76, 1.0)
		var axis := Vector2.from_angle(index * 2.4 + age * 0.80)
		var point := center + axis * radius * (0.52 + phase * 0.70)
		draw_rect(Rect2(point, Vector2(2.0, 2.0)), Color(tint, opacity * sin(phase * PI) * 0.77))


func draw_motif() -> void:
	if opacity <= 0.0:
		return
	var tint: Color = PALETTE[kind]
	var gain := opacity * smoothstep(0.16, 0.55, age)
	var center := portrait.position + portrait.size * Vector2(0.52, 0.64)
	var radius := portrait.size.y * lerpf(0.08, 0.27, smoothstep(0.18, 0.82, age))
	var light := 0.83 if flashes_enabled else 0.50
	match kind:
		0:
			for index in range(5):
				var angle := index * TAU / 5.0 + age * 2.5
				var spark := center + Vector2.from_angle(angle) * radius
				accents.draw_arc(center, radius, angle - 0.58, angle, 20, Color(tint, gain * 0.46), 5.0, true)
				accents.draw_circle(spark, 10.0, Color(tint, gain * 0.33), true, -1.0, true)
				accents.draw_circle(spark, 4.0, Color("#FFF3BD", gain * light), true, -1.0, true)
		1:
			for index in range(6):
				var axis := Vector2.from_angle(index * TAU / 6.0 + age * 0.30)
				var tip := center + axis * radius
				var edges := PackedVector2Array([center, center + axis * radius * 0.58 + axis.orthogonal() * radius * 0.10, tip, center + axis * radius * 0.58 - axis.orthogonal() * radius * 0.10, center])
				accents.draw_polyline(edges, Color(tint, gain * light), 1.8, true)
		2:
			for index in range(3):
				var axis := Vector2.from_angle(index * TAU / 3.0 + age * 1.7)
				var bolt := PackedVector2Array([center])
				for step in range(1, 6):
					var along := float(step) / 5.0
					var jag := sin(step * 13.0 + index * 7.0 + floorf(age * 15.0)) * 0.19 * sin(along * PI)
					bolt.append(center + (axis * along + axis.orthogonal() * jag) * radius * 1.53)
				accents.draw_polyline(bolt, Color(tint, gain * 0.22), 8.0, true)
				accents.draw_polyline(bolt, Color(tint, gain * light), 2.1, true)
		3:
			for index in range(8):
				var axis := Vector2.from_angle(index * TAU / 8.0 + age * 1.82)
				var at := center + axis * radius * Vector2(1.0, 0.53)
				var width := 7.0 + 2.0 * sin(index + age * 5.0)
				var diamond := PackedVector2Array([at + Vector2(0, -width), at + Vector2(width, 0), at + Vector2(0, width), at - Vector2(width, 0), at + Vector2(0, -width)])
				accents.draw_polyline(diamond, Color(tint, gain * light), 2.0, true)
