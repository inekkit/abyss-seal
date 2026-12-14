extends Node2D

const ORB_ATLAS = preload("res://art/quests/arena_pickups.png")
const BOB = preload("res://resources/experience_orb.gdshader")
static var sprite_material: ShaderMaterial
static var sprite_quad: ImageTexture

signal collected(amount: int)

var amount := 1
var magnet_radius := 78.0
var target: Node2D
var attraction_speed := 0.0
var event_attraction_speed := 0.0



func _ready() -> void:
	add_to_group("experience_orbs")
	z_index = 1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if sprite_material == null:
		sprite_material = ShaderMaterial.new()
		sprite_material.shader = BOB
		sprite_material.set_shader_parameter("pickup_sheet", ORB_ATLAS)
		var white := Image.create_empty(2, 2, false, Image.FORMAT_RGBA8)
		white.fill(Color.WHITE)
		sprite_quad = ImageTexture.create_from_image(white)
	var art := Sprite2D.new()
	art.texture = sprite_quad
	# The shader draws the existing atlas sprite and halo together.
	art.material = sprite_material
	var diameter := 7.0 * 2.7 if amount < 7 else 11.0 * 2.7
	art.scale = Vector2.ONE * diameter / art.texture.get_size()
	add_child(art)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or target.get("is_dead"):
		return

	var distance := global_position.distance_squared_to(target.global_position)
	if distance <= 16.0 ** 2:
		queue_free()
		collected.emit(amount)
		return
	if distance <= magnet_radius ** 2 or attraction_speed > 0.0:
		attraction_speed = minf(attraction_speed + 1200.0 * delta, 650.0)
		global_position = global_position.move_toward(target.global_position, attraction_speed * delta)
	elif distance <= (magnet_radius + float(target.get_meta(&"starlight_pickup_range", 0.0))) ** 2:
		event_attraction_speed = minf(maxf(275.0, event_attraction_speed + 1200.0 * delta), 650.0)
		global_position = global_position.move_toward(target.global_position, event_attraction_speed * delta)
	else:
		event_attraction_speed = 0.0

