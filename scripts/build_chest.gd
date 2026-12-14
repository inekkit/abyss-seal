extends Node2D

const OPEN_RANGE := 75.0
const ART = preload("res://art/ui/seal/trial-sigils-chest.png")

var prompt: Label


func _ready() -> void:
	z_index = 1
	texture_filter = TEXTURE_FILTER_NEAREST
	prompt = Label.new()
	GameSettings.input_device_changed.connect(refresh_prompt)
	refresh_prompt()
	prompt.position = Vector2(-84, -70)
	prompt.size.x = 168
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_color_override("font_color", Color("#FFE7AF"))
	prompt.add_theme_color_override("font_outline_color", Color("#1B142A"))
	prompt.add_theme_constant_override("outline_size", 7)
	prompt.hide()
	add_child(prompt)


func refresh_prompt() -> void:
	prompt.text = "%s · Открыть" % GameSettings.chest_button_hint()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 34, Color(0.85, 0.59, 0.24, 0.13), true, -1.0, true)
	draw_arc(Vector2.ZERO, 30, 0, TAU, 40, Color("#A87946"), 1.3, true)
	draw_texture_rect_region(ART, Rect2(-47, -67, 94, 94), Rect2(Vector2.ZERO, ART.get_size() * 0.5))
