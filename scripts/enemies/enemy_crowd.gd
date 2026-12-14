extends Node

const CELL_SIZE := 92.0
const ATTACK_DIRECTIONS := 6
const ATTACK_WIDTH := TAU / ATTACK_DIRECTIONS
const RESHUFFLE_INTERVAL := 0.09

var player: Node2D
var dense := false
var cells := {}
var cell_sums: Dictionary[Vector2i, Vector2] = {}
var front: Array[int] = []
var time_left := 0.0


func _ready() -> void:
	front.resize(ATTACK_DIRECTIONS)


func _physics_process(delta: float) -> void:
	time_left -= delta
	if time_left <= 0.0:
		time_left += RESHUFFLE_INTERVAL
		update_layout()


func update_layout() -> void:
	cells.clear()
	cell_sums.clear()
	front.fill(0)
	if not is_instance_valid(player):
		return
	var origin := player.global_position
	var creatures := get_tree().get_nodes_in_group(&"regular_enemies")
	dense = creatures.size() > (92 if dense else 110)
	for enemy: Node2D in creatures:
		if enemy.is_queued_for_deletion():
			continue
		var key := cell_at(enemy.global_position)
		if not cells.has(key):
			cells[key] = []
		cells[key].append(enemy.get_instance_id())
		if dense:
			cell_sums[key] = cell_sums.get(key, Vector2.ZERO) + enemy.global_position
		if enemy.ranged or enemy.is_in_group(&"champions") or enemy.get_meta(&"frozen", false):
			continue
		var offset := enemy.global_position - origin
		var distance := offset.length_squared()
		if distance > 265.0 * 265.0:
			continue
		var sector := attack_sector(offset)
		var leader := front_enemy(sector)
		if leader == null or distance < leader.global_position.distance_squared_to(origin):
			front[sector] = enemy.get_instance_id()


func front_enemy(sector: int) -> Node2D:
	var enemy := instance_from_id(front[sector]) as Node2D
	return enemy if enemy != null and not enemy.is_queued_for_deletion() else null


func cell_at(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL_SIZE).floor())


func attack_sector(offset: Vector2) -> int:
	return posmod(roundi(offset.angle() / ATTACK_WIDTH), ATTACK_DIRECTIONS)


func melee_goal(enemy: Node2D, bias: float) -> Vector2:
	var origin := player.global_position
	var offset := enemy.global_position - origin
	var distance := offset.length()
	var sector := attack_sector(offset)
	if distance > 265.0:
		return origin - offset.normalized().orthogonal() * bias * 100.0 * smoothstep(265.0, 420.0, distance)
	var leader := front_enemy(sector)
	if distance < 30.0 or leader == null or leader == enemy:
		return origin

	# Take the nearest open approach; when all approaches are occupied, orbit behind the front.
	var direction := 1 if bias >= 0.0 else -1
	for step in [1, -1, 2, -2]:
		var flank := posmod(sector + step * direction, ATTACK_DIRECTIONS)
		if front_enemy(flank) == null:
			var reach := clampf(distance + 6.0, 108.0, 162.0)
			return origin + Vector2.from_angle(flank * ATTACK_WIDTH) * reach
	var ring := 128.0 + (enemy.get_instance_id() % 4) * 12.0
	return origin + Vector2.from_angle(offset.angle() + direction * ATTACK_WIDTH * 0.35) * ring


func nearby_archers(origin: Vector2) -> Array[Node2D]:
	var result: Array[Node2D] = []
	var center := cell_at(origin)
	for y in range(-2, 3):
		for x in range(-2, 3):
			for id: int in cells.get(center + Vector2i(x, y), []):
				var target := instance_from_id(id) as Node2D
				if target != null and target.is_in_group(&"spectral_archers") and target.is_in_group(&"enemies"):
					result.append(target)
	return result


func separation(enemy: Node2D, radius: float) -> Vector2:
	if dense:
		return dense_separation(enemy, radius)
	var result := Vector2.ZERO
	var cell := cell_at(enemy.global_position)
	for x in range(-1, 2):
		for y in range(-1, 2):
			for neighbor_id: int in cells.get(cell + Vector2i(x, y), []):
				var neighbor := instance_from_id(neighbor_id) as Node2D
				if neighbor == null or neighbor == enemy or neighbor.is_queued_for_deletion():
					continue
				var offset := enemy.global_position - neighbor.global_position
				var distance := offset.length()
				if distance >= radius:
					continue
				if distance < 0.1:
					var angle := float((enemy.get_instance_id() + neighbor.get_instance_id()) % 360)
					offset = Vector2.from_angle(deg_to_rad(angle)) * (1.0 if enemy.get_instance_id() > neighbor.get_instance_id() else -1.0)
				var weight := 1.0 - distance / radius
				result += offset.normalized() * weight * weight
	return result.limit_length()


func dense_separation(enemy: Node2D, radius: float) -> Vector2:
	var position := enemy.global_position
	var cell := cell_at(position)
	var result := Vector2.ZERO
	for x in range(-1, 2):
		for y in range(-1, 2):
			var key := cell + Vector2i(x, y)
			if not cell_sums.has(key):
				continue
			var own := key == cell
			var count: int = cells[key].size() - int(own)
			if count <= 0:
				continue
			var center: Vector2 = (cell_sums[key] - (position if own else Vector2.ZERO)) / count
			var delta := position - center
			var distance := delta.length()
			if distance > radius * 1.20:
				continue
			if distance < 1.0:
				delta = Vector2.from_angle(deg_to_rad(float(enemy.get_instance_id() % 360)))
			var weight := 1.0 - minf(1.0, distance / (radius * 1.20))
			result += delta.normalized() * weight * weight * minf(2.0, sqrt(count))
	return result.limit_length()
