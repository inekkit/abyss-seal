extends Node2D

const Art = preload("res://scripts/enemies/boss_attack_art.gd")
var travel := Vector2.ZERO
var age := 0.0
var rich_effects := true


func _ready() -> void:
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rich_effects = Art.high_detail(self)


func _process(delta: float) -> void:
	age += delta
	if age >= 0.36:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var fade := (1.0 - smoothstep(0.08, 0.36, age)) * (1.0 if rich_effects else 0.56)
	var span := clampi(ceili(travel.length() / 75.0), 2, 7 if rich_effects else 4)
	for index in range(span):
		var ratio := index / float(span - 1)
		Art.stamp(self, true, 12, travel * ratio - Vector2(0, 23), 89.0, travel.angle(), fade * (0.40 + ratio * 0.35))
	Art.stamp(self, true, 13, travel - Vector2(0, 28), 90.0, age * 4.0, fade * 0.69)

