extends VBoxContainer

signal close_requested

const Characters = preload("res://scripts/player/characters.gd")
const ArenaBoss = preload("res://scripts/enemies/arena_boss.gd")
const PLAYER_SCENE = preload("res://scenes/player/player.tscn")
const Roster = preload("res://scripts/enemies/abyss_roster.gd")
const ENTRIES := [
	[ArenaBoss.FORGE_NAME, "Боссы", preload("res://scenes/enemies/boss.tscn")],
	[ArenaBoss.ECLIPSE_NAME, "Боссы", preload("res://scenes/enemies/bosses/boss.tscn")],
	["Пепельный страж", "Мобы", preload("res://scenes/enemies/enemy.tscn")],
	["Призрачный стрелок", "Мобы", preload("res://scenes/enemies/ranged_enemy.tscn")],
	["Сумеречный слайм · Синий", "Мобы", preload("res://scenes/enemies/slime.tscn")],
	["Сумеречный слайм · Зелёный", "Мобы", preload("res://scenes/enemies/slime_green.tscn")],
	["Сумеречный слайм · Красный", "Мобы", preload("res://scenes/enemies/slime_red.tscn")],
	["Маг пламени", "Мобы", preload("res://scenes/quests/mobs/wandering_mob.tscn")],
	["Маг инея", "Мобы", preload("res://scenes/quests/mobs/wandering_mob_2.tscn")],
	["Маг Бездны", "Мобы", preload("res://scenes/quests/mobs/wandering_mob_3.tscn")],
]
const ANIMATION_NAMES := {
	"idle": "Покой", "walk": "Ходьба", "walk_alt": "Ходьба 2", "move": "Движение", "run": "Бег",
	"attack": "Атака 1", "attack_2": "Атака 2", "atack_2": "Атака 2", "attack_3": "Атака 3",
	"run_attack": "Атака на бегу", "jump": "Прыжок", "hurt": "Ранение", "death": "Гибель",
	"windup": "Подготовка рывка", "recover": "После рывка", "release": "Призыв",
	"cast": "Замах / подготовка", "strike": "Удар / выпуск заклинания", "protect": "Защита",
	"attack_mace": "Удар кистенём", "attack_spin": "Круговой взмах", "ice_cast": "Ледяное заклинание",
	"spear_throw": "Бросок копья", "at_field": "A.T. Field", "berserk": "Берсерк", "beast_mode": "Режим зверя",
	"showcase": "Вспышка Шидзуку", "raise": "Восстань", "overload": "Перегрузка контура", "ice_ultimate": "Ледяное пробуждение", "oni_awaken": "Пробуждение они", "revive": "Возвращение", "dash": "Рывок",
}

var show_back := true
var codex_view := false
var stage_art: Texture2D
var preview_idle := false
var entries: Array[Array] = []
var filtered: Array[Array] = []
var categories := OptionButton.new()
var creatures := OptionButton.new()
var motions: OptionButton
var sprite := AnimatedSprite2D.new()
var stage := PanelContainer.new()
var stage_center := Control.new()
var play_button: Button
var progress: Label
var frame_slider: HSlider
var caption: Label
var active_animation: StringName
var closed_bounds := {}
var animation_choices: Array[StringName] = []


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	categories.name = "Categories"
	creatures.name = "Creatures"
	for title in ["Персонажи", "Боссы", "Мобы"]:
		categories.add_item(title)
	for index in Characters.available():
		var profile := Characters.profile_for(index)
		entries.append([profile["name"], "Персонажи", PLAYER_SCENE, profile["tint"], index])
	entries.append_array(ENTRIES)
	for index in Roster.NAMES.size():
		entries.append([Roster.NAMES[index], "Мобы", Roster.SCENES[index]])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	var fields: Array[OptionButton] = [categories, creatures]
	if not codex_view:
		motions = OptionButton.new()
		motions.name = "Animations"
		fields.append(motions)
	for field in fields:
		field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		field.custom_minimum_size = Vector2(160, 39)
		row.add_child(field)
		GameSettings.use_navigation_focus_style(field)

	stage.custom_minimum_size = Vector2(690, 252)
	var style := stage.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	style.bg_color = Color("#101329")
	stage.add_theme_stylebox_override("panel", style)
	stage.clip_contents = true
	add_child(stage)
	stage.add_child(stage_center)
	var backdrop: Control
	if stage_art != null:
		var image := TextureRect.new()
		image.texture = stage_art
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		backdrop = image
	else:
		var color := ColorRect.new()
		var material := ShaderMaterial.new()
		material.shader = preload("res://resources/main_menu_background.gdshader")
		color.material = material
		backdrop = color
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_center.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_center.resized.connect(_position_preview)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	stage_center.add_child(sprite)

	if codex_view:
		caption = Label.new()
		caption.name = "CreatureCaption"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.add_theme_font_override("font", preload("res://resources/seal_title_font.tres"))
		caption.add_theme_font_size_override("font_size", 23)
		caption.add_theme_color_override("font_color", Color("#E8D5FA"))
		add_child(caption)
	else:
		_add_playback()

	categories.item_selected.connect(_filter)
	creatures.item_selected.connect(_select_creature)
	_filter(0)


