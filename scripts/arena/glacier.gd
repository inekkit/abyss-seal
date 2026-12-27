extends Node2D

const SNOWFIELD := preload("res://art/arena/glacier/snowfield.png")
const ICE := preload("res://art/arena/glacier/ice.png")
const ICE_SIZE := Vector2(2470, 1490)
const TRAIL_STEPS := 16
# В координатах исходной текстуры. Общая проекция арены переводит их в игровые единицы.
const EDGE := [
	Vector2(111, 202), Vector2(138, 182), Vector2(190, 160), Vector2(238, 146),
	Vector2(364, 146), Vector2(438, 143), Vector2(510, 137), Vector2(627, 152),
	Vector2(706, 144), Vector2(771, 154), Vector2(882, 151), Vector2(963, 142),
	Vector2(1060, 145), Vector2(1158, 151), Vector2(1241, 150), Vector2(1347, 167),
	Vector2(1398, 190), Vector2(1398, 247), Vector2(1422, 276), Vector2(1398, 326),
	Vector2(1390, 378), Vector2(1412, 402), Vector2(1394, 447), Vector2(1393, 517),
	Vector2(1406, 565), Vector2(1393, 619), Vector2(1416, 663), Vector2(1400, 705),
	Vector2(1398, 760), Vector2(1420, 791), Vector2(1424, 848), Vector2(1403, 878),
	Vector2(1284, 893), Vector2(1130, 890), Vector2(1030, 891), Vector2(931, 884),
	Vector2(787, 893), Vector2(690, 888), Vector2(556, 894), Vector2(451, 887),
	Vector2(328, 892), Vector2(230, 885), Vector2(137, 888), Vector2(108, 871),
	Vector2(107, 825), Vector2(104, 748), Vector2(126, 691), Vector2(120, 657),
	Vector2(134, 605), Vector2(131, 561), Vector2(108, 525), Vector2(100, 471),
	Vector2(116, 424), Vector2(117, 377), Vector2(139, 344), Vector2(129, 263),
	Vector2(113, 241),
]

var frost := ShaderMaterial.new()
var floor_material: ShaderMaterial
var ice_material := ShaderMaterial.new()
var ice_mask := BitMap.new()
var ice := Sprite2D.new()
var spray := CPUParticles2D.new()
var hero: CharacterBody2D
var clock := 0.0
var trail := PackedVector2Array()


func setup(player: CharacterBody2D, actors: Node2D) -> void:
	name = "Glacier"
	z_index = -1
	hero = player
	frost.shader = preload("res://resources/glacier_frost.gdshader")
	actors.child_entered_tree.connect(_dress_enemy)
	ice.name = "Ice"
	ice.texture = ICE
	ice.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ice.scale = ICE_SIZE / ICE.get_size()
	ice.position = Vector2(-60, 65)
	ice.z_index = -7
	ice_material.shader = preload("res://resources/glacier_ice.gdshader")
	ice_material.set_shader_parameter("facets", preload("res://art/arena/glacier/blue-ice.png"))
	ice.material = ice_material
	add_child(ice)
	# Используем прозрачность той же текстуры, что видит игрок, без дополнительных коллайдеров.
	ice_mask.create_from_image_alpha(ICE.get_image(), 0.5)
	player.ice_at = is_ice
	_snow_layer(980, 2.0, 64.0, -3)
	_snow_layer(400, 3.5, 93.0, 4)
	_setup_spray()


func configure_floor(material: ShaderMaterial) -> void:
	floor_material = material
	material.shader = preload("res://resources/glacier_floor.gdshader")
	material.set_shader_parameter("landscape", SNOWFIELD)


func is_ice(world_point: Vector2) -> bool:
	var point := ice.to_local(world_point) + ICE.get_size() * 0.5
	if not Rect2(Vector2.ZERO, ICE.get_size()).has_point(point):
		return false
	return ice_mask.get_bitv(Vector2i(point))


func _dress_enemy(actor: Node) -> void:
	if not actor is CharacterBody2D or actor == hero:
		return
	# Обрабатываем только сам спрайт, не перекрашивая предупреждения об атаках и шкалы.
	var sprite := actor.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null:
		sprite = actor.get_node_or_null("Animation") as AnimatedSprite2D
	if sprite != null:
		sprite.material = frost


func _snow_layer(count: int, size: float, speed: float, layer: int) -> void:
	var flakes := CPUParticles2D.new()
	flakes.name = "SnowFar" if layer < 0 else "SnowNear"
	flakes.z_index = layer
	flakes.amount = count
	flakes.lifetime = 7.0
	flakes.preprocess = flakes.lifetime
	flakes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	flakes.emission_rect_extents = Vector2(2090, 1670)
	flakes.position = Vector2(110, -230)
	flakes.gravity = Vector2.ZERO
	flakes.direction = Vector2(-0.49, 1).normalized()
	flakes.spread = 14.0
	flakes.initial_velocity_min = speed * 0.62
	flakes.initial_velocity_max = speed
	flakes.scale_amount_min = size * 0.56
	flakes.scale_amount_max = size
	flakes.color_ramp = _fade(Color("#EEF8FF", 0.74 if layer < 0 else 0.57))
	add_child(flakes)


func _fade(tint: Color) -> Gradient:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.16, 0.68, 1.0])
	ramp.colors = PackedColorArray([Color(tint, 0), tint, tint, Color(tint, 0)])
	return ramp


func _setup_spray() -> void:
	spray.name = "IceSpray"
	spray.emitting = false
	spray.local_coords = false
	spray.amount = 16
	spray.lifetime = 0.31
	spray.gravity = Vector2(0, 135)
	spray.spread = 50
	spray.initial_velocity_min = 22
	spray.initial_velocity_max = 72
	spray.scale_amount_min = 1.5
	spray.scale_amount_max = 3.4
	spray.color_ramp = _fade(Color("#DDFAFF"))
	spray.z_index = -1
	add_child(spray)


func _physics_process(_delta: float) -> void:
	# Короткий след повторяет фактическую траекторию, в том числе при смене направления.
	var feet := to_local(hero.global_position)
	if not trail.is_empty() and trail[-1].distance_squared_to(feet) > 48.0 * 48.0:
		trail.clear()
	var skating: bool = hero.sliding and hero.velocity.length_squared() > 900.0 and not hero.is_dead
	spray.global_position = hero.global_position
	spray.emitting = skating
	if skating:
		spray.direction = -hero.velocity.normalized()
		trail.append(feet)
	if not trail.is_empty() and (not skating or trail.size() > TRAIL_STEPS):
		trail.remove_at(0)
	queue_redraw()


func _draw() -> void:
	if not hero.is_visible_in_tree() or hero.is_dead:
		return
	if trail.size() >= 2:
		var colors := PackedColorArray()
		for i in trail.size():
			colors.append(Color("#CDF9FF", 0.64 * i / TRAIL_STEPS))
		draw_polyline_colors(trail, colors, 2.0)
	draw_set_transform(to_local(hero.global_position), 0.0, Vector2(1.0, 0.33))
	draw_circle(Vector2.ZERO, 16.0, Color("#10284F", 0.36))


func _process(delta: float) -> void:
	clock += delta
	floor_material.set_shader_parameter("clock", clock)
	ice_material.set_shader_parameter("clock", clock)
