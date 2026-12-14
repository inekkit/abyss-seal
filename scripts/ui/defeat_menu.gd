extends ColorRect

const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const POTION_ICON = preload("res://art/items/healing-potion.png")
const MASTERY_SCENE := "res://scenes/main_menu/mastery_menu.tscn"
const PAGE_NAMES := ["Забег", "Бой", "Восстановление", "Улучшения"]
const PAGE_COLORS := [Color("#D2AEFA"), Color("#F4B38E"), Color("#8FE8BC"), Color("#B0C3FF")]

var pages: Array[Array] = []
var page_index := 0


func _ready() -> void:
	SealFrame.dialog($Scroll/Center/Panel)
	var content := $Scroll/Center/Panel/Content
	SealFrame.ornament(content)
	content.move_child(content.get_child(-1), 1)
	var icons := {%Retry: "retry", %Characters: "character", %MainMenu: "exit", %Mastery: "mastery"}
	for button in icons:
		SealFrame.dress(button, SealFrame.VIOLET, button == %Retry, true, SealIcons.menu(icons[button]))
	for arrow in [%PreviousPage, %NextPage]:
		SealFrame.dress(arrow, SealFrame.VIOLET, false, true)
	%PreviousPage.pressed.connect(turn_page.bind(-1))
	%NextPage.pressed.connect(turn_page.bind(1))
	%Retry.pressed.connect(_change_scene.bind("res://scenes/main.tscn"))
	%Characters.pressed.connect(_change_scene.bind("res://scenes/character_select/character_select.tscn"))
	%MainMenu.pressed.connect(_change_scene.bind("res://scenes/main_menu/main_menu.tscn"))
	%Mastery.pressed.connect(GameSettings.open_overlay.bind(self, $Scroll, %Mastery, MASTERY_SCENE))
	%Retry.grab_focus()


func present(seconds: int, level: int, bosses: int, essence: int, saved: bool, stats: Dictionary = {}, ended_from_pause: bool = false) -> void:
	%Title.text = "ЗАБЕГ ЗАВЕРШЁН" if ended_from_pause else "ПОРАЖЕНИЕ"
	var damage := roundi(stats.get("damage", 0.0))
	var cards: Dictionary = stats.get("cards", {})
	pages = [
		[
			[SealIcons.reward("ultimate_cooldown"), "Время", "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]],
			[SealIcons.menu("character"), "Уровень", str(level)],
			[SealIcons.menu("boss"), "Боссов побеждено", str(bosses)],
			[SealIcons.menu("achievement"), "Испытаний пройдено", str(stats.get("trials", 0))],
		],
		[
			[SealIcons.reward("damage"), "Нанесено урона", format_count(damage)],
			[SealIcons.reward("guard"), "Получено урона", format_count(roundi(stats.get("taken", 0.0)))],
			[SealIcons.menu("enemy"), "Врагов повержено", format_count(int(stats.get("kills", 0)))],
			[SealIcons.reward("damage"), "Средний урон/с", format_count(roundi(float(damage) / maxi(seconds, 1)))],
		],
		[
			[SealIcons.reward("auto_heal"), "Восстановлено HP", format_count(roundi(stats.get("healed", 0.0)))],
			[POTION_ICON, "Использовано зелий", str(stats.get("potions", 0))],
		],
		[
			[SealIcons.menu("mastery"), "За уровни", str(cards.get("Повышение уровня", 0))],
			[SealIcons.menu("achievement"), "За испытания", str(cards.get("Награда за испытание", 0))],
			[SealIcons.menu("boss"), "За боссов", str(stats.get("boss_cards", 0))],
			[SealIcons.menu("chest"), "Из сундуков", str(stats.get("chest_cards", 0))],
		],
	]
	var cause := str(stats.get("cause", ""))
	%Cause.visible = not cause.is_empty()
	%Cause.text = "Причина поражения · %s" % cause
	%Essence.text = ("Эссенция за забег  +%s" if saved else "Эссенция ожидает сохранения  %s") % format_count(essence)
	page_index = 0
	show_page()


func _input(event: InputEvent) -> void:
	if pages.is_empty() or not $Scroll.is_visible_in_tree() or event.is_echo():
		return
	if event.is_action_pressed("ui_left"):
		get_viewport().set_input_as_handled()
		turn_page(-1)
	elif event.is_action_pressed("ui_right"):
		get_viewport().set_input_as_handled()
		turn_page(1)


func turn_page(direction: int) -> void:
	if pages.is_empty():
		return
	page_index = posmod(page_index + direction, pages.size())
	show_page()


func show_page() -> void:
	var accent: Color = PAGE_COLORS[page_index]
	%PageTitle.text = PAGE_NAMES[page_index]
	%PageTitle.add_theme_color_override("font_color", accent)
	%PageNumber.text = "%d / %d" % [page_index + 1, pages.size()]
	for old in %Metrics.get_children():
		%Metrics.remove_child(old)
		old.queue_free()
	for entry in pages[page_index]:
		add_metric(entry[0], entry[1], entry[2], accent)


func add_metric(texture: Texture2D, caption: String, value: String, accent: Color) -> void:
	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(238, 66)
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#1C1529")
	background.border_color = Color(accent, 0.18)
	background.set_border_width_all(1)
	background.set_corner_radius_all(8)
	background.content_margin_left = 13
	background.content_margin_right = 13
	background.content_margin_top = 6
	background.content_margin_bottom = 6
	tile.add_theme_stylebox_override("panel", background)
	%Metrics.add_child(tile)
	SealFrame.border(tile, Color(accent, 0.76))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 11)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(row)
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(37, 37)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)

	var info := VBoxContainer.new()
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 0)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(info)
	var number := Label.new()
	number.text = value
	number.add_theme_font_override("font", SealFrame.TITLE_FONT)
	number.add_theme_font_size_override("font_size", 25)
	number.add_theme_color_override("font_color", Color("#F5ECFF"))
	info.add_child(number)
	var name_label := Label.new()
	name_label.text = caption
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.add_theme_color_override("font_color", accent.lerp(Color.WHITE, 0.14))
	info.add_child(name_label)


func format_count(value: int) -> String:
	var digits := str(value)
	var chunk := digits.length() - 3
	while chunk > 0:
		digits = digits.insert(chunk, " ")
		chunk -= 3
	return digits


func _change_scene(path: String) -> void:
	var tree := get_tree()
	if tree.change_scene_to_file(path) == OK:
		tree.paused = false