func _add_playback() -> void:
	var playback := HBoxContainer.new()
	playback.add_theme_constant_override("separation", 12)
	add_child(playback)
	play_button = Button.new()
	progress = Label.new()
	frame_slider = HSlider.new()
	play_button.text = "Пауза"
	play_button.custom_minimum_size = Vector2(110, 38)
	playback.add_child(play_button)
	GameSettings.use_navigation_focus_style(play_button)
	frame_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame_slider.step = 1
	playback.add_child(frame_slider)
	progress.custom_minimum_size.x = 110
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	playback.add_child(progress)
	if show_back:
		var back := Button.new()
		back.text = "Назад"
		back.custom_minimum_size = Vector2(100, 38)
		back.pressed.connect(close_requested.emit)
		playback.add_child(back)
		GameSettings.use_navigation_focus_style(back)

	motions.item_selected.connect(_select_animation)
	sprite.frame_changed.connect(_update_frame)
	sprite.animation_finished.connect(func() -> void: play_button.text = "Повторить")
	play_button.pressed.connect(_toggle_play)
	frame_slider.value_changed.connect(_scrub)
	visibility_changed.connect(_on_visibility_changed)


func _filter(category: int) -> void:
	filtered.clear()
	creatures.clear()
	for entry in entries:
		if entry[1] == categories.get_item_text(category):
			filtered.append(entry)
			creatures.add_item(entry[0])
	creatures.select(0)
	_select_creature(0)


func _select_creature(index: int) -> void:
	var entry := filtered[index]
	var model: Node = entry[2].instantiate()
	var animated := model.find_children("*", "AnimatedSprite2D", true, false)
	sprite.sprite_frames = (animated.front() as AnimatedSprite2D).sprite_frames
	if entry.size() > 4:
		var frames := Characters.frames_for(entry[4], entry[5] if entry.size() > 5 else -1)
		if frames != null:
			sprite.sprite_frames = frames
	sprite.self_modulate = entry[3] if entry.size() > 3 else Color.WHITE
	model.free()
	if codex_view:
		caption.text = entry[0]
		var variant := Roster.SCENES.find(entry[2])
		if variant >= 0:
			caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			caption.text += "\n" + Roster.HINTS[variant]
		caption.add_theme_font_size_override("font_size", 17 if variant >= 0 else 23)
		var animation := &"idle" if sprite.sprite_frames.has_animation(&"idle") else &"walk"
		if not sprite.sprite_frames.has_animation(animation):
			animation = sprite.sprite_frames.get_animation_names()[0]
		active_animation = animation
		preview_idle = entry[1] == "Персонажи" or variant >= 0
		sprite.stop()
		sprite.animation = animation
		sprite.set_frame_and_progress(0, 0.0)
		if preview_idle:
			sprite.play(animation)
		_position_preview()
		return
	motions.clear()
	animation_choices.clear()
	for animation in sprite.sprite_frames.get_animation_names():
		if sprite.sprite_frames.get_frame_count(animation) > 0:
			animation_choices.append(animation)
			motions.add_item(ANIMATION_NAMES.get(animation, animation))
	var preferred := animation_choices.find(&"idle")
	if preferred < 0:
		preferred = animation_choices.find(&"walk")
	motions.select(maxi(preferred, 0))
	_select_animation(motions.selected)


func _select_animation(index: int) -> void:
	active_animation = animation_choices[index]
	frame_slider.max_value = sprite.sprite_frames.get_frame_count(active_animation) - 1
	sprite.stop()
	_position_preview()
	sprite.play(active_animation)
	play_button.text = "Пауза"
	_update_frame()


func _position_preview() -> void:
	if sprite.sprite_frames == null or active_animation == &"" or not sprite.sprite_frames.has_animation(active_animation):
		return
	var key := "%d/%s/%s" % [sprite.sprite_frames.get_instance_id(), active_animation, preview_idle]
	if not closed_bounds.has(key):
		var bounds := Rect2()
		var count := 1 if codex_view and not preview_idle else sprite.sprite_frames.get_frame_count(active_animation)
		for index in range(count):
			var texture := sprite.sprite_frames.get_frame_texture(active_animation, index)
			var image := texture.get_image()
			if texture is AtlasTexture and image.get_size() == Vector2i(texture.atlas.get_size()):
				image = image.get_region(Rect2i(texture.region))
			var used := Rect2(image.get_used_rect())
			if used.has_area():
				bounds = used if not bounds.has_area() else bounds.merge(used)
		closed_bounds[key] = bounds
	var size: Rect2 = closed_bounds[key]
	if not size.has_area():
		return
	var height := stage_center.size.y * 0.64 if codex_view else 175.0
	var scale_factor := clampf(floorf(minf(440.0 / size.size.x, height / size.size.y)), 1.0, 5.0)
	sprite.scale = Vector2.ONE * scale_factor
	if codex_view:
		sprite.offset = -Vector2(size.get_center().x, size.end.y)
		sprite.position = (stage_center.size * Vector2(0.5, 0.83)).round()
	else:
		sprite.offset = -size.get_center()
		sprite.position = (stage_center.size * 0.5).round()


func _toggle_play() -> void:
	if sprite.is_playing():
		sprite.pause()
		play_button.text = "Продолжить"
	else:
		if sprite.frame >= int(frame_slider.max_value):
			sprite.set_frame_and_progress(0, 0.0)
		sprite.play(active_animation)
		play_button.text = "Пауза"


func _scrub(value: float) -> void:
	sprite.pause()
	sprite.set_frame_and_progress(roundi(value), 0.0)
	play_button.text = "Продолжить"
	_update_frame()


func _update_frame() -> void:
	frame_slider.set_value_no_signal(sprite.frame)
	progress.text = "Кадр %d / %d" % [sprite.frame + 1, int(frame_slider.max_value) + 1]


func _on_visibility_changed() -> void:
	if not is_visible_in_tree() and sprite.is_playing():
		sprite.pause()
		play_button.text = "Продолжить"
