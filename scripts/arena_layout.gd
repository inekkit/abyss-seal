extends Node2D

const Routes = preload("res://scripts/arena_routes.gd")
const ENEMY_WARD_LAYER := 32
const FissureArt = preload("res://scripts/arena_fissure_art.gd")
const ABYSS_SHADER = preload("res://resources/arena_fissure.gdshader")
const STRATA = preload("res://art/arena/reference-fissures/basalt-wall-detail.png")
const PIT_LAYER := 1
const ART_FLOOR_START := Vector2(0.086, 0.135)
const ART_FLOOR_END := Vector2(0.914, 0.875)
const ART_REFERENCE_SIZE := Vector2(1536, 1024)

# Контур проходит по краям, обращённым к полу, по часовой стрелке в координатах изображения.
const ROCK_EDGE := [
	Vector2(153, 171), Vector2(201, 143), Vector2(265, 140),
	Vector2(332, 146), Vector2(404, 142), Vector2(467, 146),
	Vector2(532, 139), Vector2(591, 144), Vector2(660, 149),
	Vector2(718, 143), Vector2(784, 149), Vector2(840, 144),
	Vector2(908, 139), Vector2(964, 146), Vector2(1021, 143),
	Vector2(1090, 146), Vector2(1165, 145), Vector2(1238, 149),
	Vector2(1314, 152), Vector2(1361, 167), Vector2(1391, 194),
	Vector2(1415, 239), Vector2(1425, 277), Vector2(1410, 315),
	Vector2(1395, 354), Vector2(1408, 393), Vector2(1396, 432),
	Vector2(1387, 474), Vector2(1394, 511), Vector2(1390, 550),
	Vector2(1401, 588), Vector2(1403, 630), Vector2(1405, 669),
	Vector2(1399, 712), Vector2(1398, 749), Vector2(1413, 774),
	Vector2(1424, 790), Vector2(1436, 815), Vector2(1437, 837),
	Vector2(1435, 857), Vector2(1421, 870), Vector2(1407, 880),
	Vector2(1389, 888), Vector2(1373, 894), Vector2(1357, 899),
	Vector2(1304, 902), Vector2(1241, 900), Vector2(1164, 897),
	Vector2(1090, 893),
	Vector2(1012, 883), Vector2(944, 888), Vector2(864, 891),
	Vector2(798, 894), Vector2(724, 895), Vector2(657, 889),
	Vector2(572, 892), Vector2(495, 893), Vector2(420, 889),
	Vector2(344, 890), Vector2(274, 894), Vector2(205, 888),
	Vector2(137, 877), Vector2(100, 853), Vector2(98, 808),
	Vector2(104, 770), Vector2(113, 729), Vector2(126, 689),
	Vector2(130, 650), Vector2(131, 616), Vector2(134, 577),
	Vector2(118, 539), Vector2(113, 505), Vector2(105, 474),
	Vector2(121, 442), Vector2(116, 400), Vector2(136, 365),
	Vector2(133, 327), Vector2(146, 289), Vector2(128, 252),
	Vector2(111, 220), Vector2(126, 194),
]

var pits: Array[StaticBody2D] = []
var decorations: Array[Sprite2D] = []
var perimeter := PackedVector2Array()
var open_core := Rect2()
var routes := Routes.new()
var altar_center: Vector2:
	get:
		return ward_body.global_position if is_instance_valid(ward_body) else Vector2.INF
var altar_radius := 0.0
var ward_body: StaticBody2D

func set_altar_ward(anchor: Node2D, radius: float) -> void:
	clear_altar_ward()
	altar_radius = radius
	routes.invalidate()
	ward_body = StaticBody2D.new()
	ward_body.collision_layer = ENEMY_WARD_LAYER
	ward_body.collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	collider.shape = shape
	ward_body.add_child(collider)
	anchor.add_child(ward_body)
	anchor.ground_point_moved.connect(routes.invalidate)


func clear_altar_ward() -> void:
	if altar_radius > 0.0:
		routes.invalidate()
	altar_radius = 0.0
	if is_instance_valid(ward_body):
		var anchor := ward_body.get_parent()
		if anchor.ground_point_moved.is_connected(routes.invalidate):
			anchor.ground_point_moved.disconnect(routes.invalidate)
		ward_body.collision_layer = 0
		ward_body.queue_free()
	ward_body = null


