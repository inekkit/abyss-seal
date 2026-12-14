extends RefCounted

const CELL := 36.0
const REGION := Rect2i(-44, -32, 89, 65)
var revision := 0
var grids: Dictionary[int, AStarGrid2D] = {}
var solved: Dictionary = {}
var searches_left := 10
var search_frame := -1
var path_queries := 0
var path_time_usec := 0


func invalidate() -> void:
	grids.clear()
	solved.clear()
	revision += 1


func path(arena: Node2D, from: Vector2, to: Vector2, clearance: float, force_grid := false) -> PackedVector2Array:
	var direction := from.direction_to(to)
	if direction == Vector2.ZERO:
		return PackedVector2Array()
	var distance := from.distance_to(to)
	var look := minf(distance, 126.0)
	var next := from + direction * look
	if not force_grid and segment_clear(arena, from, next, clearance):
		return PackedVector2Array([next])
	if arena.altar_radius > 0.0 and from.distance_to(arena.altar_center) < arena.altar_radius + clearance:
		var away: Vector2 = arena.altar_center.direction_to(from)
		if away.is_zero_approx():
			away = direction
		return PackedVector2Array([from + away * 75.0])
	var bucket := maxi(16, ceili(clearance / 8.0) * 8)
	var graph := grid_for(arena, bucket)
	var start := nearest(graph, Vector2i((arena.to_local(from) / CELL).round()))
	var finish := nearest(graph, Vector2i((arena.to_local(to) / CELL).round()))
	if not graph.is_in_boundsv(start) or not graph.is_in_boundsv(finish):
		return PackedVector2Array()
	var key := Vector4i(start.x, start.y, finish.x, finish.y)
	var plate: Dictionary = solved.get_or_add(bucket, {})
	if not plate.has(key):
		var frame := Engine.get_physics_frames()
		if frame != search_frame:
			search_frame = frame
			searches_left = 10
		if searches_left <= 0:
			return PackedVector2Array()
		searches_left -= 1
		if plate.size() > 280:
			plate.clear()
		var began := Time.get_ticks_usec()
		plate[key] = graph.get_point_path(start, finish, true)
		path_time_usec += Time.get_ticks_usec() - began
		path_queries += 1
	var local: PackedVector2Array = plate[key]
	var result := PackedVector2Array()
	for index in range(mini(local.size(), 8)):
		var point := arena.to_global(local[index])
		if from.distance_squared_to(point) >= 10.0 ** 2:
			result.append(point)
	while result.size() > 1 and segment_clear(arena, from, result[1], clearance):
		result.remove_at(0)
	return result


func segment_clear(arena: Node2D, from: Vector2, to: Vector2, clearance: float) -> bool:
	var intervals := maxi(1, ceili(from.distance_to(to) / 24.0))
	for i in range(1, intervals + 1):
		if not arena.enemy_clear(from.lerp(to, float(i) / intervals), clearance):
			return false
	return true


func grid_for(arena: Node2D, bucket: int) -> AStarGrid2D:
	if not grids.has(bucket):
		var graph := AStarGrid2D.new()
		graph.region = REGION
		graph.cell_size = Vector2.ONE * CELL
		graph.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		graph.update()
		for y in range(REGION.position.y, REGION.end.y):
			for x in range(REGION.position.x, REGION.end.x):
				var id := Vector2i(x, y)
				if not arena.enemy_clear(arena.to_global(Vector2(id) * CELL), bucket + 9.0):
					graph.set_point_solid(id)
		grids[bucket] = graph
	return grids[bucket]


func nearest(graph: AStarGrid2D, id: Vector2i) -> Vector2i:
	var best := Vector2i(999, 999)
	var distance := INF
	for y in range(-4, 5):
		for x in range(-4, 5):
			var cell := id + Vector2i(x, y)
			var score := float(x * x + y * y)
			if score < distance and graph.is_in_boundsv(cell) and not graph.is_point_solid(cell):
				best = cell
				distance = score
	return best

