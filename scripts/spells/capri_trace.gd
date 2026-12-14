extends Node2D

const Visual = preload("res://scripts/spells/capri_effect.gd")
const MARK_NAME := "CapriTrace"

var remaining := 5.0


static func get_mark(enemy: Node2D) -> Node2D:
	var mark := enemy.get_node_or_null(MARK_NAME)
	return mark if is_instance_valid(mark) and not mark.is_queued_for_deletion() else null


static func attach_to(enemy: Node2D, duration: float) -> void:
	var mark := enemy.get_node_or_null(MARK_NAME)
	if is_instance_valid(mark) and mark.is_queued_for_deletion():
		enemy.remove_child(mark)
		mark = null
	if mark == null:
		mark = new()
		mark.name = MARK_NAME
		enemy.add_child(mark)
	mark.remaining = duration


func _ready() -> void:
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	remaining -= delta
	if remaining <= 0.0 or not get_parent().is_in_group("enemies"):
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var tint := Color(1.0, 1.0, 1.0, clampf(remaining * 1.8, 0.0, 0.86))
	draw_texture_rect_region(Visual.ART, Rect2(-15, -44, 30, 30), Visual.region(1), tint)
