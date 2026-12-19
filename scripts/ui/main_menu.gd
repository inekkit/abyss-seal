extends Control

const CHARACTER_SELECT_SCENE := "res://scenes/character_select/character_select.tscn"
const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")

@onready var play_button: Button = %PlayButton
@onready var settings_button: Button = %SettingsButton
@onready var exit_button: Button = %ExitButton


func _ready() -> void:
	ArcaneAudio.set_run_context(false)
	play_button.pressed.connect(_open_character_select)
	exit_button.pressed.connect(_exit_game)
	%CodexButton.pressed.connect(GameSettings.open_overlay.bind(self, $Center, %CodexButton, "res://scenes/main_menu/codex.tscn"))
	%AchievementsButton.pressed.connect(GameSettings.open_overlay.bind(self, $Center, %AchievementsButton, "res://scenes/main_menu/achievements.tscn"))
	%MasteryButton.pressed.connect(GameSettings.open_overlay.bind(self, $Center, %MasteryButton, "res://scenes/main_menu/mastery_menu.tscn"))
	settings_button.pressed.connect(GameSettings.open_menu.bind(self, $Center, settings_button))

	var menu: VBoxContainer = $Center/MenuContainer
	var title: Label = menu.get_node("TitleLabel")
	var inscription := ShaderMaterial.new()
	inscription.shader = preload("res://resources/seal_inscription.gdshader")
	title.material = inscription
	title.add_theme_color_override("font_shadow_color", Color("#693F9E", 0.85))
	SealFrame.ornament(menu)
	menu.move_child(menu.get_child(-1), 1)

	%AboutButton.pressed.connect(GameSettings.open_overlay.bind(self, $Center, %AboutButton, "res://scenes/main_menu/about_menu.tscn"))
	var buttons := [play_button, %CodexButton, %AchievementsButton, %MasteryButton, settings_button, %AboutButton, exit_button]
	var icons := ["play", "book", "achievement", "mastery", "settings", "quill", "exit"]
	for index in range(buttons.size()):
		var button: Button = buttons[index]
		SealFrame.dress(button, Color("#D695FF"), button == play_button, true, SealIcons.main_menu(icons[index]))
		button.focus_neighbor_top = button.get_path_to(buttons[posmod(index - 1, buttons.size())])
		button.focus_neighbor_bottom = button.get_path_to(buttons[(index + 1) % buttons.size()])
	var build_label := Label.new()
	build_label.name = "BuildVersion"
	$Center.visibility_changed.connect(func() -> void: build_label.visible = $Center.visible)
	build_label.text = "Версия %s" % ProjectSettings.get_setting("application/config/version")
	build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	build_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	build_label.add_theme_font_size_override("font_size", 14)
	build_label.add_theme_color_override("font_color", Color("#E9D8FA"))
	add_child(build_label)
	build_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	build_label.offset_left = -177.0
	build_label.offset_top = -36.0
	build_label.offset_right = -18.0
	build_label.offset_bottom = -13.0
	ArcaneAudio.wire_menu_controls(self)
	play_button.grab_focus()
	if not GameSettings.values["tutorial_seen"] and not GameSettings.tutorial_offered:
		GameSettings.start_tutorial.call_deferred()


func _open_character_select() -> void:
	get_tree().change_scene_to_file(CHARACTER_SELECT_SCENE)


func _exit_game() -> void:
	get_tree().quit()
