extends Control

signal closed

const Mastery = preload("res://scripts/mastery.gd")
const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const GROUPS := [
	["Выживание", Color("#98E1BC"), ["health", "movement", "ward", "dodge"]],
	["Бой", Color("#F0BA91"), ["vigor", "cadence", "reach", "attunement", "crit_chance", "crit_damage"]],
	["События и добыча", Color("#D7A3F5"), ["luck", "magnet", "experience", "omen"]],
]
const TILE_HEIGHT := 138
const TILE_GAP := 12
var rows := {}
var pages := TabContainer.new()


func _ready() -> void:
	Mastery.ensure_loaded()
	var save_error := Mastery.deposit(0)
	SealFrame.dialog($Scroll/Center/Panel, Color("#D4AAFA"))
	var content := $Scroll/Center/Panel/Content
	SealFrame.ornament(content)
	content.move_child(content.get_child(-1), 1)
	%Balance.add_theme_font_size_override("font_size", 22)
	%Balance.add_theme_color_override("font_color", Color("#FFDBA4"))
	%Hint.text = "Эффект в начале забега · текущий → следующий ранг"
	%Hint.add_theme_font_size_override("font_size", 15)
	%Hint.add_theme_color_override("font_color", Color("#C7B8D5"))

	pages.name = "MasteryTabs"
	pages.use_hidden_tabs_for_min_size = true
	pages.tab_alignment = TabBar.ALIGNMENT_CENTER
	pages.get_tab_bar().focus_mode = Control.FOCUS_ALL
	style_tabs()
	content.add_child(pages)
	GameSettings.use_navigation_focus_style(pages.get_tab_bar(), &"tab_focus")
	content.move_child(pages, %Ranks.get_index())
	%Ranks.hide()
	for group in GROUPS:
		var category := MarginContainer.new()
		category.name = group[0]
		category.add_theme_constant_override("margin_top", 12)
		category.add_theme_constant_override("margin_bottom", 5)
		pages.add_child(category)
		var cards := ScrollContainer.new()
		cards.custom_minimum_size.y = 2 * TILE_HEIGHT + TILE_GAP
		cards.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		cards.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
		cards.follow_focus = true
		category.add_child(cards)
		var grid := GridContainer.new()
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", TILE_GAP)
		grid.add_theme_constant_override("v_separation", TILE_GAP)
		cards.add_child(grid)
		for id in group[2]:
			create_upgrade(grid, id, group[1])

	%Back.pressed.connect(_close)
	SealFrame.dress(%Back, SealFrame.VIOLET, false, true, SealIcons.menu("back"))
	_refresh()
	if save_error != OK:
		_show_save_error()
	pages.get_tab_bar().grab_focus()


func style_tabs() -> void:
	pages.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	pages.add_theme_stylebox_override("tabbar_background", StyleBoxEmpty.new())
	for state in ["tab_selected", "tab_hovered", "tab_unselected", "tab_focus"]:
		var tab := StyleBoxFlat.new()
		tab.bg_color = Color("#392252") if state == "tab_selected" else Color("#21172F")
		tab.border_color = Color("#D2A2FA") if state != "tab_unselected" else Color("#604A75")
		tab.set_border_width_all(2)
		if state == "tab_selected":
			tab.border_width_bottom = 4
			tab.border_color = Color("#FFCD86")
		tab.content_margin_left = 18
		tab.content_margin_right = 18
		tab.content_margin_top = 6
		tab.content_margin_bottom = 6
		tab.draw_center = state != "tab_focus"
		pages.get_tab_bar().add_theme_stylebox_override(state, tab)
		pages.add_theme_stylebox_override(state, tab)
	pages.add_theme_color_override("font_selected_color", Color("#FFF0FF"))
	pages.add_theme_color_override("font_unselected_color", Color("#C6B5D7"))


