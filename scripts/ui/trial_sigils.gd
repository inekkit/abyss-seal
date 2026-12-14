extends Control

var results: Array[bool] = []
var progress: Array[float] = []
var boss_ready := false
var boss_progress := 0.0


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 36.0
	set_process(false)
	resized.connect(queue_redraw)


func update_state(next_results: Array[bool], ready: bool) -> void:
	if results == next_results and boss_ready == ready:
		return
	if next_results.size() < results.size():
		progress.clear()
	progress.resize(next_results.size())
	results = next_results.duplicate()
	boss_ready = ready
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	var animating := false
	for index in range(progress.size()):
		progress[index] = move_toward(progress[index], 1.0, delta * 3.1)
		animating = animating or progress[index] < 1.0
	boss_progress = move_toward(boss_progress, float(boss_ready), delta * 3.1)
	set_process(animating or not is_equal_approx(boss_progress, float(boss_ready)))
	queue_redraw()


func _draw() -> void:
	var step := minf((size.x - 40.0) / 4.0, 53.0)
	var mid := Vector2(size.x * 0.5, size.y * 0.5)
	draw_line(mid - Vector2(step * 2.0, 0), mid + Vector2(step * 2.0, 0), Color("#59466E"), 1.0, true)
	for index in range(5):
		var center := mid + Vector2((index - 2.0) * step, 0)
		var radius := 13.0 if index < 4 else 15.0
		var value := boss_progress if index == 4 else (progress[index] if index < progress.size() else 0.0)
		var icon := Color("#FFD3A4") if index == 4 else Color("#E6BEFF")
		if index < results.size() and not results[index]:
			icon = Color("#FF8796")
		draw_circle(center, radius, Color("#1B1529"), true, -1.0, true)
		draw_circle(center, radius * sqrt(value), Color(icon, 0.40), true, -1.0, true)
		draw_arc(center, radius, 0.0, TAU, 36, Color("#766193").lerp(icon, value), 1.6, true)
		if index == 4:
			var diamond := PackedVector2Array([center + Vector2(0, -8), center + Vector2(7, 0),
				center + Vector2(0, 8), center + Vector2(-7, 0), center + Vector2(0, -8)])
			draw_polyline(diamond, Color(icon, lerpf(0.35, 1.0, value)), 1.8, true)
		elif value > 0.0:
			if results[index]:
				draw_polyline(PackedVector2Array([center + Vector2(-5, 0), center + Vector2(-1, 4),
					center + Vector2(6, -5)]), Color(icon, value), 2.2, true)
			else:
				draw_line(center + Vector2(-4, -4), center + Vector2(4, 4), Color(icon, value), 2.1, true)
				draw_line(center + Vector2(-4, 4), center + Vector2(4, -4), Color(icon, value), 2.1, true)
