extends Control

const COLORS := [Color("#FF9D77"), Color("#85DFFF"), Color("#D6A3FF")]
const SIGILS = preload("res://art/ui/seal/trial-sigils-chest.png")

var targets: Array[Dictionary] = []


func track(mages: Array[Node]) -> void:
	targets.clear()
	var viewport_rect := Rect2(Vector2.ZERO, get_viewport_rect().size)
	var view_size := viewport_rect.size
	var inset_top := minf(176.0, view_size.y * 0.25)
	var inset_bottom := minf(129.0, view_size.y * 0.18)
	var edge := Rect2(40.0, inset_top, maxf(1.0, view_size.x - 80.0), maxf(1.0, view_size.y - inset_top - inset_bottom))
	for mage: Node2D in mages:
		if mage.is_queued_for_deletion():
			continue
		var screen := mage.get_global_transform_with_canvas().origin
		if viewport_rect.has_point(screen):
			continue
		var origin := edge.get_center()
		var direction := screen - origin
		var extent := edge.size * 0.5
		var ratio_x := extent.x / maxf(absf(direction.x), 0.001)
		var ratio_y := extent.y / maxf(absf(direction.y), 0.001)
		var point := origin + direction * minf(ratio_x, ratio_y)
		var vertical_edge := ratio_x <= ratio_y
		point = spread_marker(point, vertical_edge, edge)
		targets.append({"point": point, "direction": point.direction_to(screen), "school": mage.get("school")})
	queue_redraw()


func spread_marker(point: Vector2, vertical_edge: bool, edge: Rect2) -> Vector2:
	var axis := Vector2.DOWN if vertical_edge else Vector2.RIGHT
	for shift in [0.0, 49.0, -49.0, 98.0, -98.0, 147.0, -147.0]:
		var candidate: Vector2 = (point + axis * float(shift)).clamp(edge.position, edge.end)
		var overlaps := false
		for target in targets:
			var other: Vector2 = target["point"]
			if candidate.distance_squared_to(other) < 42.0 * 42.0:
				overlaps = true
				break
		if not overlaps:
			return candidate
	return point


func _draw() -> void:
	var cell := SIGILS.get_size() * 0.5
	for target in targets:
		var point: Vector2 = target["point"]
		var direction: Vector2 = target["direction"]
		var school := clampi(target["school"], 0, COLORS.size() - 1)
		var tint: Color = COLORS[school]
		point = point.round()
		draw_rect(Rect2(point - Vector2(18, 18), Vector2(36, 36)), Color("#171023", 0.89))
		draw_rect(Rect2(point - Vector2(18, 18), Vector2(36, 36)), tint, false, 2)
		for corner in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
			draw_rect(Rect2(point + corner * 16 - Vector2(2, 2), Vector2(4, 4)), tint.lightened(0.46))
		var lean := direction.orthogonal() * 6.0
		var base := point + direction * 14.0
		draw_colored_polygon(PackedVector2Array([base + lean, point + direction * 26.0, base - lean]), tint)
		var index := school + 1
		var region := Rect2(Vector2(index % 2, floori(index * 0.5)) * cell, cell)
		draw_texture_rect_region(SIGILS, Rect2(point - Vector2(17, 17), Vector2(34, 34)), region)
