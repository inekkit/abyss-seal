extends Control

const ArenaSelector = preload("res://scripts/ui/arena_selector.gd")
const Characters = preload("res://scripts/player/characters.gd")
const Mastery = preload("res://scripts/mastery.gd")
const GAME_SCENE := "res://scenes/main.tscn"
const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const ClassicPortraits = preload("res://scripts/spells/classic_ultimate_cut_in.gd")
const PORTRAIT_SHADER = preload("res://resources/roster_portrait.gdshader")
const ESSENCE_ICON = preload("res://art/ui/seal/essence-shard.png")
const LOCKED_ACCENT := Color("#777184")
const VISIBLE_CARDS := 4
const CARD_WIDTH := 108
const TRACK_MARGIN := 8.0
const NAVIGATION_ART = preload("res://art/ui/seal/carousel-arrow.png")
@onready var layout: Control = $SelectionLayout
@onready var panel: PanelContainer = %MainPanel
@onready var portrait: TextureRect = %CharacterPortrait
@onready var portrait_glow: ShaderMaterial = %PortraitGlow.material
@onready var character_name: Label = %CharacterName
@onready var description: Label = %CharacterDescription
@onready var best_time: Label = %BestTimeLabel
@onready var ability_name: Label = %AbilityName
@onready var ability: Label = %AbilityLabel
@onready var cooldown: Label = %AbilityCooldown
@onready var select_button: Button = %SelectCharacterButton
@onready var play_button: Button = %PlayButton
@onready var back_button: Button = %BackButton
@onready var upgrade_button: Button = %UpgradeButton
@onready var settings_button: Button = %SettingsButton
@onready var previous_character: Button = %PreviousCharacter
@onready var next_character: Button = %NextCharacter
@onready var roster_row: HBoxContainer = %RosterCards
@onready var arenas: ArenaSelector = %ArenaSelector

var preview_index := 0
var selected_index := -1
var classic_artworks: Array[Texture2D] = []
var preview_sprite := AnimatedSprite2D.new()
var preview_bounds := Rect2()
var essence_status: Label
var essence_cost: Label
var portrait_material := ShaderMaterial.new()
var locked_portrait_material := ShaderMaterial.new()
var locked_preview_material := ShaderMaterial.new()
var roster: Array[int] = []
var roster_start := 0
var roster_cards: Array[Button] = []
var roster_slide: Tween


