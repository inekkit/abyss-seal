extends Node

var reticle: ImageTexture
var installed := false
var idle_reticle := TextureRect.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bitmap := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	var marks := [
		Rect2i(15, 4, 2, 7), Rect2i(15, 21, 2, 7),
		Rect2i(4, 15, 7, 2), Rect2i(21, 15, 7, 2),
		Rect2i(15, 15, 2, 2),
	]
	for mark in marks:
		bitmap.fill_rect(mark.grow(1), Color("#160F24"))
		bitmap.fill_rect(mark, Color("#F0C8FF"))
	reticle = ImageTexture.create_from_image(bitmap)
	var overlay := CanvasLayer.new()
	overlay.layer = 11
	add_child(overlay)
	overlay.add_child(idle_reticle)
	idle_reticle.texture = reticle
	idle_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	idle_reticle.hide()


func _process(_delta: float) -> void:
	var active := not get_tree().paused and GameSettings.current_aim_mode() == GameSettings.AimMode.MOUSE_AUTO
	idle_reticle.visible = active and Input.mouse_mode == Input.MOUSE_MODE_HIDDEN
	if idle_reticle.visible:
		idle_reticle.position = get_viewport().get_mouse_position() - Vector2(16, 16)
	if active != installed:
		installed = active
		Input.set_custom_mouse_cursor(reticle if active else null, Input.CURSOR_ARROW, Vector2(16, 16) if active else Vector2.ZERO)


func _exit_tree() -> void:
	if installed:
		Input.set_custom_mouse_cursor(null)