func enemy_clear(at: Vector2, margin: float) -> bool:
	return (altar_radius == 0.0 or at.distance_squared_to(altar_center) >= (altar_radius + margin) ** 2) and is_clear(at, margin)


func set_rock_boundary(walkable_size: Vector2, scenery_size: Vector2, edge: Array = ROCK_EDGE) -> void:
	var inner_half := walkable_size * 0.5
	var outer_half := scenery_size * 0.5
	for point: Vector2 in edge:
		perimeter.append(art_to_world(point / ART_REFERENCE_SIZE, inner_half, outer_half))
	var core_start := art_to_world(Vector2(177, 172) / ART_REFERENCE_SIZE, inner_half, outer_half)
	var core_end := art_to_world(Vector2(1350, 870) / ART_REFERENCE_SIZE, inner_half, outer_half)
	open_core = Rect2(core_start, core_end - core_start)

	var wall := StaticBody2D.new()
	wall.name = "RockBoundary"
	wall.collision_layer = PIT_LAYER
	wall.collision_mask = 0
	var shape := CollisionPolygon2D.new()
	shape.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
	shape.polygon = perimeter
	wall.add_child(shape)
	add_child(wall)


# Обратное преобразование компенсирует растяжение трёх участков текстуры арены в шейдере.
func art_to_world(uv: Vector2, inner_half: Vector2, outer_half: Vector2) -> Vector2:
	var inside := ((uv - ART_FLOOR_START) / (ART_FLOOR_END - ART_FLOOR_START)).clamp(Vector2.ZERO, Vector2.ONE)
	var before := (uv - ART_FLOOR_START).min(Vector2.ZERO) / ART_FLOOR_START
	var after := (uv - ART_FLOOR_END).max(Vector2.ZERO) / (Vector2.ONE - ART_FLOOR_END)
	return (inside * 2.0 - Vector2.ONE) * inner_half + (before + after) * (outer_half - inner_half)


func is_inside_perimeter(point: Vector2, margin: float) -> bool:
	if perimeter.is_empty() or open_core.grow(-margin).has_point(point):
		return true
	if not Geometry2D.is_point_in_polygon(point, perimeter):
		return false
	for index in range(perimeter.size()):
		var closest := Geometry2D.get_closest_point_to_segment(point, perimeter[index], perimeter[(index + 1) % perimeter.size()])
		if point.distance_squared_to(closest) < margin * margin:
			return false
	return true


func generate(seed_value: int = -1) -> void:
	# При инициализации арены размещаем пропасти по фиксированной схеме с референса.
	for pit in pits:
		remove_child(pit)
		pit.queue_free()
	pits.clear()
	for crack in decorations:
		remove_child(crack)
		crack.queue_free()
	decorations.clear()

	var rng := RandomNumberGenerator.new()
	if seed_value < 0:
		rng.randomize()
	else:
		rng.seed = seed_value
	for index in range(FissureArt.OPENINGS.size()):
		add_fissure(FissureArt.OPENINGS[index], index, rng.randf_range(0.0, 71.0))
	for item: Array in FissureArt.CRACKS:
		var crack := make_reference_sprite(item[0], item[1])
		crack.z_index = -3
		add_child(crack)
		decorations.append(crack)
	routes.invalidate()


func reference_to_arena(point: Vector2) -> Vector2:
	return (point - FissureArt.REFERENCE_CENTER) * FissureArt.WORLD_UNITS_PER_PIXEL


