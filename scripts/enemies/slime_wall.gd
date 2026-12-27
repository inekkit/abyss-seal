extends Node2D

signal passed_cleanly

const SLIMES := [
	preload("res://resources/twilight_slime_blue_frames.tres"),
	preload("res://resources/twilight_slime_green_frames.tres"),
	preload("res://resources/twilight_slime_red_frames.tres"),
]
const ENTRY_WARNING := 1.35
const START_MARGIN := 30.0
const SPEED := 310.0
const CONTACT_DISTANCE := 27.0
const LANE_STEP := 48.0
const MIN_GAP_STEP := 6
const MAX_GAP_STEP := 8
const HIT_INTERVAL := 0.32

var target: Node2D
var boss: Node2D
var boss_owned := false
var half_size := Vector2(1500, 1000)
var direction := Vector2.ZERO
var across := Vector2.ZERO
var depth := 0.0
var half_span := 0.0
var lanes: Array[float] = []
var gap_marks: Array[float] = []
var age := 0.0
var travel := 0.0
var start_distance := INF
var start_depth := 0.0
var hit_cooldown := 0.0
var hit_player := false


func _ready() -> void:
	z_index = 1
	boss_owned = is_instance_valid(boss)
	add_to_group("slime_walls")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if direction == Vector2.ZERO:
		direction = Vector2.from_angle(randf() * TAU)
	across = direction.orthogonal()
	depth = half_size.dot(direction.abs())
	start_depth = maxf(-depth - START_MARGIN, target.global_position.dot(direction) - start_distance)
	half_span = half_size.dot(across.abs())
	build_lanes()


func build_lanes() -> void:
	var count := ceili(2.0 * half_span / LANE_STEP) + 1
	var step := 2.0 * half_span / (count - 1)
	var near_player := roundi((target.global_position.dot(across) + half_span) / step)
	var first_gap := clampi(near_player + randi_range(-2, 2), 3, count - 5)
	var gaps: Array[int] = [first_gap]
	# От ближнего прохода идём в обе стороны. Между проходами остаётся 4–6 слаймов.
	for side: int in [-1, 1]:
		var gap := first_gap
		var limit := 3 if side < 0 else count - 5
		while absi(limit - gap) >= MIN_GAP_STEP:
			gap += side * randi_range(MIN_GAP_STEP, mini(MAX_GAP_STEP, absi(limit - gap)))
			gaps.append(gap)
	for gap: int in gaps:
		gap_marks.append(-half_span + (gap + 0.5) * step)
	for index in range(count):
		if not gaps.has(index) and not gaps.has(index - 1):
			lanes.append(-half_span + index * step)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or target.get("is_dead") or (boss_owned and (not is_instance_valid(boss) or boss.get("dying"))):
		queue_free()
		return
	var previous := travel
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	age += delta
	travel = maxf(0.0, age - ENTRY_WARNING) * SPEED
	if travel + start_depth > depth + START_MARGIN:
		if not hit_player:
			passed_cleanly.emit()
		queue_free()
		return
	if hit_cooldown <= 0.0 and age >= ENTRY_WARNING:
		var player_depth := target.global_position.dot(direction)
		var from := previous + start_depth
		var to := travel + start_depth
		if player_depth >= from - CONTACT_DISTANCE and player_depth <= to + CONTACT_DISTANCE:
			var lane_position := target.global_position.dot(across)
			for lane: float in lanes:
				var across_gap := lane_position - lane
				var depth_gap := player_depth - clampf(player_depth, from, to)
				if Vector2(across_gap, depth_gap).length_squared() <= CONTACT_DISTANCE * CONTACT_DISTANCE:
					hit_player = true
					hit_cooldown = HIT_INTERVAL
					target.call("take_slime_wall_hit")
					break
	queue_redraw()


func time_until_player() -> float:
	var distance := target.global_position.dot(direction) - start_depth - travel
	return maxf(0.0, ENTRY_WARNING - age) + distance / SPEED


func _draw() -> void:
	if lanes.is_empty() or not is_instance_valid(target):
		return
	var depth_position := travel + start_depth
	var warning := age < ENTRY_WARNING
	if warning:
		depth_position = clampf(target.global_position.dot(direction) - 155.0, -depth + 40.0, depth - 40.0)
	var front := direction * depth_position
	var gap_tint := Color("#A4FFD6")
	if warning:
		for lane: float in lanes:
			var center := front + across * lane
			var tip := center + direction * 15.0
			draw_polyline(PackedVector2Array([center + across * 8.0, tip, center - across * 8.0]), Color(0.84, 0.36, 0.48, 0.42 + 0.25 * sin(age * 8.0)), 2.4, true)
	else:
		var index := 0
		for lane: float in lanes:
			var point := front + across * lane
			var frames: SpriteFrames = SLIMES[index % SLIMES.size()]
			var frame := (int(age * 14.0) + index % 5) % frames.get_frame_count(&"run")
			var texture := frames.get_frame_texture(&"run", frame) as AtlasTexture
			draw_circle(point, 19.0, Color(0.26, 0.09, 0.24, 0.23), true, -1.0, true)
			var rect := Rect2(point + Vector2(-54, -94), Vector2(108, 108))
			if direction.x < 0.0:
				draw_set_transform(point, 0.0, Vector2(-1, 1))
				draw_texture_rect_region(texture.atlas, Rect2(-54, -94, 108, 108), texture.region)
				draw_set_transform(Vector2.ZERO)
			else:
				draw_texture_rect_region(texture.atlas, rect, texture.region)
			index += 1
	for lane: float in gap_marks:
		var center := front + across * lane
		for side: float in [-1.0, 1.0]:
			var edge := center + across * (28.0 * side)
			draw_line(edge - direction * 12.0, edge + direction * 12.0, Color(gap_tint, 0.76 if warning else 0.55), 2.0, true)
