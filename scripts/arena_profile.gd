extends Node

const SAMPLE_SECONDS := 6.0
var frame_ms := PackedFloat64Array()
var elapsed := 0.0
var ready_to_measure := false
var previous_time := 0
var sums: Dictionary = {}
var actors: Array[Node2D] = []
var game: Node2D
var count := 0
var nav_start := Vector2i.ZERO

const METRICS := {
	"physics_ms": Performance.TIME_PHYSICS_PROCESS, "process_ms": Performance.TIME_PROCESS,
	"nodes": Performance.OBJECT_NODE_COUNT, "objects": Performance.OBJECT_COUNT,
	"draws": Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME, "video_bytes": Performance.RENDER_VIDEO_MEM_USED,
	"active_physics": Performance.PHYSICS_2D_ACTIVE_OBJECTS, "memory_bytes": Performance.MEMORY_STATIC,
}


func begin(host: Node2D, amount: int) -> void:
	game = host
	count = amount
	var rng := RandomNumberGenerator.new()
	rng.seed = 51290
	var old_guard: float = game.player.invulnerability_timer
	game.player.invulnerability_timer = 30.0
	for index in range(count):
		if game.player.is_dead or game.run_results_open:
			break
		var point := Vector2.INF
		for _attempt in range(16):
			var candidate := Vector2(rng.randf_range(-1080, 1080), rng.randf_range(-655, 655))
			if game.arena.enemy_clear(candidate, 25.0) and candidate.distance_squared_to(game.player.global_position) >= 210.0 ** 2:
				point = candidate
				break
		if point.is_finite():
			var enemy: Node2D = game.spawn_regular_enemy(point, index % 7 == 0, true)
			enemy.add_to_group("arena_test_effects")
			actors.append(enemy)
		if index % 18 == 0:
			await get_tree().process_frame
	await get_tree().create_timer(1.0, false).timeout
	nav_start = Vector2i(game.arena.routes.path_queries, game.arena.routes.path_time_usec)
	previous_time = Time.get_ticks_usec()
	ready_to_measure = true
	await get_tree().create_timer(SAMPLE_SECONDS, false).timeout
	ready_to_measure = false
	var result := report()
	result["astar_queries"] = game.arena.routes.path_queries - nav_start.x
	result["astar_total_ms"] = (game.arena.routes.path_time_usec - nav_start.y) / 1000.0
	print("ARENA_PROFILE ", JSON.stringify(result))
	if is_instance_valid(game.test_status):
		game.test_status.text = "%d врагов · %.0f FPS · 1%% low %.1f" % [actors.size(), result.mean_fps, result.low_1pct_fps]
	for actor in actors:
		if is_instance_valid(actor):
			actor.queue_free()
	game.player.invulnerability_timer = minf(game.player.invulnerability_timer, old_guard)
	queue_free()


func _process(_delta: float) -> void:
	if not ready_to_measure:
		return
	var now := Time.get_ticks_usec()
	if now <= previous_time:
		return
	frame_ms.append((now - previous_time) / 1000.0)
	previous_time = now
	for key in METRICS:
		var value := Performance.get_monitor(METRICS[key])
		if key.ends_with("_ms"):
			value *= 1000.0
		sums[key] = sums.get(key, 0.0) + value
	var memory := OS.get_memory_info()
	sums["resident_bytes"] = sums.get("resident_bytes", 0.0) + float(memory.get("resident", -1))


func report() -> Dictionary:
	var samples := frame_ms.duplicate()
	samples.sort()
	var total := 0.0
	var slow := 0.0
	var tail := maxi(1, ceili(samples.size() * 0.01))
	for index in range(samples.size()):
		total += samples[index]
		if index >= samples.size() - tail:
			slow += samples[index]
	var result := {"requested": count, "spawned": actors.size(), "frames": samples.size(),
		"mean_fps": samples.size() * 1000.0 / maxf(total, 0.001), "minimum_fps": 1000.0 / maxf(0.001, samples[-1]) if not samples.is_empty() else 0.0,
		"low_1pct_fps": tail * 1000.0 / maxf(slow, 0.001), "mean_frame_ms": total / maxi(1, samples.size())}
	for key in sums:
		result[key] = sums[key] / maxi(1, samples.size())
	return result

