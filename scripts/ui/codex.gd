extends Control

signal closed

const Bestiary = preload("res://scripts/ui/bestiary.gd")
const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const STAGE = preload("res://art/ui/seal/codex-stage.webp")
const Characters = preload("res://scripts/player/characters.gd")
const BOOK = preload("res://art/branding/codex-tome.png")
const Traits = preload("res://scripts/run_traits.gd")
const Events = preload("res://scripts/arena_event_director.gd")
const Evolutions = preload("res://scripts/run_evolutions.gd")
const Discoveries = preload("res://scripts/run_discoveries.gd")
const BuildArt = preload("res://scripts/ui/build_art.gd")
const TITLES := ["Обзор", "Персонажи", "Боссы", "Мобы", "Способности", "Предметы", "Билды"]
const ICONS := ["overview", "character", "boss", "enemy", "ability", "chest", "mastery"]
const ITEMS := [
	["Сфера опыта", "Враги оставляют сферы после поражения. Подбери их, чтобы повысить уровень и выбрать улучшение."],
	["Магнит", "Редкая находка на арене. Притягивает к игроку все оставшиеся сферы опыта."],
	["Сундук", "Появляется после двух испытаний или победы над боссом. Даёт усиление одного из направлений билда."],
	["Реликвия босса", "Победа над боссом даёт выбор реликвии. Некоторые усиливают оружие конкретного персонажа."],
]

var category_buttons: Array[Button] = []
var panel: PanelContainer
var gallery: Bestiary
var cover: HBoxContainer
var article: ScrollContainer
var article_rows: VBoxContainer
var build_filters: HBoxContainer
var build_filter: OptionButton
var character_filter: OptionButton


func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.035, 0.020, 0.065, 0.70)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(961, 516)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#130D23", 0.98)
	style.shadow_color = Color("#05030B", 0.92)
	style.shadow_size = 22
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, 21.0)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	panel.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)
	var spacer := Control.new()
	spacer.custom_minimum_size.x = 105.0
	header.add_child(spacer)
	var title := make_label("КОДЕКС", 34, Color("#F6E6FF"), true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	header.add_child(title)
	var back := Button.new()
	back.text = "Назад"
	back.custom_minimum_size = Vector2(105, 40)
	header.add_child(back)
	back.icon = SealIcons.menu("back")
	back.add_theme_constant_override("icon_max_width", 20)
	SealFrame.dress(back, SealFrame.VIOLET, false, true)
	back.pressed.connect(_close)
	SealFrame.ornament(layout)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 18)
	layout.add_child(body)
	var rail_panel := PanelContainer.new()
	rail_panel.size_flags_vertical = SIZE_SHRINK_BEGIN
	var rail_style := StyleBoxFlat.new()
	rail_style.bg_color = Color("#160F27")
	rail_style.border_color = Color("#574473")
	rail_style.set_border_width_all(1)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		rail_style.set_content_margin(side, 7)
	rail_panel.add_theme_stylebox_override("panel", rail_style)
	body.add_child(rail_panel)
	var rail := VBoxContainer.new()
	rail.add_theme_constant_override("separation", 6)
	rail_panel.add_child(rail)
	var pages := VBoxContainer.new()
	pages.custom_minimum_size = Vector2(680, 380)
	pages.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_child(pages)
	build_cover(pages)

	gallery = Bestiary.new()
	gallery.show_back = false
	gallery.codex_view = true
	gallery.stage_art = STAGE
	pages.add_child(gallery)
	gallery.categories.hide()
	gallery.stage.custom_minimum_size = Vector2(646, 298)
	SealFrame.border(gallery.stage)

	build_filters = HBoxContainer.new()
	build_filters.hide()
	pages.add_child(build_filters)
	build_filter = OptionButton.new()
	for label in ["Все записи", "Открытые", "Не открытые"]:
		build_filter.add_item(label)
	build_filter.item_selected.connect(func(_index: int) -> void: fill_article(6))
	build_filters.add_child(build_filter)
	character_filter = OptionButton.new()
	for label in ["Все персонажи", "Арканист", "Ледоткач", "Громовест", "Хранитель рун"]:
		character_filter.add_item(label)
	character_filter.item_selected.connect(func(_index: int) -> void: fill_article(6))
	build_filters.add_child(character_filter)
	build_filter.focus_neighbor_right = build_filter.get_path_to(character_filter)
	character_filter.focus_neighbor_left = character_filter.get_path_to(build_filter)

	article = ScrollContainer.new()
	article.follow_focus = true
	article.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	article.custom_minimum_size.y = 352
	pages.add_child(article)
	article_rows = VBoxContainer.new()
	article_rows.size_flags_horizontal = SIZE_EXPAND_FILL
	article_rows.add_theme_constant_override("separation", 15)
	article.add_child(article_rows)

	var group := ButtonGroup.new()
	for index in range(TITLES.size()):
		var category := Button.new()
		category.text = "         " + TITLES[index]
		category.alignment = HORIZONTAL_ALIGNMENT_LEFT
		category.custom_minimum_size = Vector2(176, 45)
		category.toggle_mode = true
		category.button_group = group
		rail.add_child(category)
		SealFrame.dress(category, SealFrame.VIOLET, false, true, SealIcons.menu(ICONS[index]))
		category.pressed.connect(_select_category.bind(index))
		category_buttons.append(category)
	for index in range(category_buttons.size()):
		var category := category_buttons[index]
		category.focus_neighbor_top = category.get_path_to(category_buttons[posmod(index - 1, category_buttons.size())])
		category.focus_neighbor_bottom = category.get_path_to(category_buttons[(index + 1) % category_buttons.size()])
	_select_category(0)
	SealFrame.border(panel)
	resized.connect(fit_panel)
	panel.minimum_size_changed.connect(fit_panel, CONNECT_DEFERRED)
	fit_panel()
	category_buttons[0].grab_focus.call_deferred()


