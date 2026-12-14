extends Control

signal closed

const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")

var reset_overlay: ColorRect
var aim: OptionButton
var hit_effects: OptionButton
var opened_during_run := false
var volume_sliders: Dictionary[String, HSlider] = {}

@onready var fullscreen: OptionButton = %Fullscreen
@onready var flashes: CheckButton = %ScreenFlashes
@onready var ultimate_cut_ins: CheckButton = %UltimateCutIns
@onready var damage_markers: CheckButton = %DamageMarkers
@onready var trial_panel: CheckButton = %TrialPanel
@onready var status: Label = %Status
@onready var reset_button: Button = %ResetProgress


func _ready() -> void:
	var current := get_tree().current_scene
	opened_during_run = current != null and current.is_in_group("game_manager")
	fullscreen.add_item("В окне")
	fullscreen.add_item("На весь экран")
	var aiming_label := Label.new()
	aiming_label.text = "Атака и прицеливание"
	aim = OptionButton.new()
	aim.name = "AimMode"
	aim.tooltip_text = "При игре с геймпадом действует автоматическое наведение."
	aim.add_item("Автоматически")
	aim.add_item("Мышь · выстрел по ЛКМ")
	aim.add_item("Мышь · автоматический выстрел")
	fullscreen.get_parent().add_child(aiming_label)
	fullscreen.get_parent().add_child(aim)
	hit_effects = OptionButton.new()
	hit_effects.name = "HitEffects"
	for option in ["Выключены", "Мягкие", "Полные"]:
		hit_effects.add_item(option)
	var hit_label := Label.new()
	hit_label.text = "Эффекты получения урона"
	fullscreen.get_parent().add_child(hit_label)
	fullscreen.get_parent().add_child(hit_effects)
	build_layout(aiming_label, hit_label)
	_show_values(GameSettings.values)
	style_switches()
	%Defaults.pressed.connect(_show_values.bind(GameSettings.DEFAULTS))
	%Apply.pressed.connect(_save)
	%Back.pressed.connect(_close)
	var actions := {%Defaults: "retry", %Apply: "ability", %Back: "back"}
	for button: Button in actions:
		button.icon = SealIcons.menu(actions[button])
		button.add_theme_constant_override("icon_max_width", 22)
		button.add_theme_font_size_override("font_size", 14)
		SealFrame.dress(button, Color("#DAB1FA") if button == %Apply else SealFrame.VIOLET, button == %Apply, true)
	for option in [fullscreen, aim, hit_effects]:
		style_option(option)
	reset_button.pressed.connect(_confirm_reset)
	reset_button.add_theme_font_size_override("font_size", 13)
	SealFrame.dress(reset_button, Color("#C98AA8"), false, true)
	fullscreen.grab_focus()