func _ready() -> void:
	ArcaneAudio.set_run_context(false)
	var sheet := ClassicPortraits.PORTRAITS.get_image()
	for kind in Characters.available():
		var region := ClassicPortraits.portrait_for(kind).region
		classic_artworks.append(ImageTexture.create_from_image(sheet.get_region(Rect2i(region))))
	portrait_material.shader = PORTRAIT_SHADER
	locked_portrait_material.shader = PORTRAIT_SHADER
	locked_portrait_material.set_shader_parameter("locked", true)
	locked_preview_material.shader = PORTRAIT_SHADER
	locked_preview_material.set_shader_parameter("locked", true)
	locked_preview_material.set_shader_parameter("feather_edges", false)
	_style_navigation_arrow(previous_character, true)
	_style_navigation_arrow(next_character, false)
	previous_character.pressed.connect(_step_character.bind(-1))
	next_character.pressed.connect(_step_character.bind(1))
	preview_sprite.centered = false
	preview_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.add_child(preview_sprite)
	portrait.resized.connect(_layout_preview)
	select_button.set_meta(&"audio_cue", &"")
	select_button.pressed.connect(_on_select_pressed)
	play_button.pressed.connect(_on_play_pressed)
	back_button.pressed.connect(_on_back_pressed)
	settings_button.pressed.connect(GameSettings.open_menu.bind(self, layout, settings_button))
	upgrade_button.pressed.connect(GameSettings.open_overlay.bind(self, layout, upgrade_button, "res://scenes/main_menu/mastery_menu.tscn"))
	layout.visibility_changed.connect(func() -> void:
		if layout.is_visible_in_tree() and roster.has(preview_index):
			_show_character(preview_index)
	)

	arenas.group.pressed.connect(func(_button: BaseButton) -> void: _connect_arena_focus())
	build_essence_header()
	GameSettings.input_device_changed.connect(refresh_character_hint)
	Achievements.progress_reset.connect(_restore_selection)
	_refresh_roster()
	var title: Label = panel.get_node("Padding/Content/Header/TitleLabel")
	title.add_theme_font_override("font", SealFrame.TITLE_FONT)
	SealFrame.border(panel)
	var content: VBoxContainer = panel.get_node("Padding/Content")
	SealFrame.ornament(content)
	content.move_child(content.get_child(-1), 1)
	character_name.add_theme_font_override("font", SealFrame.TITLE_FONT)
	ability_name.add_theme_font_override("font", SealFrame.TITLE_FONT)
	for button in [back_button, upgrade_button, settings_button, select_button, play_button]:
		SealFrame.dress(button, SealFrame.VIOLET, button == play_button, true)
		var inset: StyleBox = button.get_theme_stylebox("normal")
		inset.set_content_margin(SIDE_LEFT, 24.0)
		inset.set_content_margin(SIDE_RIGHT, 24.0)
		button.add_theme_font_size_override("font_size", 18)
		button.add_theme_constant_override("icon_max_width", 20)
		button.add_theme_constant_override("h_separation", 8)
	var footer_icons := {upgrade_button: "mastery", settings_button: "settings", play_button: "play"}
	for button in footer_icons:
		button.icon = SealIcons.menu(footer_icons[button])
	layout.resized.connect(_fit_panel)
	_fit_panel()
	_focused_roster_card().grab_focus()


func _input(event: InputEvent) -> void:
	if not layout.is_visible_in_tree() or event.is_echo():
		return
	if event.is_action_pressed("menu_tab_previous"):
		get_viewport().set_input_as_handled()
		_step_character(-1)
		return
	if event.is_action_pressed("menu_tab_next"):
		get_viewport().set_input_as_handled()
		_step_character(1)
		return
	if get_viewport().gui_get_focus_owner() not in roster_cards:
		return
	if event.is_action_pressed("ui_left"):
		get_viewport().set_input_as_handled()
		_step_character(-1)
	elif event.is_action_pressed("ui_right"):
		get_viewport().set_input_as_handled()
		_step_character(1)


func _unhandled_input(event: InputEvent) -> void:
	if layout.visible and event.is_action_pressed("ui_cancel"):
		ArcaneAudio.play_ui(&"ui_back", 2)
		get_viewport().set_input_as_handled()
		_on_back_pressed()


func _fit_panel() -> void:
	var minimum := panel.custom_minimum_size
	var available := (layout.size - Vector2(32, 32)).max(Vector2.ONE)
	var factor := minf(1.0, minf(available.x / minimum.x, available.y / minimum.y))
	panel.size = minimum
	panel.scale = Vector2.ONE * factor
	panel.position = ((layout.size - minimum * factor) * 0.5).round()


func _style_navigation_arrow(button: Button, flip: bool) -> void:
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, empty)
	var icon := TextureRect.new()
	icon.name = "NavigationArt"
	icon.texture = NAVIGATION_ART
	icon.flip_h = flip
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GameSettings.watch_ui_highlight(button, _update_navigation_arrow.bind(button))
	button.button_down.connect(_update_navigation_arrow.bind(button))
	button.button_up.connect(_update_navigation_arrow.bind(button))


func _update_navigation_arrow(button: Button) -> void:
	var icon: TextureRect = button.get_node("NavigationArt")
	icon.pivot_offset = icon.size * 0.5
	icon.scale = Vector2.ONE * (0.91 if button.button_pressed and not button.disabled else 1.0)
	if button.disabled:
		icon.self_modulate = Color(0.62, 0.51, 0.75, 0.37)
	elif GameSettings.ui_highlighted(button):
		icon.self_modulate = Color(1.10, 0.99, 1.16)
	else:
		icon.self_modulate = Color.WHITE


