extends Node2D

const LIFETIME := 0.72

var text: String
var tint: Color
var elapsed := 0.0
var drift: float
var lifetime := LIFETIME
var font_size := 22


static func spawn(enemy: Node2D, damage: float, height: float, boss: bool = false, critical := false) -> void:
	if damage <= 0.0 or not enemy.is_inside_tree():
		return
	var settings := enemy.get_tree().root.get_node("GameSettings")
	if not settings.values.get("damage_markers", true):
		return
	var value := "%d!" % maxi(1, roundi(damage)) if critical else str(maxi(1, roundi(damage)))
	var ink := Color("#FF535C") if critical else (Color("#FFD18F") if boss else Color("#F9EEFF"))
	spawn_text(enemy, value, ink, Vector2(0.0, -height))


static func spawn_text(actor: Node2D, value: String, ink: Color, offset: Vector2, duration := LIFETIME, size := 22) -> void:
	if not actor.is_inside_tree():
		return
	var parent := actor.get_tree().current_scene as Node2D
	if parent == null:
		return
	var marker := new()
	marker.text = value
	marker.tint = ink
	marker.lifetime = duration
	marker.font_size = size
	marker.drift = sin(Time.get_ticks_msec() * 0.13 + actor.get_instance_id()) * 19.0
	marker.z_index = 14
	marker.position = parent.to_local(actor.global_position + offset)
	parent.add_child(marker)


func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= lifetime:
		queue_free()
		return
	position += Vector2(drift, -53.0 + elapsed * 33.0) * delta
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var size := font_size
	var alpha := 1.0 - smoothstep(lifetime * 0.32, lifetime, elapsed)
	var at := Vector2(-font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x * 0.5, 0.0)
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, 5, Color(0.08, 0.055, 0.13, alpha))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, Color(tint, alpha))

