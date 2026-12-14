extends CenterContainer

signal closed

const SealFrame = preload("res://scripts/ui/seal_frame.gd")


func _ready() -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 460
	add_child(panel)
	SealFrame.border(panel, SealFrame.VIOLET)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 17)
	panel.add_child(content)
	var title := Label.new()
	title.text = "Печать Бездны"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", SealFrame.TITLE_FONT)
	title.add_theme_font_size_override("font_size", 32)
	content.add_child(title)
	var description := Label.new()
	description.text = "Выживай на арене, закрывай разломы и побеждай боссов. Собирай сферы опыта и комбинируй улучшения, чтобы менять стиль игры от забега к забегу."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description)
	var credits := Label.new()
	credits.text = "Разработка · inekki\nКоманда · tarelka\nДвижок · Godot\nВерсия · %s" % ProjectSettings.get_setting("application/config/version")
	content.add_child(credits)
	var thanks := Label.new()
	thanks.text = "Отдельная благодарность: Marinsky, Fujurue и Gephivo за помощь в тестировании"
	thanks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	thanks.add_theme_color_override("font_color", Color("#DAC4ED"))
	content.add_child(thanks)
	var back := Button.new()
	back.text = "Назад"
	back.custom_minimum_size.y = 42
	content.add_child(back)
	SealFrame.dress(back, SealFrame.VIOLET, true, true)
	back.pressed.connect(close)
	back.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		ArcaneAudio.play_ui(&"ui_back", 2)
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	hide()
	closed.emit()
	queue_free()
