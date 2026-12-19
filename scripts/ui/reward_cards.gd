extends "res://scripts/ui/reward_shortcuts.gd"

signal chosen(category: String, title: String, description: String)

const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const RunTraits = preload("res://scripts/run_traits.gd")
const EventArt = preload("res://scripts/ui/event_art.gd")
const BuildArt = preload("res://scripts/ui/build_art.gd")
const BUILD_ICON_ALPHA = preload("res://resources/build_icon_alpha.gdshader")

var run_traits: RunTraits
var reward_committed := false
var reward_hint_label: Label
var choice_category := ""
var card_container: VBoxContainer
var reward_grid: HFlowContainer


func _ready() -> void:
	name = "ChoiceOverlay"
	picked.connect(pick_card)
	GameSettings.input_device_changed.connect(update_reward_hint)
	color = Color(0.029, 0.014, 0.060, 0.78)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.follow_focus = true
	add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	var card_panel := PanelContainer.new()
	var card_back := StyleBoxFlat.new()
	card_back.bg_color = Color("#100C1E", 0.98)
	card_back.shadow_color = Color("#08050E", 0.8)
	card_back.shadow_size = 14
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		card_back.set_content_margin(side, 23)
	card_panel.add_theme_stylebox_override("panel", card_back)
	center.add_child(card_panel)

	card_container = VBoxContainer.new()
	card_container.add_theme_constant_override("separation", 24)
	card_panel.add_child(card_container)
	SealFrame.border(card_panel)
	get_viewport().size_changed.connect(fit_reward_grid)


func focus_card(index: int = 0) -> void:
	if is_instance_valid(reward_grid) and reward_grid.get_child_count() > 0:
		reward_grid.get_child(index).grab_focus()


func open_choice(title: String, description: String) -> void:
	reward_committed = false
	choice_category = title
	for child in card_container.get_children():
		card_container.remove_child(child)
		child.queue_free()

	var heading := Label.new()
	heading.text = title.to_upper()
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("#F0E7FF"))
	heading.add_theme_font_override("font", SealFrame.TITLE_FONT)
	heading.add_theme_font_size_override("font_size", 34)
	card_container.add_child(heading)
	SealFrame.ornament(card_container)

	var subtitle := Label.new()
	subtitle.text = description
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_color_override("font_color", Color("#B9B8D1"))
	card_container.add_child(subtitle)

	reward_grid = HFlowContainer.new()
	reward_grid.alignment = FlowContainer.ALIGNMENT_CENTER
	reward_grid.add_theme_constant_override("h_separation", 24)
	reward_grid.add_theme_constant_override("v_separation", 26)
	card_container.add_child(reward_grid)
	reward_hint_label = Label.new()
	reward_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reward_hint_label.add_theme_font_size_override("font_size", 14)
	reward_hint_label.add_theme_color_override("font_color", Color("#E2CBF5"))
	card_container.add_child(reward_hint_label)
	fit_reward_grid()

	get_tree().paused = true
	show()


# Число колонок зависит от ширины экрана и количества доступных карточек.
func fit_reward_grid() -> void:
	if not is_instance_valid(reward_grid):
		return
	var available := get_viewport_rect().size.x
	var space := maxf(145.0, available - 96.0)
	var gap := 24.0
	update_reward_hint()
	var columns := clampi(floori((space + gap) / (214.0 + gap)), 1, 3)
	columns = mini(columns, maxi(1, reward_grid.get_child_count()))
	var width := clampf(floorf((space - gap * (columns - 1)) / columns), 145.0, 245.0)
	reward_grid.custom_minimum_size.x = width * columns + (columns - 1) * gap
	for button in reward_grid.get_children():
		button.custom_minimum_size.x = width


func update_reward_hint() -> void:
	if is_instance_valid(reward_hint_label) and is_instance_valid(reward_grid):
		reward_hint_label.text = GameSettings.reward_hint(clampi(reward_grid.get_child_count(), 1, 3))
		for card in reward_grid.get_children():
			var key := card.get_node_or_null("CardShortcut") as Label
			if key != null:
				key.visible = GameSettings.active_pad < 0


