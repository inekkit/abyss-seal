extends Node2D

const Effects = preload("res://scripts/enemies/abyss_effects.gd")
const FRACTURE_DELAY := 1.35
const PULSE_INTERVAL := 0.95

# У яда круглая область с периодическим уроном, у раскола один удар вдоль трещины.
var player: Node2D
var damage := 0.0
var fissure := false
var age := 0.0
var next_hit := 0.75
var spent := false
const HALF_LENGTH := 205.0
const WIDTH := 31.0
const RADIUS := 57.0


func _ready() -> void:
	z_index = -1
	if fissure:
		next_hit = FRACTURE_DELAY


func _physics_process(delta: float) -> void:
	age += delta
	if not is_instance_valid(player) or player.is_dead or age >= (1.85 if fissure else 4.65):
		queue_free()
		return
	if not spent and age >= next_hit:
		var point := to_local(player.global_position)
		if fissure:
			spent = true
			if absf(point.x) <= HALF_LENGTH and absf(point.y) <= WIDTH:
				player.take_damage(damage, false, "Раскол земли")
		else:
			next_hit += PULSE_INTERVAL
			if point.length_squared() <= RADIUS * RADIUS:
				player.take_damage(damage, false, "Яд слайма")
	queue_redraw()


func _draw() -> void:
	if fissure:
		_draw_fracture()
	else:
		_draw_poison()


func _draw_fracture() -> void:
	var t := clampf(age / FRACTURE_DELAY, 0.0, 1.0)
	var burst := maxf(0.0, age - FRACTURE_DELAY)
	var fade := 1.0 - smoothstep(0.15, 0.5, burst)
	var span := HALF_LENGTH * 2.0
	# Обе кромки показывают полный размер опасной полосы с первого кадра.
	if not spent:
		draw_rect(Rect2(-HALF_LENGTH, -WIDTH, span, 2 * WIDTH), Color("#EB3567", 0.12 + t * 0.1))
		for y in [-WIDTH, WIDTH]:
			var start := Vector2(-HALF_LENGTH, y)
			var end := Vector2(HALF_LENGTH, y)
			draw_line(start, end, Color("#FF6C91", 0.66), 1.2)
			draw_line(start, start.lerp(end, t * 0.5), Color("#FFCD99"), 2.0)
			draw_line(end, end.lerp(start, t * 0.5), Color("#FFCD99"), 2.0)
		var width := lerpf(56, 103, smoothstep(0.0, 1.0, t))
		Effects.lane(self, Effects.CRACK, Vector2.ZERO, Vector2(span, width), Color.WHITE)
	else:
		# В кадре выброса основание огня расположено на 58% высоты текстуры.
		var height := 93.0 + 48.0 * sin(burst * TAU)
		Effects.lane(self, Effects.ERUPTION, Vector2(0, -height * 0.08),
				Vector2(span, height), Color(1, 1, 1, fade))


func _draw_poison() -> void:
	var fade := smoothstep(0.0, 0.25, age) * (1.0 - smoothstep(4.0, 4.65, age))
	var phase := clampf(1.0 - (next_hit - age) / PULSE_INTERVAL, 0.0, 1.0)
	var cycle := phase * 4.0
	var frame := floori(cycle) % 4
	var mix := smoothstep(0.24, 1.0, fposmod(cycle, 1.0))
	# Поля атласа не входят в радиус. Волну отсчитываем до следующей порции урона.
	var size := Vector2(2.4, 2.55) * RADIUS * lerpf(0.52, 1.0, smoothstep(0.0, 0.42, age))
	Effects.stamp(self, Effects.POISON + frame, Vector2.ZERO, size, fade * (1.0 - mix))
	Effects.stamp(self, Effects.POISON + (frame + 1) % 4, Vector2.ZERO, size, fade * mix)
	draw_arc(Vector2.ZERO, RADIUS, 0, TAU, 48, Color("#CDF37C", fade * 0.58), 1.2, true)
	if next_hit >= 4.65:
		return
	var wave := RADIUS * lerpf(0.55, 1.0, phase)
	draw_arc(Vector2.ZERO, wave, 0, TAU, 48, Color("#E7FF81", fade * phase * 0.81), 1.7, true)