func _create_roster_cards() -> void:
	for holder in roster_row.get_children():
		roster_row.remove_child(holder)
		holder.queue_free()
	roster_cards.clear()
	for index in range(roster.size()):
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(CARD_WIDTH, 256)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		roster_row.add_child(holder)
		var card := Button.new()
		card.toggle_mode = true
		holder.add_child(card)
		card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card.pressed.connect(_select_roster_card.bind(index))
		var frame := SealFrame.dress(card, SealFrame.VIOLET, false, false, null, true)
		frame.name = "CardFrame"

		var art := TextureRect.new()
		art.name = "Artwork"
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(art)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art.offset_left = 7
		art.offset_top = 10
		art.offset_right = -7
		art.offset_bottom = -47

		var caption := Label.new()
		caption.name = "Caption"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caption.add_theme_font_override("font", SealFrame.TITLE_FONT)
		caption.add_theme_font_size_override("font_size", 16)
		card.add_child(caption)
		caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		caption.offset_left = 8
		caption.offset_right = -8
		caption.offset_top = -63
		caption.offset_bottom = -15
		roster_cards.append(card)


func build_essence_header() -> void:
	var header := panel.get_node("Padding/Content/Header") as HBoxContainer
	var slot := header.get_node("HeaderSpacer") as Control
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	row.custom_minimum_size.x = 236.0
	header.add_child(row)
	header.move_child(row, 0)
	slot.custom_minimum_size.x = 120.0
	header.move_child(slot, header.get_child_count() - 2)
	var icon := TextureRect.new()
	icon.texture = ESSENCE_ICON
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(20, 28)
	row.add_child(icon)
	var summary := VBoxContainer.new()
	row.add_child(summary)
	essence_status = Label.new()
	essence_status.add_theme_color_override("font_color", Color("#FBD8A2"))
	summary.add_child(essence_status)
	essence_cost = Label.new()
	essence_cost.add_theme_font_size_override("font_size", 13)
	summary.add_child(essence_cost)


func refresh_character_hint() -> void:
	if roster.has(preview_index):
		_show_character(preview_index)


func _refresh_roster() -> void:
	selected_index = -1
	roster = Characters.available()
	roster_start = 0
	_create_roster_cards()
	_restore_selection()
	_position_roster(false)


func _restore_selection() -> void:
	var equipped: int = GameSettings.values["classic_character"]
	selected_index = equipped if Mastery.character_unlocked(equipped) else Characters.Kind.ARCANIST
	Characters.selected = selected_index
	_show_character(selected_index)


func _last_roster_start() -> int:
	return maxi(0, roster.size() - VISIBLE_CARDS)


func _select_roster_card(slot: int) -> void:
	_select_character(roster[slot])


func _focused_roster_card() -> Button:
	return roster_cards[roster.find(preview_index)]


func _step_character(direction: int) -> void:
	if roster.is_empty():
		return
	if roster.size() <= VISIBLE_CARDS:
		_show_character(roster[posmod(roster.find(preview_index) + direction, roster.size())])
		_focused_roster_card().grab_focus()
		return
	var start := clampi(roster_start + direction, 0, _last_roster_start())
	if start == roster_start:
		return
	var had_card_focus := get_viewport().gui_get_focus_owner() in roster_cards
	roster_start = start
	var revealed_slot := start + (VISIBLE_CARDS - 1 if direction > 0 else 0)
	_show_character(roster[revealed_slot])
	_position_roster(true)
	if had_card_focus:
		_focused_roster_card().grab_focus()


func _position_roster(animated: bool) -> void:
	if roster_slide != null and roster_slide.is_valid():
		roster_slide.kill()
	var stride := CARD_WIDTH + roster_row.get_theme_constant("separation")
	var destination := TRACK_MARGIN - float(roster_start * stride)
	if not animated or is_equal_approx(roster_row.position.x, destination):
		roster_row.position.x = destination
		return
	var travel := absf(roster_row.position.x - destination) / stride
	roster_slide = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	roster_slide.tween_property(roster_row, "position:x", destination, 0.28 * clampf(travel, 0.55, 1.4))


