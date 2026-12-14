extends Node2D

const PULSE_INTERVAL := 0.52
const PULSE_DURATION := 0.42
const PULSE_COUNT := 4
const GLOW := Color("#E884C2")
const EDGE := Color("#E7FFF2")

var caster: CharacterBody2D
var damage := 18.0
var reach := 175.0
var age := 0.0
var pulse := -1
var pulse_age := 0.0
var hit: Dictionary[int, bool] = {}


func _ready() -> void:
	z_index = 2
	process_physics_priority = 12


func _physics_process(delta: float) -> void:
	if not is_instance_valid(caster) or caster.is_dead:
		queue_free()
		return
	var next_pulse := floori(age / PULSE_INTERVAL)
	if next_pulse >= PULSE_COUNT:
		queue_free()
		return
	var previous_radius := 0.0
	if pulse != next_pulse:
		pulse = next_pulse
		global_position = caster.global_position
		hit.clear()
	else:
		previous_radius = wave_radius(pulse_age)
	pulse_age = age - pulse * PULSE_INTERVAL
	var radius := wave_radius(pulse_age)
	if pulse_age < PULSE_DURATION:
		for target: Node2D in get_tree().get_nodes_in_group("enemies"):
			var id := target.get_instance_id()
			if target.is_queued_for_deletion() or hit.has(id):
				continue
			var offset := target.global_position - global_position
			var distance := offset.length()
			if distance > radius + 14.0 or distance < previous_radius - 18.0:
				continue
			var enemy := target as CharacterBody2D
			if enemy != null and not enemy.is_in_group("bosses"):
				enemy.move_and_collide(offset.normalized() * 29.0)
			hit[id] = true
			target.call("take_damage", damage)
	age += delta
	queue_redraw()


func wave_radius(time: float) -> float:
	return reach * ease(clampf(time / PULSE_DURATION, 0.0, 1.0), 0.58)


func _draw() -> void:
	if pulse < 0 or pulse_age >= PULSE_DURATION:
		return
	var radius := wave_radius(pulse_age)
	var fade := 1.0 - smoothstep(0.21, PULSE_DURATION, pulse_age)
	var phase := pulse * TAU / 9.0 + pulse_age * 1.7
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 72, Color(GLOW, 0.28 * fade), 13.0, true)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 72, Color(EDGE, 0.30 * fade), 1.4, true)
	for index in range(6):
		var start := phase + TAU * index / 6.0
		draw_arc(Vector2.ZERO, radius, start, start + 0.65, 18, Color(EDGE, 0.84 * fade), 2.8, true)
		draw_arc(Vector2.ZERO, maxf(0.0, radius - 12.0), start + 0.15, start + 0.43, 10, Color(GLOW, fade), 3.5, true)
		var mote := Vector2.from_angle(start + 0.69) * radius
		draw_rect(Rect2(mote, Vector2(4.0, 3.0)), Color("#FFC6E5", fade))
