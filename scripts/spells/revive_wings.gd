extends Control

const ART = preload("res://art/ui/seal/second-chance-wings.png")
const LIGHT := Color("#FFE2AD")
const DURATION := 2.0

var caster: Node2D
var aura := Node2D.new()
var age := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	aura.z_index = 4
	caster.add_child(aura)
	aura.draw.connect(draw_aura)
	resized.connect(queue_redraw)


func _exit_tree() -> void:
	if is_instance_valid(aura):
		aura.queue_free()


func _process(delta: float) -> void:
	age += delta
	if age >= DURATION or not is_instance_valid(caster) or caster.is_dead:
		queue_free()
		return
	queue_redraw()
	aura.queue_redraw()


func _draw() -> void:
	var alpha := smoothstep(0.0, 0.22, age) * (1.0 - smoothstep(0.70, 1.57, age))
	if alpha <= 0.0:
		return
	var center := size * Vector2(0.5, 0.61)
	var span := minf(size.x * 0.70, size.y * 1.18)
	var radius := span * 0.42
	draw_circle(center, radius, Color(LIGHT, alpha * 0.08), true, -1.0, true)
	draw_arc(center, radius, -PI * 0.95, -PI * 0.05, 66, Color(LIGHT, alpha * 0.50), 1.6, true)
	draw_wings(self, center, span, alpha * 0.63)
	for index in range(26):
		var phase := fposmod(float(index) * 0.618 + age * 0.63, 1.0)
		var offset := Vector2(sin(index * 4.0) * span * (0.18 + phase * 0.31), -phase * span * 0.33)
		draw_rect(Rect2(center + offset, Vector2(2.0 + index % 3, 2.0)), Color(LIGHT, alpha * sin(phase * PI) * 0.64))


func draw_aura() -> void:
	var alpha := smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(1.46, DURATION, age))
	for index in range(4):
		var wave := fposmod(age * 1.75 + index * 0.25, 1.0)
		aura.draw_arc(Vector2(0.0, -9.0), lerpf(20.0, 58.0, wave), 0.0, TAU, 34, Color(LIGHT, (1.0 - wave) * alpha * 0.44), 1.7, true)
	aura.draw_circle(Vector2(0.0, -23.0), 40.0, Color(LIGHT, alpha * 0.12), true, -1.0, true)
	draw_wings(aura, Vector2(0.0, -30.0), 92.0, alpha * 0.74)


func draw_wings(canvas: CanvasItem, at: Vector2, span: float, alpha: float) -> void:
	var source := ART.get_size()
	var half := source.x * 0.5
	var height := span * source.y / source.x
	var beat := sin(age * TAU * 1.85) * exp(-age * 0.55)
	for index in range(2):
		var side := -1.0 if index == 0 else 1.0
		canvas.draw_set_transform(at, side * (0.09 + beat * 0.30), Vector2(1.0 - absf(beat) * 0.19, 1.0))
		var x := -span * 0.5 if index == 0 else 0.0
		var region := Rect2(index * half, 0.0, half, source.y)
		canvas.draw_texture_rect_region(ART, Rect2(x, -height * 0.71, span * 0.5, height), region, Color(1.0, 0.91, 0.82, alpha), false, true)
	canvas.draw_set_transform(Vector2.ZERO)