# Общий флаг выбора не даёт мыши и горячей клавише применить одну награду дважды.
func add_choice_card(choice: Dictionary, action: Callable, accent: Color) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(245, 280)
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.accessibility_name = choice["name"]
	button.accessibility_description = choice["description"]
	button.set_meta(&"audio_cue", &"")
	button.pressed.connect(func() -> void:
		if reward_committed or not visible or button.get_parent() != reward_grid:
			return
		reward_committed = true
		ArcaneAudio.play_ui(&"ui_confirm", 3)
		if choice.id != "back":
			chosen.emit(choice_category, choice.name, choice.description)
		action.call()
	)
	reward_grid.add_child(button)
	var shortcut := Label.new()
	shortcut.name = "CardShortcut"
	shortcut.text = str(button.get_index() + 1)
	shortcut.position = Vector2(15, 11)
	shortcut.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shortcut.add_theme_color_override("font_color", accent)
	button.add_child(shortcut)
	SealFrame.dress_reward(button, accent, choice.get("rarity", "") == "Легендарное")

	var text_column := VBoxContainer.new()
	text_column.alignment = BoxContainer.ALIGNMENT_BEGIN
	text_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_column.add_theme_constant_override("separation", 5)
	button.add_child(text_column)
	text_column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 19)
	text_column.offset_top = 29
	text_column.offset_bottom = -24

	var icon := TextureRect.new()
	icon.name = "ChoiceIcon"
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = EventArt.icon(19) if choice.id == "trial_dodge" else BuildArt.icon(choice.id)
	if icon.texture == null:
		icon.texture = SealIcons.reward(choice.get("icon_key", choice.get("id", "")), choice.get("icon_fallback", 12))
	else:
		var art_material := ShaderMaterial.new()
		art_material.shader = BUILD_ICON_ALPHA
		icon.material = art_material
	icon.custom_minimum_size = Vector2(66, 66)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_column.add_child(icon)

	var name_label := Label.new()
	name_label.text = choice["name"]
	name_label.custom_minimum_size.y = 52
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_override("font", SealFrame.TITLE_FONT)
	name_label.add_theme_font_size_override("font_size", 20)
	name_label.add_theme_color_override("font_color", Color("#F0E7FF"))
	text_column.add_child(name_label)

	SealFrame.ornament(text_column)
	if choice.has("rarity"):
		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var badge_style := StyleBoxFlat.new()
		badge_style.bg_color = Color(accent.darkened(0.55), 0.46)
		badge_style.set_border_width_all(1)
		badge_style.border_color = Color(accent, 0.48)
		badge_style.content_margin_left = 12
		badge_style.content_margin_right = 12
		badge.add_theme_stylebox_override("panel", badge_style)
		text_column.add_child(badge)
		var rarity := Label.new()
		rarity.text = choice["rarity"]
		rarity.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rarity.add_theme_font_size_override("font_size", 14)
		rarity.add_theme_color_override("font_color", accent.lightened(0.26))
		badge.add_child(rarity)

	if run_traits.belongs(choice.id) and RunTraits.ORIGINS.has(run_traits.origin):
		var affinity := Label.new()
		affinity.name = "OriginSynergy"
		affinity.text = "Синергия обета"
		affinity.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		affinity.add_theme_font_size_override("font_size", 14)
		var vow_color: Color = RunTraits.ORIGINS[run_traits.origin].color
		affinity.add_theme_color_override("font_color", vow_color)
		text_column.add_child(affinity)

	var detail := Label.new()
	detail.text = choice["description"]
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 15)
	detail.add_theme_color_override("font_color", Color("#D4C7E2"))
	text_column.add_child(detail)

	var fit_content := func() -> void:
		button.custom_minimum_size.y = maxf(280.0, text_column.get_combined_minimum_size().y + 60.0)
	text_column.minimum_size_changed.connect(fit_content)
	fit_content.call()
	fit_reward_grid()


func pick_card(index: int) -> void:
	if not visible or not is_instance_valid(reward_grid) or index < 0 or index >= reward_grid.get_child_count():
		return
	var button := reward_grid.get_child(index) as Button
	if not button.disabled:
		button.pressed.emit()


func close_choice() -> void:
	hide()
	get_tree().paused = false
