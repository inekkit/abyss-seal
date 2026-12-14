extends Node2D

var target: Node2D
var warning_duration: float = 1.0
var strike_radius: float = 95.0
var damage: float = 25.0

var elapsed: float = 0.0
var has_struck: bool = false


func _process(delta: float) -> void:
	elapsed += delta

	if elapsed >= warning_duration and not has_struck:
		has_struck = true
		_strike()

	if elapsed >= warning_duration + 0.25:
		queue_free()

	queue_redraw()


func _strike() -> void:
	if not is_instance_valid(target):
		return

	if target.get("is_dead") == true:
		return

	var distance := global_position.distance_to(
		target.global_position
	)

	if distance <= strike_radius:
		target.call("take_damage", damage, false, "Метеорит")


func _draw() -> void:
	if not has_struck:
		# Красная предупреждающая зона.
		draw_circle(
			Vector2.ZERO,
			strike_radius,
			Color(1.0, 0.1, 0.1, 0.28)
		)

		draw_arc(
			Vector2.ZERO,
			strike_radius,
			0.0,
			TAU,
			48,
			Color(1.0, 0.25, 0.25, 0.95),
			5.0
		)
	else:
		# Короткая вспышка в момент удара.
		draw_circle(
			Vector2.ZERO,
			strike_radius,
			Color(1.0, 0.8, 0.2, 0.35)
		)
