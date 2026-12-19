extends Node2D

const LIGHT := Color("#A7FFD9")
const RADIUS := 88.0
const SLOW_RADIUS := 119.0
const HEAL_RATE := 0.16

var charge := 0.0
var heal_rate := HEAL_RATE
var age := 0.0


func _ready() -> void:
	z_index = -2
	add_to_group(&"moonwells")


static func slow_at(actor: Node2D) -> float:
	var well := actor.get_tree().get_first_node_in_group(&"moonwells") as Node2D
	if well == null or well.is_queued_for_deletion():
		return 1.0
	if well.global_position.distance_squared_to(actor.global_position) <= SLOW_RADIUS * SLOW_RADIUS:
		return 0.78 if actor.is_in_group(&"bosses") else 0.46
	return 1.0


func _process(delta: float) -> void:
	age += delta
	queue_redraw()


# Каменная чаша и месяц рисуются в сетке 2 × 2, за персонажами.
func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(age * 2.6)
	var ice := Color("#9facff")
	draw_circle(Vector2.ZERO, SLOW_RADIUS, Color("#4556ae35"))
	for i in 12:
		var a := i * TAU / 12.0 + age * 0.085
		draw_arc(Vector2.ZERO, SLOW_RADIUS, a + 0.045, a + 0.48, 12, Color(ice, 0.76), 2.0)
		draw_arc(Vector2.ZERO, SLOW_RADIUS - 5, a + 0.14, a + 0.38, 9, Color(ice, 0.44), 1.5)
		_star(Vector2.from_angle(a) * SLOW_RADIUS, 3 if i % 3 else 6, ice)
	draw_circle(Vector2.ZERO, RADIUS, Color("#0d676a60"))
	for i in 5:
		draw_arc(Vector2.ZERO, RADIUS - i * 2, 0, TAU, 96, Color(LIGHT, (0.6 + charge * 0.4) / (1 + i * 2)), 2)
	for i in 3:
		var t := fmod(age * 0.44 + i / 3.0, 1.0)
		draw_arc(Vector2.ZERO, 34 + t * 52, 0, TAU, 80, Color(LIGHT, (1.0 - t) * (0.28 + charge * 0.38)), 1.5)
	var pool := Vector2(0, 3)
	draw_set_transform(pool, 0, Vector2(1, 0.55))
	draw_circle(Vector2(0, 19), 54, Color("#101027a0"))
	for tier in [14, 8, 0]:
		draw_circle(Vector2(0, tier), 48, Color("#181933"))
		for i in 16:
			var a := (i + (0.5 if tier == 8 else 0.0)) * TAU / 16
			var stone := Color("#464772") if tier else Color("#8184ae")
			if i % 3 == 0:
				stone = stone.lightened(0.17)
			draw_arc(Vector2(0, tier), 42, a, a + 0.35, 5, stone, 10)
			draw_arc(Vector2(0, tier), 46, a, a + 0.35, 5, Color("#b6c8ef") if tier == 0 else Color("#626592"), 2)
	draw_circle(Vector2.ZERO, 37, Color("#102441"))
	for i in 7:
		draw_circle(Vector2.ZERO, 34 - 4 * i, Color("#125679").lerp(Color("#88ffe6"), i / 6.0))
	for i in 3:
		var a := age * 1.5 + i * TAU / 3
		draw_arc(Vector2.ZERO, 28 + sin(age * 3 + i) * 3, a, a + 1.35, 18, LIGHT, 2)
	draw_set_transform(Vector2.ZERO)
	for i in 7:
		var x := (i - 3) * 5
		draw_line(Vector2(x, -6), Vector2(x, -35 - pulse * 8), Color(LIGHT, 0.11 + 0.03 * (3 - absf(i - 3))), 4)
	var moon := Vector2(0, -42 + roundf(3 * sin(age * 2)))
	for i in 6:
		draw_circle(moon, 33 - i * 4, Color(LIGHT, 0.045 + charge * 0.02))
	for y in range(-10, 11):
		for x in range(-10, 11):
			var p := Vector2(x, y)
			if p.length_squared() <= 100 and p.distance_squared_to(Vector2(4, -3)) > 75:
				var tint := Color("#faffed") if p.length_squared() > 77 else Color("#60e5cf").lerp(LIGHT, (10 - y) / 20.0)
				draw_rect(Rect2(moon + p * 2, Vector2(2, 2)), tint)
	_star(moon + Vector2(9, -5), 6 + pulse * 3, Color("#ffedac"))
	for i in 20:
		var t := fmod(age * 0.39 + i * 0.37, 1.0)
		var point := Vector2.from_angle(i * 2.4 + age * 0.16) * (50 + i % 4 * 10)
		point.y -= t * 21
		_star(point, 1 + sin(t * PI) * (4 if i % 3 == 0 else 1), Color(LIGHT, sin(t * PI)))


func _star(at: Vector2, size: float, color: Color) -> void:
	var p := at.round()
	draw_rect(Rect2(p - Vector2(1, size), Vector2(2, size * 2)), color)
	draw_rect(Rect2(p - Vector2(size, 1), Vector2(size * 2, 2)), color)
	if size > 4:
		draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), Color.WHITE)
