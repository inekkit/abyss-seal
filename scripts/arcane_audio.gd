extends Node

const MENU_THEME := "res://audio/music/music_main_menu_the_quiet_sanctum.ogg"
const RUN_THEME := "res://audio/music/music_run_march_of_the_runekeepers.ogg"
const MUSIC_LEVEL := 0.20
const MUSIC_FADE := 1.0

const EXPERIENCE_PICKUP = "res://audio/sfx/events/experience_pickup.wav"
const VICTORY = "res://audio/sfx/events/boss_victory.mp3"
const SUCCESS = "res://audio/sfx/events/trial_completed.wav"
const FAILURE = "res://audio/sfx/events/trial_failed.mp3"
const CUE_PATHS := {
	&"ui_back": "res://audio/sfx/ui/ui_back.wav",
	&"ui_click": "res://audio/sfx/ui/ui_click.wav",
	&"ui_confirm": "res://audio/sfx/ui/ui_confirm.wav",
	&"ui_hover": "res://audio/sfx/ui/ui_hover.wav",
	&"ui_locked": "res://audio/sfx/ui/ui_locked.wav",
	&"character_unlock": "res://audio/sfx/progression/character_unlock.wav",
	&"purchase_denied": "res://audio/sfx/progression/purchase_denied.wav",
	&"upgrade_damage": "res://audio/sfx/progression/upgrade_damage.wav",
	&"upgrade_health": "res://audio/sfx/progression/upgrade_health.wav",
	&"upgrade_max_level": "res://audio/sfx/progression/upgrade_max_level.wav",
	&"upgrade_purchase": "res://audio/sfx/progression/upgrade_purchase.wav",
	&"upgrade_speed": "res://audio/sfx/progression/upgrade_speed.wav",
}
const CATEGORIES := {&"Music": "music_volume", &"UI": "ui_volume", &"SFX": "sfx_volume"}
const LEVELS := {&"ui_hover": -24.0, &"ui_click": -17.0, &"ui_back": -16.0, &"ui_confirm": -15.0, &"ui_locked": -17.0}

var music: AudioStreamPlayer
var outgoing_music: AudioStreamPlayer
var music_transition: Tween
var menu_theme: AudioStream
var run_theme: AudioStream
var in_run := false

var cues: Dictionary[StringName, AudioStream] = {}
var fanfare: AudioStreamPlayer
var trial: AudioStreamPlayer
var trial_success: AudioStream
var trial_failure: AudioStream
var experience: AudioStreamPlayer
var interface: AudioStreamPlayer
var pending_cue := &""
var pending_priority := -1
var hover_at := -1000
var pointer_at := -1000
var navigation_at := -1000
var recently_touched := -1000


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in CATEGORIES:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	music = make_player(&"Music", -80.0)
	outgoing_music = make_player(&"Music", -80.0)
	menu_theme = load(MENU_THEME)
	run_theme = load(RUN_THEME)
	for theme in [menu_theme, run_theme]:
		if theme is AudioStreamOggVorbis:
			theme.loop = true
	fanfare = make_player(&"SFX", -9.0)
	fanfare.stream = load(VICTORY)
	trial = make_player(&"SFX", -10.0)
	trial_success = load(SUCCESS)
	trial_failure = load(FAILURE)
	experience = make_player(&"SFX", -15.0)
	experience.stream = load(EXPERIENCE_PICKUP)
	interface = make_player(&"UI", -17.0)
	for cue in CUE_PATHS:
		cues[cue] = load(CUE_PATHS[cue])
	apply_volumes(GameSettings.values)
	get_tree().node_added.connect(_node_added)


func make_player(bus: StringName, level: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	player.volume_db = level
	add_child(player)
	return player


func apply_volumes(values: Dictionary) -> void:
	for bus in CATEGORIES:
		var index := AudioServer.get_bus_index(bus)
		var level := clampf(float(values[CATEGORIES[bus]]) / 100.0, 0.0, 1.0)
		AudioServer.set_bus_mute(index, is_zero_approx(level))
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(level, 0.001)))


func set_run_context(active: bool) -> void:
	in_run = active
	var theme := run_theme if in_run else menu_theme
	if theme == null or (music.playing and music.stream == theme):
		return
	if music_transition != null:
		music_transition.kill()
	if outgoing_music.playing and outgoing_music.stream == theme:
		var previous := music
		music = outgoing_music
		outgoing_music = previous
	else:
		# При быстрой смене сцен или настроек сохраняем тот проигрыватель, который сейчас звучит громче.
		if outgoing_music.playing and outgoing_music.volume_db > music.volume_db:
			var previous := music
			music = outgoing_music
			outgoing_music = previous
		var previous := music
		music = outgoing_music
		outgoing_music = previous
		music.stop()
		music.stream = theme
		music.volume_db = -80.0
		music.play()
	music_transition = create_tween().set_parallel()
	music_transition.tween_method(_set_music_gain.bind(music), db_to_linear(music.volume_db), MUSIC_LEVEL, MUSIC_FADE)
	if outgoing_music.playing:
		music_transition.tween_method(_set_music_gain.bind(outgoing_music), db_to_linear(outgoing_music.volume_db), 0.0, MUSIC_FADE)
		music_transition.chain().tween_callback(outgoing_music.stop)


