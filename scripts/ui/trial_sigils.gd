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
	var step := floorf(minf((size.x - 40.0) / 4.0, 53.0))
	var mid := (size * 0.5).floor()
	draw_rect(Rect2(mid.x - 2*step, mid.y - 2, step*4, 4), Color("#17122A"))
	draw_rect(Rect2(mid.x - 2*step, mid.y - 1, step*4, 2), Color("#86699F"))
	for index in range(5):
		var center := mid + Vector2((index - 2) * step, 0)
		var value := boss_progress if index == 4 else (progress[index] if index < progress.size() else 0.0)
		var icon := Color("#FFD3A4") if index == 4 else Color("#E6BEFF")
		if index < results.size() and not results[index]:
			icon = Color("#FF8796")
		var rim := Color("#796096").lerp(icon, value)
		var half := 8 if index == 4 else 7
		for row in range(-half, half):
			var w := 2 * (half - maxi(row, -row-1))
			draw_rect(Rect2(center.x-w-2, center.y+2*row, 2*w+4, 2), Color("#0F0C1E"))
			draw_rect(Rect2(center.x-w, center.y+2*row, 2*w, 2), rim if row < 0 else rim.darkened(0.27))
			if w >= 6:
				draw_rect(Rect2(center.x-w+4, center.y+2*row, 2*w-8, 2), Color("#1C162B").lerp(icon, 0.28*value))
		if index == 4:
			draw_rect(Rect2(center - Vector2(2, 6), Vector2(4, 12)), rim)
			draw_rect(Rect2(center - Vector2(5, 2), Vector2(10, 4)), rim)
		elif value > 0.0:
			for i in range(-2, 3):
				var y := 1 - absf(i + 1) if results[index] else float(i)
				draw_rect(Rect2(center + Vector2(2*i-1, 2*y), Vector2(3, 3)), Color(icon, value))
				if not results[index]:
					draw_rect(Rect2(center + Vector2(2*i-1, -2*i), Vector2(3, 3)), Color(icon, value))