func build_cover(pages: VBoxContainer) -> void:
	cover = HBoxContainer.new()
	cover.custom_minimum_size.y = 380
	cover.add_theme_constant_override("separation", 20)
	pages.add_child(cover)
	var illustration := TextureRect.new()
	illustration.texture = BOOK
	illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	illustration.custom_minimum_size = Vector2(328, 317)
	illustration.mouse_filter = MOUSE_FILTER_IGNORE
	cover.add_child(illustration)
	var copy_margin := MarginContainer.new()
	copy_margin.size_flags_horizontal = SIZE_EXPAND_FILL
	copy_margin.add_theme_constant_override("margin_top", 16)
	copy_margin.add_theme_constant_override("margin_right", 18)
	cover.add_child(copy_margin)
	var copy := VBoxContainer.new()
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 12)
	copy_margin.add_child(copy)
	copy.add_child(make_label("Печать Бездны", 29, Color("#F0D6FF"), true))
	copy.add_child(make_label(
		"Узнай, кого можно встретить на арене. В записях есть портреты героев и врагов, описания способностей и подсказки о находках.", 16, Color("#D1BFDF")
	))



func fit_panel() -> void:
	var minimum := panel.custom_minimum_size
	var available := (size - Vector2(28, 28)).max(Vector2.ONE)
	var factor := minf(1.0, minf(available.x / minimum.x, available.y / minimum.y))
	panel.size = minimum
	panel.scale = Vector2.ONE * factor
	panel.position = ((size - minimum * factor) * 0.5).round()


func _select_category(index: int) -> void:
	for i in range(category_buttons.size()):
		category_buttons[i].set_pressed_no_signal(i == index)
	cover.visible = index == 0
	gallery.visible = index >= 1 and index <= 3
	article.visible = index >= 4
	build_filters.visible = index == 6
	if cover.visible:
		category_buttons[index].focus_neighbor_right = NodePath()
	elif gallery.visible:
		gallery.categories.select(index - 1)
		gallery.categories.item_selected.emit(index - 1)
		category_buttons[index].focus_neighbor_right = category_buttons[index].get_path_to(gallery.creatures)
		gallery.creatures.focus_neighbor_left = gallery.creatures.get_path_to(category_buttons[index])
	else:
		fill_article(index)
		var entry: Control = article_rows.get_child(0)
		var first_control: Control = build_filter if index == 6 else entry
		category_buttons[index].focus_neighbor_right = category_buttons[index].get_path_to(first_control)
		for row: Control in article_rows.get_children():
			row.focus_neighbor_left = row.get_path_to(category_buttons[index])


func fill_article(index: int) -> void:
	for child in article_rows.get_children():
		article_rows.remove_child(child)
		child.queue_free()
	article.scroll_vertical = 0
	if index == 6:
		fill_build_collection()
		return
	if index == 5:
		for item in ITEMS:
			add_entry(item[0], item[1], SealFrame.VIOLET)
		return
	for kind in Characters.available():
		var profile := Characters.profile_for(kind)
		add_entry(profile["name"] + " · " + profile["ability"], profile["effect"], profile["color"])