func _set_music_gain(gain: float, player: AudioStreamPlayer) -> void:
	player.volume_db = linear_to_db(maxf(gain, 0.0001))


func wire_menu_controls(menu: Node) -> void:
	for button in menu.find_children("*", "BaseButton", true, false):
		_wire_control(button.get_instance_id())


func boss_won() -> void:
	fanfare.play()


func play_experience_pickup() -> void:
	if not experience.playing:
		experience.play()


func complete_trial() -> void:
	trial.stream = trial_success
	trial.play()


func fail_trial() -> void:
	trial.stream = trial_failure
	trial.play()


func stop_run_effects() -> void:
	fanfare.stop()
	trial.stop()
	experience.stop()


func _input(event: InputEvent) -> void:
	var now := Time.get_ticks_msec()
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		recently_touched = now
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION and not event.relative.is_zero_approx():
		pointer_at = now
	elif event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		for action in GameSettings.UI_NAVIGATION:
			if action not in [&"ui_accept", &"ui_cancel", &"pause_game"] and event.is_action_pressed(action, true):
				navigation_at = now
				break


func play_ui(cue: StringName, priority := 1) -> void:
	if not cues.has(cue) or priority < pending_priority:
		return
	pending_cue = cue
	pending_priority = priority


func _process(_delta: float) -> void:
	if pending_cue == &"":
		return
	if pending_cue != &"ui_hover" or not interface.playing or interface.stream == cues[&"ui_hover"]:
		interface.stream = cues[pending_cue]
		interface.volume_db = LEVELS.get(pending_cue, -13.0)
		interface.play()
	pending_cue = &""
	pending_priority = -1


func _node_added(node: Node) -> void:
	if node is BaseButton or node is TabBar or node is PopupMenu:
		_wire_control.call_deferred(node.get_instance_id())


func _wire_control(instance: int) -> void:
	var node := instance_from_id(instance) as Node
	if not is_instance_valid(node) or not node.is_inside_tree() or node.has_meta(&"audio_wired"):
		return
	node.set_meta(&"audio_wired", true)
	if node is BaseButton:
		node.mouse_entered.connect(_hover.bind(node.get_instance_id(), false), CONNECT_DEFERRED)
		node.focus_entered.connect(_hover.bind(node.get_instance_id(), true), CONNECT_DEFERRED)
		node.pressed.connect(_button_pressed.bind(node))
		if node is OptionButton:
			node.item_selected.connect(func(_index: int) -> void: play_ui(&"ui_confirm", 2))
		node.gui_input.connect(_disabled_input.bind(node))
	elif node is TabBar:
		node.tab_clicked.connect(func(_index: int) -> void: play_ui(&"ui_click"))
		node.tab_hovered.connect(_tab_hovered.bind(instance), CONNECT_DEFERRED)
	elif node is PopupMenu and not (node.get_parent() is OptionButton):
		node.id_pressed.connect(func(_id: int) -> void: play_ui(&"ui_click"))


func _tab_hovered(_index: int, instance: int) -> void:
	_hover(instance, false)


func _hover(instance: int, keyboard: bool) -> void:
	var control := instance_from_id(instance) as Control
	if not is_instance_valid(control):
		return
	var now := Time.get_ticks_msec()
	if now - hover_at < 105 or now - recently_touched < 450 or not control.is_visible_in_tree():
		return
	if control is BaseButton and control.disabled:
		return
	if keyboard:
		if GameSettings.ui_uses_pointer or now - navigation_at > 150:
			return
	elif not GameSettings.ui_uses_pointer or now - pointer_at > 130:
		return
	hover_at = now
	play_ui(&"ui_hover", 0)


func _button_pressed(button: BaseButton) -> void:
	var cue := StringName(button.get_meta(&"audio_cue", &"ui_click"))
	if cue == &"" or button.disabled:
		return
	if button is Button and cue == &"ui_click":
		var label: String = button.text.strip_edges().to_lower()
		if label in ["назад", "отмена", "закрыть", "в главное меню", "продолжить"]:
			cue = &"ui_back"
		elif label in ["применить", "выбрать", "подтвердить", "да", "сбросить"]:
			cue = &"ui_confirm"
	play_ui(cue, 2 if cue != &"ui_click" else 1)


func _disabled_input(event: InputEvent, button: BaseButton) -> void:
	if not button.disabled:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		play_ui(button.get_meta(&"audio_denied", &"ui_locked"), 3)
