extends Node2D

const BuildFeedback = preload("res://scripts/ui/build_feedback.gd")
const BuildArt = preload("res://scripts/ui/build_art.gd")
const RADIUS := 90.0
var player: Node2D
var damage := 18.0
var elapsed := 0.0
var detonated := false


func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= 0.85 and not detonated:
		detonated = true
		BuildFeedback.play(self, "elite")
		if is_instance_valid(player) and player.global_position.distance_squared_to(global_position) <= RADIUS ** 2:
			player.take_damage(damage, false, "Взрыв чемпиона")
	if elapsed >= 1.15:
		queue_free()
	queue_redraw()


func _draw() -> void:
	if not detonated:
		draw_circle(Vector2.ZERO, RADIUS, Color(0.8, 0.13, 0.09, 0.17), true, -1.0, true)
		draw_arc(Vector2.ZERO, RADIUS, -PI / 2, -PI / 2 + TAU * elapsed / 0.85, 48, Color("#FFA081"), 3.0, true)
	else:
		draw_texture_rect(BuildArt.icon("explosive"), Rect2(Vector2(-90, -90), Vector2(180, 180)), false, Color(1, 1, 1, 1.0 - (elapsed - 0.85) / 0.30))