func add_fissure(item: Array, index: int, phase: float) -> void:
	var pit := StaticBody2D.new()
	pit.name = "Abyss"
	pit.position = reference_to_arena(item[1])
	pit.z_index = -2
	pit.collision_layer = PIT_LAYER
	pit.collision_mask = 0
	pit.set_meta("variant", index)
	var polygon := PackedVector2Array()
	for point: Vector2 in item[2]:
		polygon.append(reference_to_arena(point) - pit.position)

	var bounds := Rect2(polygon[0], Vector2.ZERO)
	for point in polygon:
		bounds = bounds.expand(point)
	pit.set_meta("outline", polygon)
	pit.set_meta("bounds", bounds)
	var collider := CollisionPolygon2D.new()
	collider.polygon = polygon
	pit.add_child(collider)

	var shaft := make_reference_sprite(item[0], item[1])
	shaft.position = Vector2.ZERO
	var surface := ShaderMaterial.new()
	surface.shader = ABYSS_SHADER
	surface.set_shader_parameter("phase_offset", phase)
	surface.set_shader_parameter("strata_atlas", STRATA)
	surface.set_shader_parameter("strata_span", shaft.texture.get_size() / Vector2(347.0, 270.0))
	var settings := get_node_or_null("/root/GameSettings")
	surface.set_shader_parameter("spark_strength", 1.0 if settings == null or settings.values["screen_flashes"] else 0.15)
	shaft.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shaft.material = surface
	pit.add_child(shaft)
	pit.set_meta("sprite_bounds", Rect2(pit.position, shaft.texture.get_size() * shaft.scale))
	add_child(pit, true)
	pits.append(pit)


func make_reference_sprite(texture: Texture2D, origin: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.position = reference_to_arena(origin)
	sprite.scale = Vector2.ONE * FissureArt.WORLD_UNITS_PER_PIXEL
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite


func is_clear(point: Vector2, margin: float = 30.0) -> bool:
	if not is_inside_perimeter(to_local(point), margin):
		return false
	for pit in pits:
		var local := pit.to_local(point)
		var bounds: Rect2 = pit.get_meta("bounds")
		if not bounds.grow(margin).has_point(local):
			continue
		var outline: PackedVector2Array = pit.get_meta("outline")
		if Geometry2D.is_point_in_polygon(local, outline):
			return false
		for index in range(outline.size()):
			var closest := Geometry2D.get_closest_point_to_segment(local, outline[index], outline[(index + 1) % outline.size()])
			if local.distance_squared_to(closest) < margin * margin:
				return false
	return true


func free_point(area: Rect2, origin: Vector2, distance: float, margin: float = 30.0) -> Vector2:
	for attempt in range(100):
		var point := area.position + Vector2(randf(), randf()) * area.size
		if point.distance_to(origin) >= distance and is_clear(point, margin):
			return point
	var best := Vector2.INF
	var best_distance := -1.0
	for y in range(7):
		for x in range(9):
			var point := area.position + area.size * Vector2((x + 0.5) / 9.0, (y + 0.5) / 7.0)
			var gap := point.distance_squared_to(origin)
			if gap > best_distance and is_clear(point, margin):
				best = point
				best_distance = gap
	if best.is_finite():
		return best
	# В узкой области свободной точки может не быть. Тогда выбираем ближайшую безопасную точку за её пределами.
	for radius: float in [96.0, 176.0, 276.0, 440.0]:
		for step in range(12):
			var point := area.get_center() + Vector2.from_angle(TAU * step / 12.0) * radius
			if is_clear(point, margin):
				return point
	return to_global(Vector2.ZERO)


func steer_around_pits(origin: Vector2, goal: Vector2, clearance: float = 26.0, preferred_side: float = 1.0) -> Vector2:
	var direction := origin.direction_to(goal)
	if direction == Vector2.ZERO:
		return direction
	var reach := minf(origin.distance_to(goal), 116.0)
	if route_clear(origin, direction, reach, clearance):
		return direction

	for sweep in [0.53, 0.94, 1.32, 1.66, 2.18]:
		for side in [preferred_side, -preferred_side]:
			var tangent := direction.rotated(sweep * side)
			if route_clear(origin, tangent, 88.0, clearance):
				return tangent
	return direction if route_clear(origin, direction, 23.0, minf(clearance, 19.0)) else Vector2.ZERO


func route_clear(origin: Vector2, direction: Vector2, reach: float, clearance: float) -> bool:
	return is_clear(origin + direction * reach, clearance) and is_clear(origin + direction * reach * 0.61, clearance) and (
		is_clear(origin + direction * reach * 0.29, minf(clearance, 19.0)))