func build_layout(aiming_label: Label, hit_label: Label) -> void:
	var panel := $Scroll/Center/Panel as PanelContainer
	SealFrame.dialog(panel, Color("#D2A2EE"))
	panel.custom_minimum_size.x = 780.0
	var content := $Scroll/Center/Panel/Content as VBoxContainer
	content.add_theme_constant_override("separation", 12)
	SealFrame.ornament(content)
	content.move_child(content.get_child(-1), 1)
	var options := content.get_node("Options") as GridContainer
	var columns := HBoxContainer.new()
	columns.name = "SettingsSections"
	columns.add_theme_constant_override("separation", 14)
	content.add_child(columns)
	content.move_child(columns, options.get_index())

	var display := make_section(columns, "Экран", "overview", Color("#C69DF1"))
	move_row(display, options.get_node("FullscreenLabel"), fullscreen)
	move_row(display, hit_label, hit_effects, true)

	var play := make_section(columns, "Управление и эффекты", "ability", Color("#A4CFFF"))
	move_row(play, aiming_label, aim, true)
	move_row(play, options.get_node("ScreenFlashesLabel"), flashes)
	move_row(play, options.get_node("UltimateCutInsLabel"), ultimate_cut_ins)
	move_row(play, options.get_node("DamageMarkersLabel"), damage_markers)

	var mode := make_section(content, "Режим игры", "settings", Color("#C69DF1"))
	content.move_child(mode.get_parent(), options.get_index())
	mode.custom_minimum_size.y = 82.0
	move_row(mode, options.get_node("TrialPanelLabel"), trial_panel)
	if not opened_during_run:
		var tutorial := Button.new()
		tutorial.name = "ReplayTutorial"
		tutorial.text = "Повторить обучение"
		tutorial.custom_minimum_size = Vector2(230, 38)
		tutorial.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		mode.add_child(tutorial)
		SealFrame.dress(tutorial, Color("#BDA3E9"), false, true)
		tutorial.pressed.connect(GameSettings.start_tutorial)
	var sound := make_section(content, "Звук", "settings", Color("#C69DF1"))
	content.move_child(sound.get_parent(), options.get_index())
	var sliders := HBoxContainer.new()
	sliders.add_theme_constant_override("separation", 18)
	sound.add_child(sliders)
	for key in ["music_volume", "ui_volume", "sfx_volume"]:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sliders.add_child(column)
		var slider := HSlider.new()
		slider.min_value = 0
		slider.max_value = 100
		slider.step = 1
		slider.custom_minimum_size.y = 23
		volume_sliders[key] = slider
		var title: String = {"music_volume": "Музыка", "ui_volume": "Интерфейс", "sfx_volume": "Игровые эффекты"}[key]
		var label := Label.new()
		label.text = "%s · 0%%" % title
		column.add_child(label)
		slider.accessibility_name = title
		column.add_child(slider)
		slider.value_changed.connect(func(value: float) -> void: label.text = "%s · %d%%" % [title, value])
	options.hide()
	options.queue_free()

	var actions := content.get_node("Actions") as HBoxContainer
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 12)
	reset_button.visible = not opened_during_run
	reset_button.reparent(actions)
	actions.move_child(reset_button, 0)
	reset_button.custom_minimum_size = Vector2(166, 43)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actions.add_child(gap)
	actions.move_child(gap, 1)
	%Defaults.custom_minimum_size.x = 156.0
	%Apply.custom_minimum_size.x = 138.0
	%Back.custom_minimum_size.x = 103.0


func make_section(parent: Container, title: String, icon: String, accent: Color) -> VBoxContainer:
	var section := PanelContainer.new()
	section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("#1C142B", 0.94)
	surface.set_corner_radius_all(9)
	surface.set_border_width_all(1)
	surface.border_color = Color(accent, 0.33)
	surface.content_margin_left = 15.0
	surface.content_margin_right = 15.0
	surface.content_margin_top = 12.0
	surface.content_margin_bottom = 12.0
	section.add_theme_stylebox_override("panel", surface)
	parent.add_child(section)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	section.add_child(content)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 9)
	content.add_child(header)
	var mark := TextureRect.new()
	mark.texture = SealIcons.menu(icon)
	mark.custom_minimum_size = Vector2(21, 21)
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.modulate = accent
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(mark)
	var caption := Label.new()
	caption.text = title
	caption.add_theme_font_override("font", SealFrame.TITLE_FONT)
	caption.add_theme_font_size_override("font_size", 20)
	caption.add_theme_color_override("font_color", accent.lightened(0.18))
	header.add_child(caption)
	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1.0
	rule.color = Color(accent, 0.22)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(rule)
	return content


func move_row(parent: VBoxContainer, label: Label, field: BaseButton, stacked := false) -> void:
	var row: BoxContainer = VBoxContainer.new() if stacked else HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	if not stacked:
		row.custom_minimum_size.y = 35.0
	parent.add_child(row)
	label.reparent(row)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color("#EFE4F9"))
	field.reparent(row)
	field.accessibility_name = label.text
	field.custom_minimum_size = Vector2(170, 35) if field is OptionButton else Vector2(52, 35)


