extends ColorRect

signal end_run_requested

const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const TOTAL_ROWS := [
	["damage_dealt", "Нанесено урона"],
	["dps", "Урон в секунду"],
	["damage_taken", "Получено урона"],
	["healing", "Восстановлено здоровья"],
	["kills", "Врагов побеждено"],
	["trials", "Испытаний пройдено"],
	["potions", "Выпито зелий"],
	["level", "Уровень"],
]
const STAT_ROWS := [
	["crit_damage", "Критический урон", "crit_damage"],
	["crit_chance", "Шанс критического удара", "crit_chance"],
	["dodge", "Шанс уклонения", "dodge"],
	["health", "Здоровье", "vitality"],
	["speed", "Скорость движения", "stride"],
	["attack_interval", "Темп основных атак", "cooldown"],
	["reach", "Дальность атаки", "range"],
	["power", "Урон чар", "damage"],
	["ultimate", "Откат способности", "focus"],
	["armor", "Пассивная защита", "guard"],
]
var stat_labels: Dictionary = {}
var build_text: Label
var history_button: Button
var history_scroll: ScrollContainer
var history_list: VBoxContainer
var totals: VBoxContainer
const MAIN_MENU := "res://scenes/main_menu/main_menu.tscn"

@onready var resume_button: Button = %Resume


func show_stats(seconds: int, choices: int, bosses: int, values: Dictionary = {}) -> void:
	%RunTime.text = "Забег  %02d:%02d" % [floori(seconds / 60.0), seconds % 60]
	%BossWins.text = "Побед над боссами: %d" % bosses
	%UpgradeCount.text = "Выбрано улучшений: %d" % choices
	build_text.text = values.get("build_summary", "—")
	show_history(false)
	var entries: Array = values.get("history", [])
	history_button.disabled = entries.is_empty()
	for child in history_list.get_children():
		history_list.remove_child(child)
		child.queue_free()
	for index in range(entries.size() - 1, -1, -1):
		var entry := Label.new()
		entry.text = entries[index]
		entry.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		entry.add_theme_font_size_override("font_size", 15)
		entry.add_theme_color_override("font_color", Color("#E6D7FF"))
		history_list.add_child(entry)
		if index > 0:
			SealFrame.ornament(history_list)
	for id in stat_labels:
		stat_labels[id].text = values.get(id, "—")


func _ready() -> void:
	build_stat_panel()
	SealFrame.dress(resume_button, SealFrame.VIOLET, true, true, SealIcons.menu("play"))
	SealFrame.dress(%EndRun, Color("#E6A6BA"), false, true, SealIcons.menu("overview"))
	SealFrame.dress(%MainMenu, SealFrame.VIOLET, false, true, SealIcons.menu("exit"))
	SealFrame.dress(%Settings, SealFrame.VIOLET, false, true, SealIcons.menu("settings"))
	%Settings.pressed.connect(GameSettings.open_menu.bind(self, $Center, %Settings))
	resume_button.pressed.connect(_resume)
	%EndRun.pressed.connect(end_run_requested.emit)
	%MainMenu.pressed.connect(_open_main_menu)


func build_stat_panel() -> void:
	var center := $Center as CenterContainer
	var controls := $Center/Panel as PanelContainer
	controls.custom_minimum_size.x = 330.0
	var row := HBoxContainer.new()
	row.name = "PauseLayout"
	row.add_theme_constant_override("separation", 16)
	center.add_child(row)
	build_metrics_panel(row, "RunTotals", "Итоги забега", TOTAL_ROWS, Color("#C8A1D7"))
	controls.reparent(row)
	controls.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	SealFrame.dialog(controls)
	build_metrics_panel(row, "CombatStats", "Характеристики", STAT_ROWS, Color("#B69BE8"))


