extends Node

signal input_device_changed
signal ui_input_mode_changed
signal settings_saved

const ABILITY_BUTTON := "E / Y / △"
const CHEST_BUTTON := "F / X / □"

enum AimMode { AUTO, MOUSE_CLICK, MOUSE_AUTO }
enum Arena { ABYSS, GLACIER }

const SAVE_PATH := "user://settings.cfg"
const Characters = preload("res://scripts/player/characters.gd")
const DEFAULTS := {
	"fullscreen": true,
	"screen_flashes": true,
	"ultimate_cut_ins": true,
	"damage_markers": true,
	"hit_effects": 2,
	"trial_panel": true,
	"aim_mode": AimMode.AUTO,
	"classic_character": 0,
	"arena": Arena.ABYSS,
	"tutorial_seen": false,
	"music_volume": 80,
	"ui_volume": 78,
	"sfx_volume": 90,
}

var values: Dictionary = DEFAULTS.duplicate()
var active_pad := -1
const CURSOR_IDLE_TIME := 2.6
var cursor_idle := 0.0
var tutorial_active := false
var tutorial_offered := false
var held_axes := {}
var ui_uses_pointer := true
const UI_NAVIGATION := [&"ui_left", &"ui_right", &"ui_up", &"ui_down", &"ui_focus_next", &"ui_focus_prev", &"ui_accept", &"ui_cancel", &"pause_game"]


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.relative.is_zero_approx():
			return
		wake_cursor()
	elif event is InputEventMouseButton and event.pressed:
		wake_cursor()
	elif event is InputEventJoypadMotion:
		if event.axis not in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
			return
		# Удерживаемый стик не должен перехватывать управление после движения мыши.
		var axis := Vector2i(event.device, event.axis)
		if absf(event.axis_value) < 0.30:
			held_axes.erase(axis)
		if absf(event.axis_value) < 0.45 or held_axes.get(axis, 0) == signf(event.axis_value):
			return
		held_axes[axis] = signf(event.axis_value)
	update_ui_input_mode(event)
	if (event is InputEventJoypadButton and event.pressed) or event is InputEventJoypadMotion:
		set_active_pad(event.device)
	elif event is InputEventMouseMotion or (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed):
		set_active_pad(-1)


func set_active_pad(device: int) -> void:
	if active_pad == device:
		return
	active_pad = device
	if device >= 0:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	else:
		wake_cursor()
	input_device_changed.emit()


func wake_cursor() -> void:
	cursor_idle = 0.0
	if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(delta: float) -> void:
	if active_pad >= 0:
		return
	# Таймер действует только на арене. Пауза, выбор награды и настройки его сбрасывают.
	var scene := get_tree().current_scene
	if get_tree().paused or scene == null or scene.scene_file_path != "res://scenes/main.tscn":
		wake_cursor()
		return
	cursor_idle += delta
	if cursor_idle >= CURSOR_IDLE_TIME and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func on_joy_connection(device: int, connected: bool) -> void:
	if connected:
		set_active_pad(device)
	else:
		for axis in held_axes.keys():
			if axis.x == device:
				held_axes.erase(axis)
		if active_pad == device:
			set_active_pad(-1)


func pad_family(name: String, guid: String) -> String:
	var device := name.to_lower()
	var id := guid.to_lower()
	if "playstation" in device or "dualshock" in device or "dualsense" in device or "ps4" in device or "ps5" in device or "4c05" in id:
		return "playstation"
	if "nintendo" in device or "switch" in device or "joy-con" in device or "7e05" in id:
		return "nintendo"
	if "xbox" in device or "xinput" in device or "microsoft" in device or "5e04" in id:
		return "xbox"
	return "generic"


func action_pad_hint(action: StringName) -> String:
	if active_pad < 0:
		return ""
	var family := pad_family(Input.get_joy_name(active_pad), Input.get_joy_guid(active_pad))
	var labels: Array = {
		"playstation": ["×", "○", "□", "△"],
		"nintendo": ["B", "A", "Y", "X"],
		"xbox": ["A", "B", "X", "Y"],
		"generic": ["Нижняя кнопка", "Правая кнопка", "Левая кнопка", "Верхняя кнопка"],
	}[family]
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton and event.button_index >= 0 and event.button_index <= 3:
			return labels[event.button_index]
	return ""


func hit_effect_strength() -> float:
	return [0.0, 0.45, 1.0][clampi(int(values.get("hit_effects", 2)), 0, 2)]


func ability_hint() -> String:
	return "E" if active_pad < 0 else action_pad_hint(&"character_ability")


func reward_hint(card_count: int = 3) -> String:
	if active_pad < 0:
		var numbers := "1–%d · " % card_count if card_count > 1 else "1 · "
		return "Стрелки · выбор     " + numbers + "ЛКМ / Enter · подтвердить"
	var confirm := action_pad_hint(&"ui_accept")
	var has_dpad := InputMap.action_get_events(&"ui_left").any(func(event: InputEvent) -> bool:
		return event is InputEventJoypadButton and event.button_index == JOY_BUTTON_DPAD_LEFT
	)
	var navigation := "Крестовина · выбор" if has_dpad else "Выбор карточки"
	return navigation + ("     %s · подтвердить" % confirm if not confirm.is_empty() else "")


func update_ui_input_mode(event: InputEvent) -> void:
	var pointer := ui_uses_pointer
	if (event is InputEventMouseMotion and not event.relative.is_zero_approx()) or (event is InputEventMouseButton and event.pressed):
		pointer = true
	elif event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		for action in UI_NAVIGATION:
			if event.is_action_pressed(action):
				pointer = false
				break
	if pointer != ui_uses_pointer:
		ui_uses_pointer = pointer
		ui_input_mode_changed.emit()


