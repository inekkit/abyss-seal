extends CanvasLayer

const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const MAIN_MENU := "res://scenes/main_menu/main_menu.tscn"

var game: Node
@onready var settings: Node = get_node("/root/GameSettings")
var phase := 0
var phase_age := 0.0
var origin := Vector2.ZERO
var heading := Label.new()
var detail := Label.new()
var next_button := Button.new()
var card_was_seen := false
var closed := false


func _ready() -> void:
	layer = 17
	process_mode = Node.PROCESS_MODE_ALWAYS
	origin = game.player.global_position
	var frame := MarginContainer.new()
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	frame.offset_top = -82
	frame.offset_bottom = 82
	frame.offset_left = 18
	frame.offset_right = 300
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(panel)
	var padding := StyleBoxEmpty.new()
	padding.set_content_margin(SIDE_LEFT, 22)
	padding.set_content_margin(SIDE_RIGHT, 22)
	panel.add_theme_stylebox_override("panel", padding)
	for label in [heading, detail]:
		label.add_theme_color_override("font_outline_color", Color("#090517"))
		label.add_theme_constant_override("outline_size", 4)
	var body := VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 8)
	panel.add_child(body)
	heading.add_theme_font_override("font", SealFrame.TITLE_FONT)
	heading.add_theme_font_size_override("font_size", 21)
	body.add_child(heading)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 14)
	body.add_child(detail)
	var row := HBoxContainer.new()
	body.add_child(row)
	var skip := Button.new()
	skip.text = "Пропустить"
	skip.custom_minimum_size = Vector2(115, 33)
	skip.focus_mode = Control.FOCUS_NONE
	row.add_child(skip)
	SealFrame.dress(skip, SealFrame.VIOLET, false, true)
	skip.pressed.connect(finish)
	next_button.text = "Далее"
	next_button.custom_minimum_size = Vector2(85, 33)
	next_button.focus_mode = Control.FOCUS_NONE
	row.add_child(next_button)
	SealFrame.dress(next_button, SealFrame.VIOLET, true, true)
	next_button.pressed.connect(advance_info)
	settings.input_device_changed.connect(update_hint)
	update_hint()


func update_hint() -> void:
	heading.text = ["Передвижение", "Автоматическая атака", "Сферы опыта", "Карточки улучшений",
		"Уникальная способность", "Испытания", "Боссы", "Эссенция"][phase]
	var pad: bool = settings.active_pad >= 0
	var accept: String = settings.action_pad_hint(&"ui_accept") if pad else "Enter"
	var skip := "Кнопка меню слева" if pad else "F1"
	var tips: Array[String] = [
		"Двигайся левым стиком или крестовиной." if pad else "Двигайся клавишами WASD или стрелками.",
		"Подойди к врагу. В автоматическом режиме атака сама выбирает ближайшую цель.",
		"Подбери выпавшую сферу, чтобы получить опыт и повысить уровень.",
		settings.reward_hint() + "\nВыбери бонус для текущего забега.",
		"Нажми %s, чтобы применить «%s». В обучении способность уже заряжена." % [settings.ability_hint(), game.abilities.profile["ability"]],
		"Успех приносит награду. Провал усиливает следующего босса. Подойди к алтарю и нажми %s, чтобы открыть сделки." % settings.altar_button_hint(),
		"После четырёх завершённых испытаний появится босс. Следи за шкалой вверху.",
		"Эссенция за собранные сферы помогает открывать персонажей и покупать общие улучшения.",
	]
	detail.text = tips[phase] + ("\nДалее · " + accept if phase >= 5 and not accept.is_empty() else "") + "\nПропуск · " + skip
	next_button.visible = phase >= 5
	next_button.text = "Готово" if phase == 7 else "Далее"


func _input(event: InputEvent) -> void:
	if closed:
		return
	var skip: bool = event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F1
	skip = skip or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_BACK)
	if skip or (phase >= 5 and not get_tree().paused and event.is_action_pressed("ui_accept") and not event.is_echo()):
		get_viewport().set_input_as_handled()
		if skip:
			finish()
		else:
			advance_info()


func _process(delta: float) -> void:
	if closed or not is_instance_valid(game):
		return
	phase_age += delta
	if phase <= 3 and game.choice_overlay.visible:
		card_was_seen = true
	match phase:
		0:
			if game.player.global_position.distance_squared_to(origin) > 32.0 * 32.0:
				var position: Vector2 = game.arena.free_point(Rect2(game.player.global_position - Vector2(225, 165), Vector2(450, 330)), game.player.global_position, 174.0, 30.0)
				var dummy: Node2D = game.spawn_regular_enemy(position, false, true)
				dummy.set_physics_process(false)
				dummy.health = 16.0
				dummy.experience_reward = 5
				game.spell_timer.start()
				set_phase(1)
		1:
			if get_tree().get_node_count_in_group("experience_orbs") > 0 or card_was_seen:
				set_phase(2)
		2:
			if card_was_seen and phase_age >= 0.9:
				set_phase(3)
		3:
			if not game.choice_overlay.visible and card_was_seen and phase_age >= 0.45:
				game.abilities.cooldown_left = 0.0
				set_phase(4)
		4:
			if game.abilities.cooldown_left > 0.0 and not is_instance_valid(game.classic_cut_in):
				set_phase(5)


func set_phase(step: int) -> void:
	phase = step
	phase_age = 0.0
	update_hint()


func advance_info() -> void:
	if phase >= 7:
		finish()
	elif phase >= 5:
		set_phase(phase + 1)


func finish() -> void:
	if closed:
		return
	if settings.save_settings({"tutorial_seen": true}) != OK:
		detail.text = "Не удалось сохранить обучение. Нажми ещё раз."
		return
	closed = true
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", MAIN_MENU)