func build_metrics_panel(layout: HBoxContainer, panel_name: String, heading: String, rows: Array, tint: Color) -> void:
	var panel := PanelContainer.new()
	panel.name = panel_name
	panel.custom_minimum_size.x = 325.0
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	layout.add_child(panel)
	SealFrame.dialog(panel, tint)
	var stats := VBoxContainer.new()
	stats.add_theme_constant_override("separation", 6)
	panel.add_child(stats)
	var title := Label.new()
	title.text = heading
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", SealFrame.TITLE_FONT)
	title.add_theme_font_size_override("font_size", 23)
	stats.add_child(title)
	SealFrame.ornament(stats)
	if panel_name == "RunTotals":
		var column := stats
		totals = VBoxContainer.new()
		totals.add_theme_constant_override("separation", 6)
		column.add_child(totals)
		history_scroll = ScrollContainer.new()
		history_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		history_scroll.hide()
		column.add_child(history_scroll)
		history_list = VBoxContainer.new()
		history_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		history_list.add_theme_constant_override("separation", 8)
		history_scroll.add_child(history_list)
		history_button = Button.new()
		history_button.text = "Мои улучшения"
		history_button.custom_minimum_size.y = 36
		column.add_child(history_button)
		SealFrame.dress(history_button, tint)
		history_button.pressed.connect(func(): show_history(not history_scroll.visible))
		stats = totals
	for info in rows:
		var line := HBoxContainer.new()
		line.custom_minimum_size.y = 26.0
		line.add_theme_constant_override("separation", 10)
		stats.add_child(line)
		var icon := TextureRect.new()
		var texture := SealIcons.metric(info[0]) if panel_name == "RunTotals" else SealIcons.reward(info[2])
		SealIcons.set_detail(icon, texture)
		icon.custom_minimum_size = Vector2(22.0, 22.0)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(icon)
		var name_label := Label.new()
		name_label.text = info[1]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_font_size_override("font_size", 16)
		line.add_child(name_label)
		var value := Label.new()
		value.add_theme_font_size_override("font_size", 16)
		value.add_theme_color_override("font_color", Color("#F1DFFF"))
		line.add_child(value)
		stat_labels[info[0]] = value
	if panel_name == "RunTotals":
		var build_title := Label.new()
		build_title.text = "Текущий билд"
		build_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		build_title.add_theme_font_override("font", SealFrame.TITLE_FONT)
		build_title.add_theme_font_size_override("font_size", 18)
		stats.add_child(build_title)
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size.y = 78.0
		scroll.focus_mode = Control.FOCUS_ALL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		stats.add_child(scroll)
		build_text = Label.new()
		build_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		build_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		build_text.add_theme_color_override("font_color", tint.lightened(0.22))
		build_text.add_theme_font_size_override("font_size", 15)
		scroll.add_child(build_text)


func show_history(open: bool) -> void:
	if open:
		history_scroll.custom_minimum_size.y = totals.size.y
		history_scroll.scroll_vertical = 0
	history_button.text = "К статистике" if open else "Мои улучшения"
	totals.visible = not open
	history_scroll.visible = open


func _input(event: InputEvent) -> void:
	if visible and $Center.visible and history_scroll.visible and history_button.has_focus():
		var step := Input.get_axis("ui_up", "ui_down")
		if event.is_action_pressed("ui_up", true) or event.is_action_pressed("ui_down", true):
			history_scroll.scroll_vertical += 56 if step > 0 else -56
			get_viewport().set_input_as_handled()
			return
	if not $Center.visible:
		return
	var toggle := event.is_action_pressed("pause_game")
	var back := visible and event.is_action_pressed("ui_cancel")
	if (not toggle and not back) or (get_tree().paused and not visible):
		return

	get_viewport().set_input_as_handled()
	if visible:
		ArcaneAudio.play_ui(&"ui_back", 2)
		_resume()
	elif not get_tree().paused:
		ArcaneAudio.play_ui(&"ui_click")
		get_tree().paused = true
		show()
		resume_button.grab_focus()


func _resume() -> void:
	hide()
	get_tree().paused = false


func _open_main_menu() -> void:
	var tree := get_tree()
	if tree.change_scene_to_file(MAIN_MENU) == OK:
		tree.paused = false