func ui_highlighted(control: Control) -> bool:
	if not control.is_visible_in_tree():
		return false
	if control is BaseButton:
		if control.disabled:
			return false
		return control.is_hovered() if ui_uses_pointer else control.has_focus()
	if not ui_uses_pointer:
		return control.has_focus()
	var hovered := control.get_viewport().gui_get_hovered_control()
	return hovered != null and (hovered == control or control.is_ancestor_of(hovered))


func watch_ui_highlight(control: Control, update: Callable) -> void:
	var instance := control.get_instance_id()
	var schedule := func() -> void:
		_refresh_ui_highlight.call_deferred(instance, update)
	control.mouse_entered.connect(schedule)
	control.mouse_exited.connect(schedule)
	control.focus_entered.connect(schedule)
	control.focus_exited.connect(schedule)
	watch_ui_mode(control, schedule)
	update.call()


func _refresh_ui_highlight(instance: int, update: Callable) -> void:
	var control := instance_from_id(instance) as Control
	if is_instance_valid(control) and control.is_inside_tree() and update.is_valid():
		update.call()


func watch_ui_mode(control: Control, update: Callable) -> void:
	var refresh := func() -> void: update.call()
	ui_input_mode_changed.connect(refresh)
	control.tree_exiting.connect(func() -> void:
		ui_input_mode_changed.disconnect(refresh)
	, CONNECT_ONE_SHOT)


func use_navigation_focus_style(control: Control, style_name: StringName = &"focus") -> void:
	var focus_style := control.get_theme_stylebox(style_name)
	var empty := StyleBoxEmpty.new()
	var update := func() -> void:
		control.add_theme_stylebox_override(style_name, empty if ui_uses_pointer else focus_style)
	watch_ui_mode(control, update)
	update.call()


func chest_button_hint() -> String:
	if active_pad < 0:
		return "F"
	var pad_name := Input.get_joy_name(active_pad).to_lower()
	if "dual" in pad_name or "playstation" in pad_name or "sony" in pad_name or "ps4" in pad_name or "ps5" in pad_name:
		return "□"
	return "X"


func current_aim_mode() -> int:
	return AimMode.AUTO if active_pad >= 0 or tutorial_active else values["aim_mode"]


func altar_button_hint() -> String:
	if active_pad >= 0:
		return "R1" if chest_button_hint() == "□" else "RB"
	return "F"


func potion_button_hint() -> String:
	return "Q" if active_pad < 0 else ("L1" if chest_button_hint() == "□" else "LB")


func _ready() -> void:
	# При первом открытии проекта Godot читает тему раньше импорта шрифта и текстур. Поэтому подключаем их при запуске.
	var interface_theme: Theme = preload("res://resources/arcane_theme.tres")
	interface_theme.default_font = preload("res://resources/seal_runic.ttf")
	interface_theme.set_icon(&"arrow", &"OptionButton", preload("res://resources/seal_dropdown.svg"))
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(on_joy_connection)
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		for key in DEFAULTS:
			var value: Variant = config.get_value("settings", key, DEFAULTS[key])
			if typeof(value) == typeof(DEFAULTS[key]):
				values[key] = value
		if not config.has_section_key("settings", "aim_mode") and config.get_value("settings", "manual_aim", false) == true:
			values["aim_mode"] = AimMode.MOUSE_CLICK
		values["aim_mode"] = clampi(values["aim_mode"], AimMode.AUTO, AimMode.MOUSE_AUTO)
		if values["arena"] not in Arena.values():
			values["arena"] = Arena.ABYSS
	if not config.has_section_key("settings", "tutorial_seen"):
		values["tutorial_seen"] = FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists("user://mastery.cfg")
	_apply_display()
	var pads := Input.get_connected_joypads()
	if not pads.is_empty():
		set_active_pad(pads[0])


func start_tutorial() -> void:
	if tutorial_active:
		return
	tutorial_active = true
	tutorial_offered = true
	Characters.selected = Characters.Kind.ARCANIST
	if get_tree().change_scene_to_file("res://scenes/main.tscn") != OK:
		tutorial_active = false


func save_settings(updated: Dictionary) -> Error:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	if config.has_section_key("settings", "altar_key"):
		config.erase_section_key("settings", "altar_key")
	for key in DEFAULTS:
		config.set_value("settings", key, updated.get(key, values[key]))
	var error := config.save(SAVE_PATH)
	if error == OK:
		for key in DEFAULTS:
			if updated.has(key):
				values[key] = updated[key]
		_apply_display()
		var audio := get_node_or_null("/root/ArcaneAudio")
		if audio != null:
			audio.apply_volumes(values)
		settings_saved.emit()
	return error


func _apply_display() -> void:
	Engine.max_fps = 0
	if DisplayServer.get_name() == "headless":
		return

	var window := get_window()
	if values["fullscreen"] and window.mode != Window.MODE_FULLSCREEN:
		window.mode = Window.MODE_FULLSCREEN
	elif not values["fullscreen"] and window.mode != Window.MODE_WINDOWED:
		window.mode = Window.MODE_WINDOWED
		window.borderless = false
		var usable := DisplayServer.screen_get_usable_rect(window.current_screen)
		window.size = Vector2i(1280, 720).min(usable.size * 9 / 10)
		window.position = usable.position + (usable.size - window.size) / 2


func open_menu(host: Control, content: Control, return_focus: Button) -> void:
	open_overlay(host, content, return_focus, "res://scenes/main_menu/settings_menu.tscn")


func open_overlay(host: Control, content: Control, return_focus: Button, path: String) -> void:
	var scene := load(path) as PackedScene
	var menu := scene.instantiate()
	content.hide()
	menu.connect("closed", func() -> void:
		content.show()
		return_focus.grab_focus()
	)
	host.add_child(menu)
