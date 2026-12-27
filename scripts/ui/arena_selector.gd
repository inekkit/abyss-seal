extends HBoxContainer

const SealFrame := preload("res://scripts/ui/seal_frame.gd")
const Icons := preload("res://scripts/ui/seal_icons.gd")
const Arena := GameSettings.Arena
const MAPS := [
	{"id": Arena.ABYSS, "title": "Печать Бездны", "hint": "Обходи разломы в скалах",
		"art": preload("res://art/arena/storm-cliffs-hd.png"), "crop": Rect2(0, 0, 900, 310), "tint": Color("#DCABFC")},
	{"id": Arena.GLACIER, "title": "Ледяной кряж", "hint": "На льду герой скользит",
		"art": preload("res://art/arena/glacier/snowfield.png"), "crop": Rect2(410, 0, 486, 168), "tint": Color("#91DEFF")},
]

var buttons: Array[Button] = []
var group := ButtonGroup.new()


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	var label := Label.new()
	label.text = "АРЕНА"
	label.add_theme_font_override("font", SealFrame.TITLE_FONT)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color("#DFCDF0"))
	label.custom_minimum_size.x = 82
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(label)
	for map: Dictionary in MAPS:
		_add_map(map)
	_update_selection()


func _add_map(map: Dictionary) -> void:
	var button := Button.new()
	button.name = "Glacier" if map.id == Arena.GLACIER else "Abyss"
	button.toggle_mode = true
	button.button_group = group
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 76)
	button.accessibility_name = map.title
	button.accessibility_description = map.hint
	button.pressed.connect(_select.bind(map.id))
	buttons.append(button)
	add_child(button)
	SealFrame.dress(button, map.tint)

	var picture := TextureRect.new()
	var crop := AtlasTexture.new()
	crop.atlas = map.art
	crop.region = map.crop
	picture.texture = crop
	picture.name = "Landscape"
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.texture_filter = TEXTURE_FILTER_LINEAR
	picture.position = Vector2(12, 10)
	picture.size = Vector2(162, 56)
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	button.add_child(picture)
	var title := Label.new()
	title.text = map.title
	title.add_theme_font_override("font", SealFrame.TITLE_FONT)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", map.tint)
	title.mouse_filter = MOUSE_FILTER_IGNORE
	button.add_child(title)
	title.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	title.offset_left = 176
	title.offset_right = -48
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var marker := TextureRect.new()
	marker.name = "Selected"
	marker.texture = Icons.menu("diamond")
	marker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	marker.texture_filter = TEXTURE_FILTER_NEAREST
	marker.mouse_filter = MOUSE_FILTER_IGNORE
	button.add_child(marker)
	marker.set_anchors_preset(PRESET_CENTER_RIGHT)
	marker.offset_left = -44
	marker.offset_right = -20
	marker.offset_top = -12
	marker.offset_bottom = 12


func selected_button() -> Button:
	return group.get_pressed_button() as Button


func _select(id: int) -> void:
	if GameSettings.values["arena"] != id and GameSettings.save_settings({"arena": id}) != OK:
		# При ошибке записи выбор всё равно действует в этом сеансе.
		GameSettings.values["arena"] = id
		push_warning("Не удалось сохранить выбор арены.")
	_update_selection()


func _update_selection() -> void:
	for index in buttons.size():
		var active: bool = MAPS[index].id == GameSettings.values["arena"]
		buttons[index].set_pressed_no_signal(active)
		buttons[index].get_node("Selected").visible = active
		buttons[index].get_node("Landscape").modulate = Color.WHITE if active else Color(0.75, 0.75, 0.82)
