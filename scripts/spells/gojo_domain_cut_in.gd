extends Control

signal finished

const SHEET = preload("res://resources/inactive_effect_texture.tres")
const PORTRAIT_SHADER = preload("res://scripts/spells/gojo_domain_portrait.gdshader")
const FRAME_SIZE := Vector2i(480, 512)
const SHEET_X := 22
const POSE_ENDS := [0.15, 0.30, 0.46, 0.67, 0.99, 1.32]
const DURATION := 1.32
const VIOLET := Color("#B689FF")
const LIGHT := Color("#ECE0FF")
const BLUE := Color("#63ADFF")
const RED := Color("#F476AB")

var portrait := TextureRect.new()
var energy := Control.new()
var poses: Array[AtlasTexture] = []
var age := 0.0
var opacity := 0.0
var current_pose := 0
var flashes_enabled := true


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	portrait.mouse_filter = MOUSE_FILTER_IGNORE
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var material_instance := ShaderMaterial.new()
	material_instance.shader = PORTRAIT_SHADER
	portrait.material = material_instance
	for index in range(POSE_ENDS.size()):
		var texture := AtlasTexture.new()
		texture.atlas = SHEET
		texture.region = Rect2(Vector2(SHEET_X + (index % 3) * FRAME_SIZE.x, floori(index / 3.0) * FRAME_SIZE.y), Vector2(FRAME_SIZE))
		texture.filter_clip = true
		poses.append(texture)
	portrait.texture = poses[0]
	portrait.modulate.a = 0.0
	add_child(portrait)
	energy.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(energy)
	energy.draw.connect(draw_energy)
	resized.connect(place_portrait)
	place_portrait()


func _process(delta: float) -> void:
	age = minf(DURATION, age + delta)
	while current_pose < poses.size() - 1 and age >= POSE_ENDS[current_pose]:
		current_pose += 1
		portrait.texture = poses[current_pose]
	opacity = smoothstep(0.0, 0.20, age) * (1.0 - smoothstep(0.89, DURATION, age))
	portrait.modulate.a = opacity * 0.66
	place_portrait()
	queue_redraw()
	energy.queue_redraw()
	if age >= DURATION:
		set_process(false)
		finished.emit()
		queue_free()


func place_portrait() -> void:
	var height := minf(size.y * 0.94, size.x * 0.77)
	var frame := Vector2(height * FRAME_SIZE.x / FRAME_SIZE.y * 1.18, height)
	var entrance := 1.0 - smoothstep(0.0, 0.24, age)
	var camera_push := smoothstep(0.0, DURATION, age)
	portrait.size = frame * (0.97 + 0.06 * camera_push)
	portrait.position = (size * Vector2(0.53, 0.52) - portrait.size * 0.5 + Vector2(26.0, 12.0) * entrance).round()


func _draw() -> void:
	if opacity <= 0.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.045, 0.017, 0.10, opacity * 0.23))
	var center := portrait.position + portrait.size * Vector2(0.51, 0.47)
	var radius := portrait.size.y * 0.49
	var rotation_angle := age * 0.36
	draw_circle(center, radius * 0.96, Color("#743DC4", opacity * 0.10), true, -1.0, true)
	draw_arc(center, radius, 0.0, TAU, 96, Color(VIOLET, opacity * 0.23), 1.4, true)
	draw_arc(center, radius * 0.82, 0.0, TAU, 88, Color(VIOLET, opacity * 0.18), 1.0, true)
	for index in range(8):
		var angle := rotation_angle + TAU * index / 8.0
		draw_arc(center, radius * 1.075, angle, angle + 0.40, 16, Color(VIOLET, opacity * 0.41), 2.0, true)
		var axis := Vector2.from_angle(angle)
		draw_line(center + axis * radius * 1.04, center + axis * radius * 1.13, Color(VIOLET, opacity * 0.36), 1.0, true)
		var rune := center + axis * radius * 1.15
		draw_line(rune - axis * 7.0, rune + axis * 7.0, Color(LIGHT, opacity * 0.49), 1.4, true)
		draw_line(rune - axis.orthogonal() * 4.0, rune + axis.orthogonal() * 4.0, Color(LIGHT, opacity * 0.49), 1.4, true)
	for index in range(32):
		var phase := fposmod(float(index) * 0.618 - age * 0.49, 1.0)
		var angle := float(index) * 2.4 + age * 0.32
		var spark := center + Vector2.from_angle(angle) * radius * (0.58 + phase * 0.80)
		var scale_px := 1.4 + float(index % 3)
		draw_rect(Rect2(spark.round(), Vector2(scale_px, scale_px * 0.65)), Color(LIGHT, opacity * sin(PI * phase) * 0.54))


func draw_energy() -> void:
	var seals := smoothstep(0.30, 0.70, age)
	if opacity <= 0.0 or seals <= 0.0:
		return
	var factor := portrait.size.y / 640.0
	var hand := portrait.position + portrait.size * Vector2(0.516, 0.52)
	var convergence := smoothstep(0.45, 1.04, age)
	var orbit_radius := lerpf(122.0, 16.0, convergence) * factor
	var glow := seals * opacity
	for index in range(2):
		var hue := BLUE if index == 0 else RED
		var angle := age * 5.8 + PI * index
		var arc := PackedVector2Array()
		for step in range(15):
			var progress := float(step) / 14.0
			var axis := Vector2.from_angle(angle - progress * 0.90) * Vector2(1.0, 0.57)
			arc.append(hand + axis * orbit_radius * (1.0 + progress * 0.42))
		energy.draw_polyline(arc, Color(hue, glow * 0.24), 8.0 * factor, true)
		energy.draw_polyline(arc, Color(hue, glow * 0.83), 1.8 * factor, true)
		energy.draw_circle(arc[0], (3.5 + convergence * 2.5) * factor, Color(hue, glow), true, -1.0, true)
	var bloom := convergence * glow
	var bright := 1.0 if flashes_enabled else 0.55
	energy.draw_circle(hand, (12.0 + 29.0 * convergence) * factor, Color(VIOLET, bloom * 0.15 * bright), true, -1.0, true)
	energy.draw_circle(hand, (4.0 + 5.0 * convergence) * factor, Color(LIGHT, bloom * 0.86 * bright), true, -1.0, true)
	var ray := (15.0 + convergence * 18.0) * factor
	energy.draw_line(hand - Vector2(ray, 0), hand + Vector2(ray, 0), Color(VIOLET, bloom * 0.78 * bright), 1.4, true)
	energy.draw_line(hand - Vector2(0, ray * 0.5), hand + Vector2(0, ray * 0.5), Color(LIGHT, bloom * 0.78 * bright), 1.4, true)
