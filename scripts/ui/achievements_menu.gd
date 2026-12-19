extends Control

signal closed

const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const Silhouette = preload("res://resources/achievement_silhouette.gdshader")
const INK := Color("#B8A3C7")
const GOLD := Color("#F4C27F")

var grid: GridContainer
var totals: Label
var summary: Label
var filter: OptionButton
var back: Button
var empty: Label
var scroll: ScrollContainer


func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.036, 0.017, 0.062, 0.73)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var margins := MarginContainer.new()
	add_child(margins)
	margins.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 24)
	var frame := PanelContainer.new()
	margins.add_child(frame)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	frame.add_child(body)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	body.add_child(header)
	var title := make_label("Достижения", 31, Color("#F3E4FA"))
	title.add_theme_font_override("font", SealFrame.TITLE_FONT)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	header.add_child(title)
	totals = make_label("", 17, GOLD)
	totals.autowrap_mode = TextServer.AUTOWRAP_OFF
	totals.custom_minimum_size.x = 76
	totals.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_child(totals)
	filter = OptionButton.new()
	filter.custom_minimum_size = Vector2(124, 39)
	for option in ["Все", "Полученные", "Закрытые"]:
		filter.add_item(option)
	filter.item_selected.connect(refresh.unbind(1))
	header.add_child(filter)
	GameSettings.use_navigation_focus_style(filter)
	back = Button.new()
	back.text = "Назад"
	back.custom_minimum_size = Vector2(100, 39)
	back.pressed.connect(_close)
	header.add_child(back)
	SealFrame.dress(back, SealFrame.VIOLET, false, true)

	summary = make_label("", 14, INK)
	body.add_child(summary)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var items := VBoxContainer.new()
	items.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(items)
	grid = GridContainer.new()
	grid.add_theme_constant_override("h_separation", 9)
	grid.add_theme_constant_override("v_separation", 9)
	items.add_child(grid)
	empty = make_label("", 17, INK)
	empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	items.add_child(empty)
	SealFrame.border(frame)

	resized.connect(fit_columns)
	Achievements.achievement_unlocked.connect(refresh.unbind(1))
	Achievements.progress_reset.connect(refresh)
	refresh()
	filter.grab_focus()


func fit_columns() -> void:
	grid.columns = clampi(floori((size.x - 84.0) / 285.0), 1, 3)


func refresh() -> void:
	for card in grid.get_children():
		grid.remove_child(card)
		card.queue_free()
	var earned := 0
	for badge in Achievements.BADGES:
		var unlocked: bool = Achievements.unlocked.has(badge["id"])
		earned += int(unlocked)
		if (filter.selected == 1 and not unlocked) or (filter.selected == 2 and unlocked):
			continue
		grid.add_child(make_badge(badge, unlocked))
	totals.text = "%d / %d" % [earned, Achievements.BADGES.size()]
	var best: int = Achievements.stat("seconds")
	summary.text = "Лучшее время  %02d:%02d     ·     Боссов побеждено  %d     ·     Сфер собрано  %d" % [
		floori(best / 60.0), best % 60, Achievements.stat("bosses"), Achievements.stat("orbs")]
	empty.visible = grid.get_child_count() == 0
	empty.text = "Здесь появятся полученные знаки." if filter.selected == 1 else "Все знаки уже получены."
	if not empty.visible:
		filter.focus_neighbor_bottom = filter.get_path_to(grid.get_child(0))
		back.focus_neighbor_bottom = back.get_path_to(grid.get_child(0))
	else:
		filter.focus_neighbor_bottom = NodePath()
		back.focus_neighbor_bottom = NodePath()
	fit_columns()


func make_badge(badge: Dictionary, unlocked: bool) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = SIZE_EXPAND_FILL
	card.focus_mode = FOCUS_ALL
	card.custom_minimum_size.y = 112
	card.accessibility_name = badge["name"]
	card.accessibility_description = badge["description"]
	var resting := StyleBoxFlat.new()
	resting.set_border_width_all(2)
	resting.content_margin_left = 10.0
	resting.content_margin_right = 10.0
	resting.content_margin_top = 9.0
	resting.content_margin_bottom = 9.0
	resting.bg_color = Color("#190F24") if unlocked else Color("#120D1D")
	resting.border_color = Color("#926044") if unlocked else Color("#4B325E")
	var focused := resting.duplicate() as StyleBoxFlat
	focused.set_border_width_all(2)
	focused.border_color = GOLD if unlocked else SealFrame.VIOLET
	GameSettings.watch_ui_highlight(card, func() -> void:
		card.add_theme_stylebox_override("panel", focused if GameSettings.ui_highlighted(card) else resting)
	)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	card.add_child(row)

	var icon_frame := PanelContainer.new()
	icon_frame.custom_minimum_size = Vector2(79, 79)
	icon_frame.size_flags_vertical = SIZE_SHRINK_CENTER
	icon_frame.mouse_filter = MOUSE_FILTER_IGNORE
	var icon_border := StyleBoxFlat.new()
	icon_border.set_border_width_all(2)
	icon_border.set_content_margin_all(4)
	icon_border.bg_color = Color("#100A1A")
	icon_border.border_color = GOLD if unlocked else Color("#50386C")
	icon_frame.add_theme_stylebox_override("panel", icon_border)
	row.add_child(icon_frame)
	SealFrame.border(icon_frame, GOLD if unlocked else Color("#765A93"))

	var icon := TextureRect.new()
	SealIcons.set_detail(icon, Achievements.icon_for(badge["id"]))
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(69, 69)
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	if not unlocked:
		var shade := ShaderMaterial.new()
		shade.shader = Silhouette
		icon.material = shade
	icon_frame.add_child(icon)

	var details := VBoxContainer.new()
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(details)
	var name_label := make_label(badge["name"], 18, Color("#F0DFEE") if unlocked else Color("#DAC8E2"))
	details.add_child(name_label)
	var description := make_label(badge["description"], 15, INK)
	details.add_child(description)

	var amount: int = mini(Achievements.stat(badge["metric"]), badge["target"])
	var status := "Получено" if unlocked else ("%d / %d" % [amount, badge["target"]] if badge["target"] > 1 else "Закрыто")
	var state := make_label(status, 14, GOLD if unlocked else Color("#A087B6"))
	details.add_child(state)
	return card


func make_label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		ArcaneAudio.play_ui(&"ui_back", 2)
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	hide()
	closed.emit()
	queue_free()
