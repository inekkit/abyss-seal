extends Node2D

const LIFETIME := 1.15
const GREEN := Color("#65FDB1")
const MINT := Color("#D3FFE7")

var amount := 0.0
var elapsed := 0.0
var caption := ""
var direction_offset := 0.0


static func spawn(player: Node2D, health_restored: float) -> void:
	var effect := new()
	effect.amount = health_restored
	effect.z_index = 15
	effect.top_level = true
	player.get_parent().add_child(effect)
	effect.global_position = player.global_position


func _ready() -> void:
	direction_offset = fposmod(get_instance_id() * 0.618, TAU)
	var restored := String.num(amount, 2)
	if restored.contains("."):
		restored = restored.rstrip("0").trim_suffix(".")
	caption = "+%s HP" % restored.replace(".", ",")
	if amount < 0.005:
		caption = "+<0,01 HP"


func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= LIFETIME:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var phase := elapsed / LIFETIME
	var alpha := 1.0 - smoothstep(0.22, 1.0, phase)
	var crosses := 10 if amount >= 15.0 else 6
	for index in range(crosses):
		var angle := direction_offset + index * TAU / crosses
		var drift := Vector2.from_angle(angle) * (12.0 + phase * (28.0 + (index % 3) * 7.0))
		var point := Vector2(0, -23.0 - phase * 24.0) + drift * Vector2(1.0, 0.55)
		var arm := (2.2 + float(index % 3) * 0.8) * (1.0 - phase * 0.38)
		var twinkle := 0.68 + 0.32 * sin(phase * 7.0 + index)
		draw_circle(point, arm * 1.7, Color(GREEN, 0.16 * alpha * twinkle), true, -1.0, true)
		draw_line(point - Vector2(arm, 0), point + Vector2(arm, 0), Color(GREEN, alpha * twinkle), 1.7, true)
		draw_line(point - Vector2(0, arm), point + Vector2(0, arm), Color(MINT, alpha * twinkle), 1.7, true)

	var font := ThemeDB.fallback_font
	var size := 23 if amount >= 15.0 else 19
	var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x
	var baseline := Vector2(-width * 0.5, -60.0 - 42.0 * phase)
	draw_string_outline(font, baseline, caption, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, 9, Color(GREEN, alpha * 0.30))
	draw_string_outline(font, baseline, caption, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, 4, Color("#09261C", alpha))
	draw_string(font, baseline, caption, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, Color(MINT.lerp(GREEN, 0.37), alpha))