func _update_roster_cards() -> void:
	for slot in range(roster_cards.size()):
		var card := roster_cards[slot]
		var kind := roster[slot]
		var in_view := slot >= roster_start and slot < roster_start + VISIBLE_CARDS
		card.focus_mode = Control.FOCUS_ALL if in_view else Control.FOCUS_NONE
		card.mouse_filter = Control.MOUSE_FILTER_STOP if in_view else Control.MOUSE_FILTER_IGNORE
		var profile := Characters.profile_for(kind)
		var caption: Label = card.get_node("Caption")
		caption.text = profile["name"]
		card.accessibility_name = caption.text
		card.set_pressed_no_signal(kind == preview_index)
		var frame: Control = card.get_node("CardFrame")
		var art: TextureRect = card.get_node("Artwork")
		art.texture = classic_artworks[kind]
		var unlocked := Mastery.character_unlocked(kind)
		art.material = portrait_material if unlocked else locked_portrait_material
		frame.set("accent", profile["color"] if unlocked else LOCKED_ACCENT)
		frame.queue_redraw()
		caption.modulate = Color.WHITE if unlocked else Color("#A39AAE")
		if not unlocked:
			card.accessibility_name += " · Закрыт"

	var has_more := _last_roster_start() > 0
	for arrow in [previous_character, next_character]:
		arrow.visible = has_more
		var disabled := roster_start == (0 if arrow == previous_character else _last_roster_start())
		if disabled and arrow.has_focus():
			_focused_roster_card().grab_focus()
		arrow.disabled = disabled
		_update_navigation_arrow(arrow)
	%CharacterPage.text = "%d–%d / %d" % [roster_start + 1, mini(roster_start + VISIBLE_CARDS, roster.size()), roster.size()]


func _show_character(index: int) -> void:
	var position_in_roster := roster.find(index)
	if position_in_roster < 0:
		return
	var previous_start := roster_start
	roster_start = clampi(roster_start, maxi(0, position_in_roster - VISIBLE_CARDS + 1), mini(position_in_roster, _last_roster_start()))
	if previous_start != roster_start:
		_position_roster(false)
	preview_index = index
	_update_roster_cards()
	var kind := index
	var character := Characters.profile_for(kind)
	var unlocked := Mastery.character_unlocked(kind)
	character_name.text = character["name"]
	character_name.add_theme_color_override("font_color", character["color"] if unlocked else Color("#D2C8D9"))
	description.text = character["description"]
	ability_name.text = character["ability"]
	ability.text = character["effect"]
	cooldown.text = "%s · Перезарядка %d сек." % [GameSettings.ability_hint(), int(character["cooldown"])]
	_show_gameplay_preview(kind, character["tint"])
	preview_sprite.material = null if unlocked else locked_preview_material
	%CharacterInfoScroll.set_deferred("scroll_vertical", 0)
	portrait_glow.set_shader_parameter("accent", character["color"] if unlocked else LOCKED_ACCENT)
	best_time.visible = index == Characters.Kind.ARCANIST
	if best_time.visible:
		var seconds: int = Achievements.stat("arcanist_seconds")
		best_time.text = "Лучшее время · %02d:%02d" % [floori(seconds / 60.0), seconds % 60]
	essence_status.text = "Эссенция · %d" % Mastery.balance
	var missing := maxi(0, Mastery.CHARACTER_COST - Mastery.balance)
	essence_cost.text = "" if unlocked else ("%d · Не хватает %d" % [Mastery.CHARACTER_COST, missing] if missing > 0 else "Цена · %d" % Mastery.CHARACTER_COST)
	essence_cost.add_theme_color_override("font_color", Color("#FF8A99") if missing > 0 else Color("#D3BDE8"))
	var selected := unlocked and kind == selected_index
	select_button.visible = not unlocked
	select_button.disabled = unlocked or Mastery.balance < Mastery.CHARACTER_COST
	select_button.set_meta(&"audio_denied", &"ui_locked" if unlocked else &"purchase_denied")
	select_button.text = ("Выбран" if selected else "Выбрать") if unlocked else "Открыть · %d" % Mastery.CHARACTER_COST
	select_button.icon = null if unlocked else ESSENCE_ICON
	select_button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	select_button.alignment = HORIZONTAL_ALIGNMENT_CENTER if unlocked else HORIZONTAL_ALIGNMENT_RIGHT
	select_button.accessibility_description = "" if unlocked else "Цена: %d эссенции" % Mastery.CHARACTER_COST
	play_button.disabled = not selected or not unlocked
	_connect_arena_focus()