func create_upgrade(grid: GridContainer, id: String, accent: Color) -> void:
	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(330, TILE_HEIGHT)
	tile.size_flags_horizontal = SIZE_EXPAND_FILL
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("#1E162C")
	surface.content_margin_left = 13.0
	surface.content_margin_right = 13.0
	surface.content_margin_top = 10.0
	surface.content_margin_bottom = 8.0
	tile.add_theme_stylebox_override("panel", surface)
	grid.add_child(tile)
	SealFrame.border(tile, Color(accent, 0.69))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3 if id == "luck" else 5)
	tile.add_child(column)

	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 9)
	column.add_child(heading)
	var badge := TextureRect.new()
	badge.texture = SealIcons.reward(id)
	badge.custom_minimum_size = Vector2(32, 32)
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	heading.add_child(badge)
	var title := Label.new()
	title.text = Mastery.UPGRADES[id]["name"]
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	title.add_theme_font_override("font", SealFrame.TITLE_FONT)
	title.add_theme_font_size_override("font_size", 20)
	heading.add_child(title)
	var rank := Label.new()
	rank.add_theme_color_override("font_color", accent)
	rank.add_theme_font_size_override("font_size", 15)
	heading.add_child(rank)

	var description := Label.new()
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.max_lines_visible = 3
	description.add_theme_constant_override("line_spacing", 0)
	description.size_flags_vertical = SIZE_EXPAND_FILL
	description.add_theme_font_size_override("font_size", 14 if id == "luck" else 15)
	description.add_theme_color_override("font_color", Color("#D0C3E1"))
	column.add_child(description)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	column.add_child(footer)
	var segments := HBoxContainer.new()
	segments.size_flags_horizontal = SIZE_EXPAND_FILL
	segments.size_flags_vertical = SIZE_SHRINK_CENTER
	segments.add_theme_constant_override("separation", 4)
	footer.add_child(segments)
	for _index in range(Mastery.COSTS.size()):
		var segment := ColorRect.new()
		segment.custom_minimum_size.y = 4
		segment.size_flags_horizontal = SIZE_EXPAND_FILL
		segment.mouse_filter = MOUSE_FILTER_IGNORE
		segments.add_child(segment)
	var buy := Button.new()
	buy.custom_minimum_size = Vector2(128, 34)
	buy.add_theme_font_size_override("font_size", 14)
	buy.set_meta(&"audio_cue", &"")
	buy.pressed.connect(_buy.bind(id))
	footer.add_child(buy)
	SealFrame.dress(buy, accent, false, true)
	rows[id] = [rank, buy, segments, accent, description]


func _refresh() -> void:
	%Balance.text = "Эссенция  ·  %d" % Mastery.balance
	for id in rows:
		var rank: int = Mastery.ranks[id]
		var entry: Array = rows[id]
		var buy: Button = entry[1]
		var maxed := rank >= Mastery.COSTS.size()
		entry[0].text = "%d / %d" % [rank, Mastery.COSTS.size()]
		entry[4].text = Mastery.upgrade_description(id, rank)
		for index in range(Mastery.COSTS.size()):
			entry[2].get_child(index).color = entry[3] if index < rank else Color("#463651")
		if maxed:
			buy.text = "МАКСИМУМ"
		else:
			buy.text = "УЛУЧШИТЬ · %d" % Mastery.COSTS[rank]
		buy.disabled = maxed or Mastery.balance < Mastery.COSTS[rank]
		buy.set_meta(&"audio_denied", &"ui_locked" if maxed else &"purchase_denied")
		if buy.disabled and buy.has_focus():
			pages.get_tab_bar().grab_focus()


func _buy(id: String) -> void:
	var error := Mastery.purchase(id)
	if error == OK:
		var cue := &"upgrade_purchase"
		match id:
			"health": cue = &"upgrade_health"
			"movement": cue = &"upgrade_speed"
			"vigor": cue = &"upgrade_damage"
		if Mastery.ranks[id] == Mastery.COSTS.size():
			cue = &"upgrade_max_level"
		ArcaneAudio.play_ui(cue, 3)
		Achievements.record_max("mastery", Mastery.ranks[id])
		%Status.hide()
	else:
		ArcaneAudio.play_ui(&"purchase_denied", 3)
		if error != ERR_UNAVAILABLE:
			_show_save_error()
	_refresh()


func _show_save_error() -> void:
	%Status.text = "Не удалось сохранить данные прокачки."
	%Status.show()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		ArcaneAudio.play_ui(&"ui_back", 2)
		get_viewport().set_input_as_handled()
		_close()
	elif event.is_action_pressed("menu_tab_previous") or event.is_action_pressed("menu_tab_next"):
		get_viewport().set_input_as_handled()
		var step := -1 if event.is_action_pressed("menu_tab_previous") else 1
		pages.current_tab = posmod(pages.current_tab + step, pages.get_tab_count())
		ArcaneAudio.play_ui(&"ui_click")
		pages.get_tab_bar().grab_focus()


func _close() -> void:
	hide()
	closed.emit()
	queue_free()