func style_option(option: OptionButton) -> void:
	for state in [&"normal", &"hover", &"pressed", &"focus"]:
		var surface := StyleBoxFlat.new()
		surface.bg_color = Color("#251938") if state == &"normal" else Color("#39264C")
		surface.set_corner_radius_all(6)
		surface.set_border_width_all(1)
		surface.border_color = Color("#795992") if state == &"normal" else Color("#D3A4F4")
		surface.content_margin_left = 10.0
		surface.content_margin_right = 10.0
		surface.content_margin_top = 5.0
		surface.content_margin_bottom = 5.0
		if state == &"focus":
			surface.draw_center = false
		option.add_theme_stylebox_override(state, surface)
	option.add_theme_font_size_override("font_size", 14)
	option.add_theme_color_override("font_color", Color("#F1E7FA"))
	GameSettings.use_navigation_focus_style(option)
	var popup := option.get_popup()
	var menu := StyleBoxFlat.new()
	menu.bg_color = Color("#231730")
	menu.border_color = Color("#8C66AB")
	menu.set_border_width_all(1)
	menu.set_corner_radius_all(7)
	menu.content_margin_left = 7.0
	menu.content_margin_right = 7.0
	menu.content_margin_top = 6.0
	menu.content_margin_bottom = 6.0
	popup.add_theme_stylebox_override("panel", menu)
	popup.add_theme_font_size_override("font_size", 14)


func style_switches() -> void:
	var empty := StyleBoxEmpty.new()
	var enabled_icon := make_switch_icon(true)
	var disabled_icon := make_switch_icon(false)
	for toggle in [flashes, ultimate_cut_ins, damage_markers, trial_panel]:
		toggle.add_theme_icon_override("checked", enabled_icon)
		toggle.add_theme_icon_override("unchecked", disabled_icon)
		for state in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled", &"focus"]:
			toggle.add_theme_stylebox_override(state, empty)
		GameSettings.watch_ui_highlight(toggle, func() -> void:
			toggle.self_modulate = Color("#DCB1FF") if GameSettings.ui_highlighted(toggle) else Color.WHITE
		)


func make_switch_icon(enabled: bool) -> ImageTexture:
	var image := Image.create_empty(44, 22, false, Image.FORMAT_RGBA8)
	var knob := Vector2(33.0 if enabled else 11.0, 11.0)
	var track_top := Color("#8C5FB6") if enabled else Color("#3B2B4C")
	var track_base := Color("#59357D") if enabled else Color("#21192E")
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var at := Vector2(x + 0.5, y + 0.5)
			var spine := Vector2(clampf(at.x, 11.0, 33.0), 11.0)
			var edge := at.distance_to(spine)
			var alpha := 1.0 - smoothstep(8.8, 10.0, edge)
			if alpha <= 0.0:
				continue
			var color := track_top.lerp(track_base, clampf((at.y - 2.0) / 18.0, 0.0, 1.0))
			color = color.lerp(track_top.lightened(0.26), smoothstep(7.5, 9.3, edge))
			var disk := 1.0 - smoothstep(5.9, 7.0, at.distance_to(knob))
			var highlight := Color("#F9E7FF") if enabled else Color("#AC98BD")
			color = color.lerp(highlight, disk)
			image.set_pixel(x, y, Color(color, alpha))
	return ImageTexture.create_from_image(image)


func _unhandled_input(event: InputEvent) -> void:
	if is_instance_valid(reset_overlay):
		if event.is_action_pressed("ui_cancel"):
			ArcaneAudio.play_ui(&"ui_back", 2)
			get_viewport().set_input_as_handled()
			_close_reset()
		return
	if event.is_action_pressed("ui_cancel"):
		ArcaneAudio.play_ui(&"ui_back", 2)
		get_viewport().set_input_as_handled()
		_close()


