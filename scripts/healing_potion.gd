extends Node2D

const SPRITE = preload("res://art/items/healing-potion.png")
const GLEAM = preload("res://resources/healing_potion_gleam.gdshader")

var age := 0.0
var bottle := Sprite2D.new()


func _ready() -> void:
	bottle.texture = SPRITE
	bottle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bottle.material = gleam_material(float(get_instance_id() % 17) / 17.0)
	bottle.position.y = -12.0
	bottle.scale = Vector2.ONE * (42.0 / SPRITE.get_height())
	add_child(bottle)


static func gleam_material(offset: float) -> ShaderMaterial:
	var shine := ShaderMaterial.new()
	shine.shader = GLEAM
	shine.set_shader_parameter("phase_offset", offset)
	return shine


func _process(delta: float) -> void:
	age += delta
	var bob := sin(age * 3.4)
	bottle.position.y = -12.0 + 3.0 * bob
	bottle.rotation = 0.09 * bob
	queue_redraw()


func _draw() -> void:
	var pulse := sin(age * 3.4)
	draw_circle(Vector2.ZERO, 24, Color("#F36B99", 0.11 + 0.035 * pulse), true, -1.0, true)
	draw_arc(Vector2.ZERO, 21, 0, TAU, 36, Color("#F687AB", 0.5 + 0.12 * pulse), 1.3, true)
