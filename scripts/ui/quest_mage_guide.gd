extends Control

const COLORS := [Color("#FF9D77"), Color("#85DFFF"), Color("#D6A3FF")]
const SIGILS = preload("res://art/ui/seal/trial-sigils-chest.png")

var targets: Array[Dictionary] = []


const Icons = preload("res://scripts/ui/seal_icons.gd")
const EventArt = preload("res://scripts/ui/event_art.gd")
const Kind = preload("res://scripts/arena_event_director.gd").Kind
var refresh_left := 0.0


func update_targets(game: RunController, delta: float) -> void:
	refresh_left -= delta
	if refresh_left > 0.0:
		return
	refresh_left = 1.0 / 30.0
	if game.player.is_dead:
		track([])
		return
	var mages: Array[Node] = []
	if game.quest_active and game.current_quest_index == 2:
		mages = game.get_tree().get_nodes_in_group("quest_mobs")
	track(mages, game)


func track(mages: Array[Node], game: RunController = null) -> void:
	var had_targets := not targets.is_empty()
	targets.clear()
	var viewport_rect := Rect2(Vector2.ZERO, get_viewport_rect().size)
	var view_size := viewport_rect.size
	var inset_top := minf(176.0, view_size.y * 0.25)
	var inset_bottom := minf(129.0, view_size.y * 0.18)
	var edge := Rect2(40.0, inset_top, maxf(1.0, view_size.x - 80.0), maxf(1.0, view_size.y - inset_top - inset_bottom))
	for mage: Node2D in mages:
		mark(mage, edge, int(mage.get("school")))
	if game != null:
		if game.quest_active:
			mark(game.rift_object, edge, -1, Icons.reward("range"))
			for stone in game.magic_stones:
				mark(stone, edge, -1, Icons.menu("diamond"))
		mark(game.build_chest, edge, -1, Icons.metric("chest"))
		mark(game.moonwell, edge, -1, EventArt.icon(Kind.MOONWELL))
		mark(game.experience_magnet, edge, -1, Icons.reward("magnet"))
		for site in game.event_runtime.sites:
			if is_instance_valid(site) and site.kind in [Kind.ALTAR, Kind.CACHE, Kind.CURSED_CACHE, Kind.POWER_SOURCE]:
				mark(site, edge, -1, EventArt.icon(site.kind))
	if had_targets or not targets.is_empty():
		queue_redraw()


func mark(node, edge: Rect2, school: int, icon: Texture2D = null) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion() or not node.is_visible_in_tree():
		return
	var screen: Vector2 = node.get_global_transform_with_canvas().origin
	if get_viewport_rect().has_point(screen):
		return
	var origin := edge.get_center()
	var direction := screen - origin
	var extent := edge.size * 0.5
	var ratio_x := extent.x / maxf(absf(direction.x), 0.001)
	var ratio_y := extent.y / maxf(absf(direction.y), 0.001)
	var point := spread_marker(origin + direction * minf(ratio_x, ratio_y), ratio_x <= ratio_y, edge)
	if point.is_finite():
		targets.append({"point": point, "direction": point.direction_to(screen), "school": school, "icon": icon})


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
	return Vector2.INF


func _draw() -> void:
	var cell := SIGILS.get_size() * 0.5
	for target in targets:
		var point: Vector2 = target["point"]
		var direction: Vector2 = target["direction"]
		var school := clampi(target["school"], 0, COLORS.size() - 1)
		var tint: Color = COLORS[school] if target.icon == null else Color("#F7D086")
		point = point.round()
		draw_rect(Rect2(point - Vector2(18, 18), Vector2(36, 36)), Color("#171023", 0.89))
		draw_rect(Rect2(point - Vector2(18, 18), Vector2(36, 36)), tint, false, 2)
		for corner in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
			draw_rect(Rect2(point + corner * 16 - Vector2(2, 2), Vector2(4, 4)), tint.lightened(0.46))
		var lean := direction.orthogonal() * 6.0
		var base := point + direction * 14.0
		draw_colored_polygon(PackedVector2Array([base + lean, point + direction * 26.0, base - lean]), tint)
		if target.icon != null:
			draw_texture_rect(target.icon, Rect2(point - Vector2(14, 14), Vector2(28, 28)), false)
			continue
		var index := school + 1
		var region := Rect2(Vector2(index % 2, floori(index * 0.5)) * cell, cell)
		draw_texture_rect_region(SIGILS, Rect2(point - Vector2(17, 17), Vector2(34, 34)), region)