func _show_values(values: Dictionary) -> void:
	for key in volume_sliders:
		volume_sliders[key].value = clampi(int(values[key]), 0, 100)
	fullscreen.select(int(values["fullscreen"]))
	aim.select(values["aim_mode"])
	hit_effects.select(clampi(int(values.get("hit_effects", 2)), 0, 2))
	flashes.set_pressed_no_signal(values["screen_flashes"])
	ultimate_cut_ins.set_pressed_no_signal(values["ultimate_cut_ins"])
	damage_markers.set_pressed_no_signal(values.get("damage_markers", true))
	trial_panel.set_pressed_no_signal(values["trial_panel"])
	status.hide()


func _confirm_reset() -> void:
	$Scroll.hide()
	reset_overlay = ColorRect.new()
	reset_overlay.name = "ResetConfirmation"
	reset_overlay.color = Color(0.039, 0.019, 0.069, 0.73)
	add_child(reset_overlay)
	reset_overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var center := CenterContainer.new()
	reset_overlay.add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = minf(440.0, size.x - 28.0)
	center.add_child(panel)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	panel.add_child(body)
	var title := Label.new()
	title.text = "Сбросить прогресс?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", SealFrame.TITLE_FONT)
	title.add_theme_font_size_override("font_size", 25)
	body.add_child(title)
	var explanation := Label.new()
	explanation.text = "Достижения, статистика, эссенция и общая прокачка будут сброшены. Доступ к дополнительным персонажам будет сброшен."
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(explanation)
	var choices := HBoxContainer.new()
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	choices.add_theme_constant_override("separation", 12)
	body.add_child(choices)
	var cancel := Button.new()
	cancel.name = "CancelReset"
	cancel.text = "Отмена"
	cancel.custom_minimum_size = Vector2(126, 43)
	cancel.pressed.connect(_close_reset)
	choices.add_child(cancel)
	SealFrame.dress(cancel, SealFrame.VIOLET, true, true)
	var confirm := Button.new()
	confirm.name = "ConfirmReset"
	confirm.text = "Сбросить"
	confirm.custom_minimum_size = Vector2(126, 43)
	confirm.pressed.connect(_reset_progress)
	choices.add_child(confirm)
	SealFrame.dress(confirm, Color("#D285A0"), false, true)
	SealFrame.border(panel, Color("#D285A0"))
	cancel.grab_focus()


func _close_reset() -> void:
	reset_overlay.hide()
	reset_overlay.queue_free()
	reset_overlay = null
	$Scroll.show()
	reset_button.grab_focus()


func _reset_progress() -> void:
	var result := Achievements.reset_progress()
	if result == OK and FileAccess.file_exists("user://build_codex.cfg"):
		result = DirAccess.remove_absolute("user://build_codex.cfg")
	_close_reset()
	status.text = "Прогресс сброшен." if result == OK else "Не удалось сбросить прогресс."
	status.add_theme_color_override("font_color", Color("#90DEB8") if result == OK else Color("#FFA3A8"))
	status.show()


func _save() -> void:
	var error := GameSettings.save_settings({
		"fullscreen": fullscreen.selected == 1,
		"aim_mode": aim.selected,
		"hit_effects": hit_effects.selected,
		"screen_flashes": flashes.button_pressed,
		"ultimate_cut_ins": ultimate_cut_ins.button_pressed,
		"damage_markers": damage_markers.button_pressed,
		"trial_panel": trial_panel.button_pressed,
		"music_volume": int(volume_sliders["music_volume"].value),
		"ui_volume": int(volume_sliders["ui_volume"].value),
		"sfx_volume": int(volume_sliders["sfx_volume"].value),
	})
	if error == OK:
		_close()
	else:
		status.add_theme_color_override("font_color", Color("#FFA3A8"))
		status.text = "Не удалось сохранить настройки. Попробуйте ещё раз."
		status.show()


func _close() -> void:
	hide()
	closed.emit()
	queue_free()