func _connect_arena_focus() -> void:
	var next := play_button if not play_button.disabled else (settings_button if select_button.disabled else select_button)
	var active := arenas.selected_button()
	for card in roster_cards + [previous_character, next_character]:
		card.focus_neighbor_bottom = card.get_path_to(active)
	for button in arenas.buttons:
		button.focus_neighbor_top = button.get_path_to(_focused_roster_card())
		button.focus_neighbor_bottom = button.get_path_to(next)
	for button in [upgrade_button, settings_button, select_button, play_button]:
		button.focus_neighbor_top = button.get_path_to(active)


func _show_gameplay_preview(kind: int, tint: Color) -> void:
	var frames := Characters.frames_for(kind)
	var animation := &"idle"
	preview_sprite.sprite_frames = frames
	preview_sprite.self_modulate = tint
	preview_bounds = Rect2()
	for frame in range(frames.get_frame_count(animation)):
		var texture := frames.get_frame_texture(animation, frame)
		var image := texture.get_image()
		if texture is AtlasTexture:
			image = texture.atlas.get_image().get_region(Rect2i(texture.region))
		var used := Rect2(image.get_used_rect())
		if used.has_area():
			preview_bounds = preview_bounds.merge(used) if preview_bounds.has_area() else used
	preview_sprite.play(animation)
	_layout_preview()


func _layout_preview() -> void:
	if not preview_bounds.has_area() or portrait.size.x <= 20:
		return
	var ratio := minf((portrait.size.x - 22.0) / preview_bounds.size.x, portrait.size.y * 0.65 / preview_bounds.size.y)
	var anchor := portrait.size * Vector2(0.5, 0.82)
	# Привязываем изображение к нижней границе всех кадров, чтобы герой не подпрыгивал при смене кадра.
	var feet := Vector2(preview_bounds.get_center().x, preview_bounds.end.y)
	preview_sprite.scale = Vector2.ONE * ratio
	preview_sprite.position = (anchor - feet * ratio).round()


func _on_select_pressed() -> void:
	var kind := preview_index
	if not Mastery.character_unlocked(kind):
		var result := Mastery.unlock_character(kind)
		ArcaneAudio.play_ui(&"character_unlock" if result == OK else &"purchase_denied", 3)
		if result == OK:
			_select_character(kind)
			play_button.grab_focus()
		else:
			_show_character(kind)
			if result != ERR_UNAVAILABLE:
				best_time.text = "Не удалось сохранить покупку"
				best_time.show()
		return
	ArcaneAudio.play_ui(&"ui_confirm", 3)
	_select_character(kind)


func _select_character(kind: int) -> void:
	if selected_index != kind and Mastery.character_unlocked(kind):
		selected_index = kind
		Characters.selected = kind
		if GameSettings.save_settings({"classic_character": kind}) != OK:
			push_warning("Не удалось сохранить выбранного персонажа.")
	_show_character(kind)


func _on_play_pressed() -> void:
	if play_button.disabled or not Mastery.character_unlocked(selected_index):
		return
	Characters.selected = selected_index
	get_tree().change_scene_to_file(GAME_SCENE)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