func fill_build_collection() -> void:
	var found := Discoveries.read_collection()
	var all_vows := Evolutions.DATA.keys().slice(0, 12)
	var all_weapons: Array = Evolutions.DATA.keys().slice(12) if character_filter.selected == 0 else Evolutions.SPELLS[character_filter.selected - 1].keys()
	var events := Discoveries.EVENTS.duplicate()
	for index in range(Events.EVENTS.size()):
		if index in [Events.Kind.ALTAR, Events.Kind.CURSED_CACHE]:
			continue
		var info: Array = Events.EVENTS[index]
		events["event_%d" % index] = [info[0], info[1], info[2]]
	var groups := [
		["Эволюции обетов", Evolutions.DATA, all_vows],
		["Эволюции заклинаний", Evolutions.DATA, all_weapons],
		["Проклятые реликвии", Discoveries.CURSES, Discoveries.CURSES.keys()],
		["Скрытые синергии", Discoveries.SYNERGIES, Discoveries.SYNERGIES.keys()],
		["Наследия боссов", Discoveries.LEGACIES, Discoveries.LEGACIES.keys()],
		["Сделки и события", Discoveries.DEALS, Discoveries.DEALS.keys()],
		["Модификаторы элиты", Discoveries.ELITES, Discoveries.ELITES.keys()],
		["События", events, events.keys()],
	]
	if character_filter.selected == 0 and build_filter.selected != 2:
		add_entry("Первые обеты", "Выбор открывается в начале забега.", Color("#F4D8AA"))
		for id: String in Traits.ORIGINS:
			var data: Dictionary = Traits.ORIGINS[id]
			add_entry(data.name, "%s %s" % [data.effect, data.direction], data.color)
	for group: Array in groups:
		if character_filter.selected != 0 and group[0] != "Эволюции заклинаний":
			continue
		var ids: Array = group[2]
		var known: int = ids.filter(func(id: String) -> bool: return found.has(id)).size()
		var heading := make_label("%s · %d / %d · %d%%" % [group[0], known, ids.size(), roundi(float(known) * 100.0 / ids.size())], 19, Color("#F4D8AA"), true)
		heading.focus_mode = Control.FOCUS_ALL
		article_rows.add_child(heading)
		for id: String in ids:
			var data: Array = group[1][id]
			var unlocked := found.has(id)
			if (build_filter.selected == 1 and not unlocked) or (build_filter.selected == 2 and unlocked):
				continue
			var row := HBoxContainer.new()
			row.focus_mode = Control.FOCUS_ALL
			row.add_theme_constant_override("separation", 12)
			article_rows.add_child(row)
			var art := TextureRect.new()
			art.custom_minimum_size = Vector2(40, 40)
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			art.texture = BuildArt.icon(id) if unlocked else BuildArt.tile(46)
			if art.texture == null:
				art.texture = SealIcons.reward(str(data[2]))
			if not unlocked:
				art.modulate = Color(0.55, 0.45, 0.62, 0.58)
			row.add_child(art)
			var copy := VBoxContainer.new()
			copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(copy)
			copy.add_child(make_label(data[0] if unlocked else "? · Не открыто", 18, SealFrame.VIOLET, true))
			if unlocked:
				copy.add_child(make_label(data[1] + Evolutions.condition_text(id), 15, Color("#DFD3EC")))
			elif id in ["endless_vortex", "chain_reaction", "magic_gatling"]:
				var hints := {"endless_vortex": "Руны должны найти дорогу домой.", "chain_reaction": "Точный удар может зажечь соседний снаряд.", "magic_gatling": "Скорость и количество порождают новый ритм."}
				copy.add_child(make_label(hints[id], 14, Color("#AA97C2")))


func add_entry(title: String, detail: String, tint: Color) -> void:
	var entry := VBoxContainer.new()
	entry.focus_mode = Control.FOCUS_ALL
	entry.add_theme_constant_override("separation", 4)
	article_rows.add_child(entry)
	entry.add_child(make_label(title, 19, tint, true))
	entry.add_child(make_label(detail, 15, Color("#DFD3EC")))
	var divider := HSeparator.new()
	divider.mouse_filter = MOUSE_FILTER_IGNORE
	entry.add_child(divider)


func make_label(value: String, font_size: int, ink: Color, serif := false) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", ink)
	if serif:
		label.add_theme_font_override("font", SealFrame.TITLE_FONT)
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
