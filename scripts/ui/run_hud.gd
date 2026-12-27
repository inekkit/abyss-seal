extends RefCounted

const EncounterMeter = preload("res://scripts/ui/encounter_meter.gd")
const EventArt = preload("res://scripts/ui/event_art.gd")
const SlimeWall = preload("res://scripts/enemies/slime_wall.gd")
const CombatStats = preload("res://scripts/combat_stats.gd")
const Characters = preload("res://scripts/player/characters.gd")
const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const RunTraits = preload("res://scripts/run_traits.gd")
const TrialSigils = preload("res://scripts/ui/trial_sigils.gd")
const ArenaEventDirector = preload("res://scripts/arena_event_director.gd")
const ArenaBoss = preload("res://scripts/enemies/arena_boss.gd")
const LonginusSpear = preload("res://scripts/spells/longinus_spear.gd")
const QuestMageGuide = preload("res://scripts/ui/quest_mage_guide.gd")
const JinwooCombat = preload("res://scripts/spells/jinwoo_combat.gd")
const HealingPotion = preload("res://scripts/healing_potion.gd")
const AimReticle = preload("res://scripts/ui/aim_reticle.gd")
const BuildArt = preload("res://scripts/ui/build_art.gd")
const RunDiscoveries = preload("res://scripts/run_discoveries.gd")
const RunEvolutions = preload("res://scripts/run_evolutions.gd")
const RewardCards = preload("res://scripts/ui/reward_cards.gd")

var game: RunController
var magnet_hint: Label
var modal_layer: CanvasLayer
var hud_canvas: CanvasLayer
var objective_status: Label
var objective_sigils: TrialSigils
var boss_panel: PanelContainer
var boss_health: EncounterMeter
var boss_title: Label
var build_status: Label
var build_synergy_status: Label
var chest_status: Label
var ability_status: Label
var ability_heading: Label
var ability_progress: EncounterMeter
var attack_range_label: Label
var event_modifier_label: Label
var level_label: Label
var displayed_level := 0
var level_flash: Tween
var buff_label: Label
var buff_refresh := 0.0
var revive_icon: TextureRect
var potion_hint: Label
var potion_count: Label
var potion_count_tween: Tween
var combat_hint: Label
var quest_countdown: Label
var health_bar: EncounterMeter
var health_bar_holder: Control
var health_impact_tween: Tween
var objective_stack: VBoxContainer
var health_values: Label
var health_color_tween: Tween
var health_target_color := Color.TRANSPARENT
var alert_stack: VBoxContainer
var wall_alert: Label
var experience_bar: EncounterMeter
var event_label: Label
var event_row: HBoxContainer
var event_icon: TextureRect
var reward_progress_label: Label
var reward_progress_bar: ProgressBar
var flash_overlay: ColorRect
var flash_tween: Tween
var notification_panel: PanelContainer
var quest_label: Label
var quest_description_label: Label
var quest_button: Button
var rift_progress_bar: EncounterMeter
var quest_mage_guide: QuestMageGuide


func _init(controller: RunController) -> void:
	game = controller


func show_combat_feedback(message: String) -> void:
	combat_hint.text = message
	combat_hint.show()
	game.combat_hint_left = 2.3


func show_cache_loot(at: Vector2, potion: bool, xp: int, essence: int, preview: bool) -> void:
	# Надпись живёт дольше самого сундука и остаётся привязана к месту открытия.
	var popup := VBoxContainer.new()
	popup.name = "CacheLoot"
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.z_index = 180
	popup.add_theme_constant_override("separation", 1)
	if preview:
		var caption := Label.new()
		caption.text = "Предпросмотр"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade_label(caption)
		popup.add_child(caption)
	if potion:
		add_loot_line(popup, SealIcons.POTION, "+1 зелье", Color("#FFA8B5"))
	if xp > 0:
		add_loot_line(popup, SealIcons.reward("experience"), "+%d опыта" % xp, Color("#91EAFF"))
	if essence > 0:
		add_loot_line(popup, SealIcons.ESSENCE, "+%d эссенции" % essence, Color("#FFDB91"))
	game.add_child(popup)
	popup.reset_size()
	popup.position = (game.to_local(at) - Vector2(popup.size.x * 0.5, popup.size.y + 66)).round()
	# При повышении уровня анимация дождётся закрытия карточек.
	var tween := popup.create_tween().set_parallel()
	tween.tween_property(popup, "position:y", popup.position.y - 42.0, 1.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(popup, "modulate:a", 0.0, 0.72).set_delay(1.13)
	tween.chain().tween_callback(popup.queue_free)


func add_loot_line(popup: VBoxContainer, texture: Texture2D, text: String, color: Color) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.add_child(row)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(24, 24)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	SealIcons.set_detail(icon, texture)
	row.add_child(icon)
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade_label(label)
	row.add_child(label)


func create_revive_hud(row: HBoxContainer) -> void:
	revive_icon = TextureRect.new()
	revive_icon.name = "SecondChance"
	revive_icon.custom_minimum_size = Vector2(47, 39)
	revive_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	revive_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	revive_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	revive_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	revive_icon.texture = SealIcons.reward("second_chance")
	revive_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(revive_icon)
	game.player.revive_state_changed.connect(update_revive_hud)
	update_revive_hud()


func update_revive_hud() -> void:
	if game.player.revive_available:
		revive_icon.self_modulate = Color.WHITE
		revive_icon.accessibility_name = "Второй шанс готов"
	elif game.player.revive_spent:
		revive_icon.self_modulate = Color(0.59, 0.47, 0.70, 0.26)
		revive_icon.accessibility_name = "Второй шанс использован"
	else:
		revive_icon.self_modulate = Color(0.59, 0.47, 0.70, 0.18)
		revive_icon.accessibility_name = "Второй шанс не получен"


func create_potion_hud(row: HBoxContainer) -> void:
	var stock := VBoxContainer.new()
	stock.name = "PotionStock"
	stock.alignment = BoxContainer.ALIGNMENT_CENTER
	stock.add_theme_constant_override("separation", 0)
	stock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(stock)
	var contents := HBoxContainer.new()
	contents.alignment = BoxContainer.ALIGNMENT_CENTER
	contents.add_theme_constant_override("separation", 4)
	contents.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stock.add_child(contents)
	var icon := TextureRect.new()
	icon.texture = HealingPotion.SPRITE
	icon.material = HealingPotion.gleam_material(0.45)
	icon.custom_minimum_size = Vector2(28, 28)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contents.add_child(icon)
	potion_count = Label.new()
	potion_count.add_theme_font_override("font", SealFrame.TITLE_FONT)
	potion_count.add_theme_font_size_override("font_size", 16)
	potion_count.add_theme_color_override("font_color", Color("#FFE5E9"))
	potion_count.add_theme_color_override("font_outline_color", Color("#81324E"))
	potion_count.add_theme_constant_override("outline_size", 6)
	potion_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contents.add_child(potion_count)
	potion_hint = Label.new()
	potion_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	potion_hint.add_theme_font_size_override("font_size", 14)
	potion_hint.add_theme_color_override("font_color", Color("#E8A5B5"))
	potion_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stock.add_child(potion_hint)
	refresh_potion_hud()


func refresh_potion_hud() -> void:
	var amount := "%d/%d" % [game.potion_inventory, RunController.POTION_LIMIT]
	if potion_count.text != amount:
		if not potion_count.text.is_empty():
			if potion_count_tween != null:
				potion_count_tween.kill()
			potion_count.pivot_offset = potion_count.size * 0.5
			potion_count.scale = Vector2.ONE * 1.24
			potion_count_tween = game.create_tween()
			potion_count_tween.tween_property(potion_count, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		potion_count.text = amount
	potion_count.modulate.a = 1.0 if game.potion_inventory > 0 else 0.65
	potion_hint.text = GameSettings.potion_button_hint()


func update_pause_stats() -> void:
	if not game.pause_menu.visible:
		return
	var count := 0
	for category in game.rewards.selected_cards:
		if category != "Первый обет":
			count += int(game.rewards.selected_cards[category])
	var form_speed := game.abilities.eva.movement_scale() if game.abilities.eva != null else 1.0
	var form_crit := LonginusSpear.BEAST_CRIT_CHANCE if game.abilities.eva != null and game.abilities.eva.is_beast() else 0.0
	var reach := game.current_attack_range() if game.abilities.eva == null else RunController.EVA_TARGET_RANGE * game.attack_range_multiplier
	var special_interval: float = game.abilities.get_cooldown() / game.abilities.cooldown_rate()
	if game.rewards.uses_berserk():
		special_interval = game.abilities.eva.BERSERK_RECOVERY
	game.pause_menu.call("show_stats", int(game.run_seconds), count, game.bosses_defeated, {
		"dps": "%.1f" % (game.run_damage / maxf(game.run_seconds, 0.001)) if game.run_seconds > 0.0 else "0",
		"damage_dealt": str(roundi(game.run_damage)),
		"build_summary": build_summary(true),
		"history": game.rewards.history,
		"damage_taken": str(roundi(game.player.damage_taken)),
		"healing": str(roundi(game.player.healing_received)),
		"kills": str(game.run_kills),
		"trials": str(game.run_trials),
		"potions": str(game.potions_used),
		"level": str(game.player_level),
		"crit_damage": "%d%%" % roundi(game.crit_damage * 100.0),
		"crit_chance": "%d%%" % roundi(minf(game.crit_chance + form_crit, CombatStats.MAX_CRIT_CHANCE) * 100.0),
		"dodge": "%d%%" % roundi(game.player.dodge_chance * 100.0),
		"health": "%d / %d" % [ceili(game.player.health), roundi(game.player.max_health)],
		"speed": "%d%%" % roundi(100.0 * game.player.move_speed * game.player.event_move_multiplier * game.player.vow_move_multiplier * form_speed / game.base_move_speed),
		"attack_interval": "%d%%" % roundi(100.0 * game.base_spell_interval() / game.spell_timer.wait_time),
		"reach": "%d%%" % roundi(100.0 * reach / game.base_attack_range),
		"power": "%d%%" % roundi(game.spell_damage(game.automatic_damage_scale()) / RunController.BASE_DAMAGE * 100.0),
		"ultimate": "%.1f с" % special_interval,
		"armor": "%d%%" % roundi((1.0 - game.player.incoming_damage_multiplier * game.player.event_guard_multiplier * game.player.vow_guard_multiplier) * 100.0),
	})


func build_summary(detailed := false) -> String:
	var parts := PackedStringArray()
	if RunTraits.ORIGINS.has(game.run_traits.origin):
		parts.append(RunTraits.ORIGINS[game.run_traits.origin].name)
	for id: String in [game.evolutions.vow, game.evolutions.weapon]:
		if not id.is_empty():
			parts.append(RunEvolutions.DATA[id][0])
	for id in game.discoveries.curses:
		parts.append(RunDiscoveries.CURSES[id][0])
	for id in game.discoveries.legacies:
		parts.append(RunDiscoveries.LEGACIES[id][0])
	for id in game.discoveries.synergies:
		parts.append(RunDiscoveries.SYNERGIES[id][0])
	for id: String in game.run_traits.sigils:
		parts.append(RunTraits.SIGILS[id].name)
	if detailed:
		parts.insert(0, "Персонаж · %s" % game.abilities.profile.get("name", ""))
		for id in game.discoveries.deals:
			var deal: Array = RunDiscoveries.DEALS[id]
			parts.append("%s · %s" % [deal[0], deal[1]])
		var upgrade_names := {"damage": "Урон", "cooldown": "Темп основных атак", "range": "Дальность",
			"ultimate": "Уникальная способность", "crit_chance": "Шанс крита", "crit_damage": "Урон крита",
			"auto_heal": "Живительный поток", "multi_shot": "Раздвоение чар", "dodge": "Шаг сквозь тень"}
		for item in RunTraits.COMMON:
			upgrade_names[item[0]] = item[1]
		for id in game.run_traits.purchases:
			if upgrade_names.has(id):
				parts.append("%s · ×%d" % [upgrade_names[id], game.run_traits.rank(id)])
		if not game.event_runtime.plan.is_empty():
			var info: Array = ArenaEventDirector.EVENTS[game.event_runtime.plan.kind]
			parts.append("Временно · %s" % info[0])
	return "\n".join(parts) if not parts.is_empty() else "Обет ещё не выбран"


func update_health_ui(current_health: float, maximum_health: float) -> void:
	if health_bar == null or maximum_health <= 0.0:
		return
	health_bar.max_value = maximum_health
	health_bar.value = current_health
	health_values.text = "%d / %d HP" % [ceili(maxf(current_health, 0.0)), ceili(maximum_health)]
	var ratio := clampf(current_health / maximum_health, 0.0, 1.0)
	var orange := Color("#F2A254")
	var color := orange.lerp(Color("#50D59E"), (ratio - 0.5) * 2.0) if ratio >= 0.5 else Color("#E74763").lerp(orange, ratio * 2.0)
	if color == health_target_color:
		return
	if health_color_tween != null:
		health_color_tween.kill()
	if health_target_color == Color.TRANSPARENT or current_health <= 0.0:
		health_bar.tint = color
	else:
		health_color_tween = game.create_tween()
		health_color_tween.tween_property(health_bar, "tint", color, 0.23)
	health_target_color = color


func shift_health_bar(amount: float) -> void:
	health_bar.offset_left = amount
	health_bar.offset_right = amount


func update_experience_ui() -> void:
	if displayed_level > 0 and game.player_level > displayed_level:
		experience_bar.finish_level()
		if level_flash:
			level_flash.kill()
		level_flash = game.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_BOUND)
		level_flash.tween_callback(celebrate_level)
		level_flash.tween_property(level_label, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		level_flash.tween_property(level_label, "modulate", Color.WHITE, 0.45)
	displayed_level = game.player_level
	level_label.text = "Уровень: " + str(displayed_level)

	experience_bar.max_value = game.experience_to_next_level
	experience_bar.value = game.current_experience


func celebrate_level() -> void:
	level_label.pivot_offset = level_label.size * 0.5
	level_label.scale = Vector2.ONE * 1.28
	level_label.modulate = Color("#FFDB83")
	RunController.FloatingCombatText.spawn_text(game.player, "УРОВЕНЬ %d" % displayed_level, level_label.modulate, Vector2(0, -105), 1.1, 21)


func flash_screen() -> void:
	if not GameSettings.values["screen_flashes"] or not is_instance_valid(flash_overlay):
		return

	flash_overlay.visible = true
	flash_overlay.modulate.a = 0.0

	if flash_tween != null:
		flash_tween.kill()
	flash_tween = game.create_tween()
	flash_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	flash_tween.tween_property(flash_overlay, "modulate:a", 0.18, 0.08)
	flash_tween.tween_property(flash_overlay, "modulate:a", 0.0, 0.30)
	flash_tween.tween_callback(func() -> void:
		if is_instance_valid(flash_overlay):
			flash_overlay.visible = false
	)


func update_reward_progress_ui() -> void:
	if reward_progress_label == null or reward_progress_bar == null:
		return

	if game.mass_kill_unlocked and game.mass_kill_timer != null:
		var elapsed := RunController.MASS_KILL_INTERVAL if game.arcane_flash_waiting else RunController.MASS_KILL_INTERVAL - game.mass_kill_timer.time_left
		reward_progress_bar.max_value = RunController.MASS_KILL_INTERVAL
		reward_progress_bar.value = clampf(elapsed, 0.0, RunController.MASS_KILL_INTERVAL)
		reward_progress_label.text = "Вспышка готова · ждёт цель" if game.arcane_flash_waiting else "Арканная вспышка · %d с" % ceili(game.mass_kill_timer.time_left)
		reward_progress_bar.visible = true
		reward_progress_label.visible = true
		return

	if game.auto_heal_percent > 0.0 and not game.mass_kill_unlocked:
		reward_progress_bar.visible = false
		reward_progress_label.text = "Живительный поток: " + str(int(round(game.auto_heal_percent * 100.0))) + "% каждые " + str(int(RunController.AUTO_HEAL_INTERVAL)) + " сек."
		reward_progress_label.visible = true
		return

	reward_progress_bar.visible = false
	reward_progress_label.visible = false


func render_generated_event(seconds: int) -> void:
	var plan := game.event_runtime.plan
	var row: Array = ArenaEventDirector.EVENTS[plan.kind]
	var header := "%s · %d с" % [row[0], seconds]
	if game.event_intro_left > 0.0:
		header = "Событие · " + header
	if event_label.text != header:
		event_label.text = header
	if plan.kind == ArenaEventDirector.Kind.SEALS:
		return
	var details := game.event_runtime.details(game)
	if game.event_intro_left > 0.0:
		details = str(row[1]) + "\n" + details
	if not game.event_affix_text.is_empty():
		details += "\n" + game.event_affix_text
	if event_modifier_label.text != details:
		event_modifier_label.text = details


func update_quest_countdown() -> void:
	quest_countdown.visible = game.quest_active
	if not game.quest_active:
		game.displayed_quest_seconds = -1
		return
	var timer := game.quest_deadline
	if game.current_quest_index == 1:
		timer = game.magic_stone_timer
	elif game.current_quest_index == 3:
		timer = game.storm_timer
	var remaining := ceili(timer.time_left)
	if remaining == game.displayed_quest_seconds:
		return
	game.displayed_quest_seconds = remaining
	quest_countdown.text = "Осталось · %02d:%02d" % [int(remaining / 60.0), remaining % 60]
	quest_countdown.add_theme_color_override("font_color", Color("#FFAC9A") if remaining <= 10 else Color("#E2C5FF"))


func create_objective_hud(canvas: CanvasLayer) -> void:
	objective_stack = VBoxContainer.new()
	objective_stack.name = "ObjectiveHUD"
	objective_stack.set_anchors_preset(Control.PRESET_CENTER_TOP)
	objective_stack.offset_top = 9
	objective_stack.add_theme_constant_override("separation", 7)
	objective_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(objective_stack)
	var fit_stack := func() -> void:
		var half := clampf((game.get_viewport_rect().size.x - 495.0) * 0.5, 90.0, 195.0)
		objective_stack.offset_left = -half
		objective_stack.offset_right = half
	game.get_viewport().size_changed.connect(fit_stack)
	fit_stack.call()

	var panel := PanelContainer.new()
	panel.name = "TrialProgress"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	use_hud_style(panel)
	objective_stack.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	panel.add_child(layout)
	objective_status = Label.new()
	shade_label(objective_status)
	objective_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	objective_status.add_theme_font_size_override("font_size", 14)
	objective_status.add_theme_color_override("font_color", Color("#F7E6D5"))
	layout.add_child(objective_status)

	objective_sigils = TrialSigils.new()
	layout.add_child(objective_sigils)

	boss_panel = PanelContainer.new()
	boss_panel.name = "BossHealth"
	boss_panel.hide()
	boss_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	use_hud_style(boss_panel)
	objective_stack.add_child(boss_panel)

	var boss_layout := VBoxContainer.new()
	boss_panel.add_child(boss_layout)
	boss_title = Label.new()
	shade_label(boss_title)
	boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_title.add_theme_font_override("font", SealFrame.TITLE_FONT)
	boss_title.add_theme_font_size_override("font_size", 18)
	boss_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	boss_layout.add_child(boss_title)
	boss_health = EncounterMeter.new()
	boss_health.custom_minimum_size.y = 30
	boss_layout.add_child(boss_health)


func update_objective_hud() -> void:
	if game.tutorial_run:
		objective_status.text = "Учебный забег"
		return
	var remaining := RunController.QUESTS_PER_BOSS - game.completed_since_boss
	var progress := "Испытания %d/%d" % [game.completed_since_boss, RunController.QUESTS_PER_BOSS]
	var has_boss := is_instance_valid(game.active_boss)
	if boss_panel.visible != has_boss:
		boss_panel.visible = has_boss
	objective_sigils.update_state(game.trial_results, remaining == 0 or has_boss)
	var status: String

	if game.run_results_open or game.player.is_dead:
		status = progress + "  ·  Забег окончен"
	elif is_instance_valid(game.active_boss):
		if boss_health.value != game.active_boss.health:
			boss_health.value = game.active_boss.health
		status = "Тестовый бой" if game.testing_boss else progress + " · Бой с боссом"
	elif game.quest_active:
		status = "Тестовое испытание" if game.is_test_quest else "%s · До босса: %d · В процессе" % [progress, remaining]
	elif remaining == 0:
		status = "%s · Босс через %d с" % [progress, ceili(game.objective_timer.time_left)]
		if game.failed_since_boss > 0:
			status = "Босс через %d с · усилен · Провалов: %d" % [ceili(game.objective_timer.time_left), game.failed_since_boss]
	else:
		status = "%s · До босса: %d · Новое через %d с" % [
			progress, remaining, ceili(game.objective_timer.time_left),
		]

	if objective_status.text != status:
		objective_status.text = status


func use_hud_style(panel: PanelContainer) -> void:
	var spacing := StyleBoxEmpty.new()
	spacing.set_content_margin(SIDE_LEFT, 10.0)
	spacing.set_content_margin(SIDE_RIGHT, 10.0)
	spacing.set_content_margin(SIDE_TOP, 7.0)
	spacing.set_content_margin(SIDE_BOTTOM, 7.0)
	panel.add_theme_stylebox_override("panel", spacing)


func shade_label(label: Label) -> void:
	label.add_theme_color_override("font_shadow_color", Color("#090517"))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_color_override("font_outline_color", Color("#0D081B", 0.85))
	label.add_theme_constant_override("outline_size", 3)


func hide_quest_notification() -> void:
	notification_panel.visible = false


func update_quest_mobs_ui() -> void:
	if not game.quest_active or game.current_quest_index != 2:
		return

	var defeated := RunController.QUEST_MOB_COUNT - game.quest_mobs_remaining

	quest_label.text = "Охота на магов"

	quest_description_label.text = (
		"Уничтожено: "
		+ str(defeated)
		+ " / "
		+ str(RunController.QUEST_MOB_COUNT)
		+ " · Указатели у края экрана"
	)

	rift_progress_bar.max_value = RunController.QUEST_MOB_COUNT
	rift_progress_bar.value = defeated
	rift_progress_bar.visible = true


func update_magic_stone_quest_ui() -> void:
	if not game.quest_active or game.current_quest_index != 1:
		return

	quest_label.text = "Собрать кристаллы маны"
	quest_description_label.text = "Собрано: %d / %d" % [game.magic_stones_collected, RunController.MAGIC_STONE_COUNT]

	rift_progress_bar.max_value = RunController.MAGIC_STONE_COUNT
	rift_progress_bar.value = game.magic_stones_collected
	rift_progress_bar.visible = true


func update_magic_storm_ui() -> void:
	if not game.quest_active or game.current_quest_index != 3:
		return

	var time_left := 0.0

	if game.storm_timer != null and not game.storm_timer.is_stopped():
		time_left = game.storm_timer.time_left

	quest_label.text = "Переживи метеоритный шторм"

	quest_description_label.text = "Следи за кругами падения метеоритов!"

	rift_progress_bar.max_value = RunController.STORM_DURATION
	rift_progress_bar.value = RunController.STORM_DURATION - time_left
	rift_progress_bar.visible = true


func style_run_bar(bar: ProgressBar, tint: Color, radius: int = 3) -> StyleBoxFlat:
	# Без сглаживания округлые края образуют чёткие пиксельные ступеньки.
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#110C22", 0.84)
	track.set_corner_radius_all(radius)
	track.corner_detail = 5
	track.anti_aliasing = false
	var fill := track.duplicate() as StyleBoxFlat
	fill.bg_color = tint
	bar.add_theme_stylebox_override("background", track)
	bar.add_theme_stylebox_override("fill", fill)
	return fill


func create_ability_hud(canvas: CanvasLayer) -> void:
	var panel := PanelContainer.new()
	panel.name = "AbilityHud"
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.offset_left = -244
	panel.offset_right = -24
	panel.offset_top = -82
	panel.offset_bottom = -2
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	use_hud_style(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	panel.add_child(content)

	ability_heading = Label.new()
	var heading := ability_heading
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size", 15)
	heading.add_theme_color_override("font_color", game.abilities.profile["color"])
	content.add_child(heading)

	ability_status = Label.new()
	ability_status.name = "AbilityStatus"
	ability_status.add_theme_font_size_override("font_size", 14)
	ability_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(ability_status)

	ability_progress = EncounterMeter.new()
	ability_progress.max_value = game.abilities.profile["cooldown"]
	content.add_child(ability_progress)
	ability_progress.configure_player(game.abilities.profile["color"])
	attack_range_label = Label.new()
	attack_range_label.add_theme_font_size_override("font_size", 14)
	attack_range_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	update_attack_range_hud()
	update_ability_hud(0.0)


func update_attack_range_hud() -> void:
	if game.jinwoo_combat != null:
		attack_range_label.text = "Клинок: %d/%d · Тени: до %d" % [roundi(game.current_attack_range()), JinwooCombat.MAX_BLADE_REACH, game.jinwoo_combat.shadow_limit]
		attack_range_label.visible = true
		return
	if game.marin_threadwork != null:
		attack_range_label.text = "Иглы · Стежков до разрыва: %d" % game.marin_threadwork.stitches_required
		attack_range_label.visible = true
		return
	if game.abilities.eva != null:
		attack_range_label.text = "Копьё · Урон слабеет при пробивании"
		if game.attack_range_multiplier > 1.0:
			attack_range_label.text += " · Ширина +%d%%" % roundi((game.attack_range_multiplier - 1.0) * 100.0)
		attack_range_label.visible = true
		return
	if game.abilities.kind == Characters.Kind.FRIEREN:
		attack_range_label.text = "Зольтраак · Целей: %d" % game.zoltraak_limit()
		if game.attack_range_multiplier > 1.0:
			attack_range_label.text += " · Дальность +%d%%" % roundi((game.attack_range_multiplier - 1.0) * 100.0)
		attack_range_label.visible = true
		return
	if game.abilities.kind == Characters.Kind.RAM:
		attack_range_label.text = "Лезвие ветра · Целей: %d" % game.ram_wind_pierce
		if game.attack_range_multiplier > 1.0:
			attack_range_label.text += " · Дальность +%d%%" % roundi((game.attack_range_multiplier - 1.0) * 100.0)
		attack_range_label.visible = true
		return
	if game.has_sweep_attack():
		attack_range_label.text = "Дальность взмаха: %d" % roundi(game.current_attack_range())
		if game.nazuna_double_slash:
			attack_range_label.text += " · В две стороны"
		elif game.abilities.kind == Characters.Kind.REM and game.abilities.rem_spin_turns > 1:
			attack_range_label.text += " · Оборотов: %d" % game.abilities.rem_spin_turns
	else:
		attack_range_label.text = "Дальность основных атак: %+d%%" % roundi((game.attack_range_multiplier - 1.0) * 100.0)
		attack_range_label.visible = not is_equal_approx(game.attack_range_multiplier, 1.0)


# Здесь только действующие усиления. Внутренние задержки срабатывания в список не входят.
const BUFF_LABELS := {
	"merchant_guard": "Доспех −25% урона", "merchant_power": "Сила +30% урона",
	"afterglow": "Скорость +12%", "unyielding": "Защита 22%",
	"evolution_resonance": "Резонанс +24% урона", "overflow": "Избыток +20% урона",
	"evolution_orbs": "Сферы +20% урона", "resonance": "Резонанс +16% урона",
	"orb_charge": "Заряд +14% урона", "evasive_guard": "Уклонение +25% урона",
}


func update_buffs() -> void:
	var lines := PackedStringArray()
	for id in game.run_traits.timers:
		if not BUFF_LABELS.has(id) or (id == "overflow" and game.run_traits.active("evolution_resonance")):
			continue
		lines.append("%s · %d с" % [BUFF_LABELS[id], ceili(game.run_traits.timers[id])])
	buff_label.text = "\n".join(lines)
	buff_label.visible = not lines.is_empty()


func update_ability_hud(delta: float) -> void:
	buff_refresh -= delta
	if buff_refresh <= 0.0:
		buff_refresh = 0.1
		update_buffs()
	var prefix := "Авто" if game.abilities.eva != null else GameSettings.ability_hint()
	ability_heading.text = prefix + " · " + str(game.abilities.profile["ability"])
	game.ability_hint_left = maxf(0.0, game.ability_hint_left - delta)
	var cooldown: float = game.abilities.cooldown_left
	if game.abilities.eva != null:
		update_eva_hud(cooldown)
		return
	ability_progress.max_value = game.abilities.get_cooldown()
	ability_progress.value = ability_progress.max_value - cooldown
	if game.player.get("is_dead"):
		ability_status.text = "Персонаж погиб"
	elif is_instance_valid(game.classic_cut_in) or is_instance_valid(game.experimental_cut_in) or is_instance_valid(game.gojo_cut_in):
		ability_status.text = "Подготовка способности"
	elif game.jinwoo_combat != null and game.abilities.effect_left > 0.0:
		ability_status.text = "Тени: %d · %d с · Откат %d с" % [game.get_tree().get_node_count_in_group("jinwoo_shadows"), ceili(game.abilities.effect_left), ceili(cooldown)]
	elif game.abilities.kind == Characters.Kind.MARIN and game.abilities.effect_left > 0.0:
		ability_status.text = "Два стежка: %d с · Откат %d с" % [ceili(game.abilities.effect_left), ceili(cooldown)]
	elif game.abilities.kind == Characters.Kind.FRIEREN and game.abilities.effect_left > 0.0:
		ability_status.text = "Цветение: %d с · Откат: %d с" % [ceili(game.abilities.effect_left), ceili(cooldown)]
	elif game.abilities.effect_left > 0.0 and [Characters.Kind.ARCANIST, Characters.Kind.RUNES].has(game.abilities.kind):
		ability_status.text = "Активно: %d сек. · Откат: %d сек." % [ceili(game.abilities.effect_left), ceili(cooldown)]
	elif cooldown > 0.0:
		ability_status.text = "Перезарядка: %d сек." % ceili(cooldown)
	elif game.ability_hint_left > 0.0:
		ability_status.text = "Подойди ближе к врагам"
	elif game.abilities.kind == Characters.Kind.RUNES:
		ability_status.text = "Готово · %s · Рун: %d" % [GameSettings.ability_hint(), game.rune_count]
	else:
		ability_status.text = "Готово · %s" % GameSettings.ability_hint()


func update_eva_hud(cooldown: float) -> void:
	var eva := game.abilities.eva
	if game.player.get("is_dead"):
		ability_status.text = "Ева отключена"
		ability_progress.value = 0.0
	elif eva.active_left > 0.0:
		ability_progress.max_value = eva.active_duration
		ability_progress.value = eva.active_left
		ability_status.text = "Активен: %d с" % ceili(eva.active_left)
		if eva.variant == Characters.EvaVariant.UNIT_00:
			ability_status.text += " · Щит: %d HP" % ceili(eva.shield_budget)
		elif eva.is_beast():
			ability_status.text += " · " + ("Рывок · %s" % GameSettings.ability_hint() if eva.dash_available else "Рывок использован")
	elif eva.variant == Characters.EvaVariant.UNIT_01:
		ability_progress.max_value = eva.BERSERK_RECOVERY
		ability_progress.value = eva.BERSERK_RECOVERY - eva.berserk_recovery
		if eva.berserk_recovery > 0.0:
			ability_status.text = "Откат берсерка: %d с" % ceili(eva.berserk_recovery)
		else:
			ability_status.text = "Берсерк при HP < 30%" if eva.berserk_armed else "Восстанови минимум 55% HP"
	else:
		ability_progress.max_value = game.abilities.get_cooldown()
		ability_progress.value = ability_progress.max_value - cooldown
		ability_status.text = "Активация через %d с" % ceili(cooldown)


func create_build_hud(canvas: CanvasLayer) -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel.name = "BuildHUD"
	panel.offset_left = 24
	panel.offset_right = 242
	panel.offset_top = -80
	panel.offset_bottom = -2
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	use_hud_style(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(panel)

	var content := VBoxContainer.new()
	panel.add_child(content)
	build_status = Label.new()
	build_status.add_theme_font_size_override("font_size", 14)
	build_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_status.add_theme_color_override("font_color", Color("#F7DAA3"))
	content.add_child(build_status)
	build_synergy_status = Label.new()
	build_synergy_status.add_theme_font_size_override("font_size", 14)
	build_synergy_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_synergy_status.add_theme_color_override("font_color", Color("#C6E8FF"))
	content.add_child(build_synergy_status)
	chest_status = Label.new()
	chest_status.add_theme_font_size_override("font_size", 14)
	chest_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(chest_status)
	content.add_child(attack_range_label)
	update_build_hud()


func update_build_hud() -> void:
	build_status.text = "Мощь %d · Темп %d · Стойкость %d" % [
		game.build_ranks["power"], game.build_ranks["tempo"], game.build_ranks["vitality"],
	]
	var active_synergies := PackedStringArray()
	for synergy in RunController.BUILD_SYNERGIES:
		if game.has_build_synergy(synergy["first"], synergy["second"]):
			active_synergies.append(synergy["name"])
	if not game.run_traits.origin.is_empty():
		var origin: Dictionary = RunTraits.ORIGINS[game.run_traits.origin]
		active_synergies.insert(0, "Обет · %s" % origin.name)
	if not game.evolutions.vow.is_empty():
		active_synergies.insert(0, RunEvolutions.DATA[game.evolutions.vow][0])
	if not game.evolutions.weapon.is_empty():
		active_synergies.insert(0, RunEvolutions.DATA[game.evolutions.weapon][0])
	for id in game.discoveries.synergies:
		active_synergies.append(RunDiscoveries.SYNERGIES[id][0])
	for id in game.discoveries.curses:
		active_synergies.append(RunDiscoveries.CURSES[id][0])
	for id in game.discoveries.legacies:
		active_synergies.append(RunDiscoveries.LEGACIES[id][0])
	build_synergy_status.visible = not active_synergies.is_empty()
	build_synergy_status.text = ""
	build_synergy_status.tooltip_text = ""
	if not active_synergies.is_empty():
		build_synergy_status.text = active_synergies[0]
		if active_synergies.size() > 1:
			build_synergy_status.text += " · ещё %d" % (active_synergies.size() - 1)
		build_synergy_status.tooltip_text = "\n".join(active_synergies)
	if not game.run_traits.sigils.is_empty():
		var prefix := "" if build_synergy_status.text.is_empty() else build_synergy_status.text + " · "
		build_synergy_status.text = "%sПечатей %d" % [prefix, game.run_traits.sigils.size()]
		build_synergy_status.visible = true
	chest_status.text = "Сундук · 2 испытания или босс"
	if is_instance_valid(game.build_chest):
		chest_status.text = "Сундук · подойди и нажми %s" % GameSettings.chest_button_hint()
	elif game.build_ranks.values().all(func(rank: int) -> bool: return rank >= RunController.MAX_BUILD_RANK) and game.run_traits.available_sigils().is_empty():
		chest_status.text = "Билд полностью развит"


func create_magnet_hint(canvas: CanvasLayer) -> void:
	magnet_hint = Label.new()
	magnet_hint.add_theme_font_size_override("font_size", 13)
	magnet_hint.add_theme_color_override("font_color", Color("#FFE3A7"))
	magnet_hint.add_theme_color_override("font_outline_color", Color("#161222"))
	magnet_hint.add_theme_constant_override("outline_size", 6)
	magnet_hint.hide()
	alert_stack.add_child(magnet_hint)
	buff_label = Label.new()
	buff_label.add_theme_font_size_override("font_size", 14)
	buff_label.add_theme_color_override("font_color", Color("#93F4D6"))
	shade_label(buff_label)
	buff_label.hide()
	alert_stack.add_child(buff_label)


func create_interface() -> void:
	var canvas := CanvasLayer.new()
	hud_canvas = canvas
	game.add_child(canvas)
	create_alerts(canvas)
	create_vitals(canvas)
	create_run_dialogs()
	create_test_panel(canvas)
	if game.glacier != null:
		for label in [level_label, potion_hint, build_status, build_synergy_status, chest_status,
				attack_range_label, ability_heading, ability_status, magnet_hint, reward_progress_label]:
			shade_label(label)
	GameSettings.input_device_changed.connect(refresh_potion_hud)
	GameSettings.input_device_changed.connect(update_build_hud)
	# Настройки живут между сценами, а элементы интерфейса принадлежат одному забегу.
	canvas.tree_exiting.connect(func() -> void:
		GameSettings.input_device_changed.disconnect(refresh_potion_hud)
		GameSettings.input_device_changed.disconnect(update_build_hud)
	, CONNECT_ONE_SHOT)


func create_alerts(canvas: CanvasLayer) -> void:
	quest_mage_guide = QuestMageGuide.new()
	quest_mage_guide.name = "QuestMageGuide"
	quest_mage_guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(quest_mage_guide)
	quest_mage_guide.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	alert_stack = VBoxContainer.new()
	alert_stack.name = "ArenaAlerts"
	alert_stack.position = Vector2(14, 68)
	alert_stack.custom_minimum_size.x = 220
	alert_stack.add_theme_constant_override("separation", 3)
	alert_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(alert_stack)
	wall_alert = Label.new()
	wall_alert.add_theme_font_size_override("font_size", 14)
	wall_alert.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wall_alert.add_theme_color_override("font_color", Color("#FFD389"))
	wall_alert.add_theme_color_override("font_outline_color", Color("#160F19"))
	wall_alert.add_theme_constant_override("outline_size", 5)
	wall_alert.hide()
	alert_stack.add_child(wall_alert)
	create_magnet_hint(canvas)
	create_ability_hud(canvas)
	create_build_hud(canvas)
	create_objective_hud(canvas)
	combat_hint = Label.new()
	combat_hint.add_theme_color_override("font_color", Color("#FFD3B8"))
	combat_hint.add_theme_font_size_override("font_size", 13)
	combat_hint.add_theme_constant_override("outline_size", 5)
	combat_hint.hide()
	alert_stack.add_child(combat_hint)
	game.add_child(AimReticle.new())

	notification_panel = PanelContainer.new()

	notification_panel.name = "TrialNotice"
	notification_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notification_panel.hide()
	objective_stack.add_child(notification_panel)
	use_hud_style(notification_panel)

	var notification_layout := VBoxContainer.new()
	notification_panel.add_child(notification_layout)

	quest_label = Label.new()
	shade_label(quest_label)
	quest_label.text = ""
	quest_label.add_theme_font_size_override("font_size", 15)
	quest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notification_layout.add_child(quest_label)

	quest_description_label = Label.new()
	shade_label(quest_description_label)
	quest_description_label.text = ""
	quest_description_label.add_theme_font_size_override("font_size", 14)
	quest_description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quest_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notification_layout.add_child(quest_description_label)

	quest_countdown = Label.new()
	shade_label(quest_countdown)
	quest_countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quest_countdown.add_theme_font_size_override("font_size", 14)
	quest_countdown.hide()
	notification_layout.add_child(quest_countdown)

	rift_progress_bar = EncounterMeter.new()
	rift_progress_bar.custom_minimum_size.y = 20
	rift_progress_bar.max_value = RunController.RIFT_SEAL_TIME
	rift_progress_bar.value = 0.0
	rift_progress_bar.visible = false
	notification_layout.add_child(rift_progress_bar)

	# Кнопка оставлена для возможных тестов, но четвёртое задание её не использует.
	quest_button = Button.new()
	quest_button.text = "Завершить тестовое задание"
	quest_button.visible = false
	quest_button.pressed.connect(game.complete_current_quest)
	notification_layout.add_child(quest_button)
	GameSettings.use_navigation_focus_style(quest_button)

	event_label = Label.new()
	event_label.text = "Событие: нет"
	event_label.add_theme_font_size_override("font_size", 14)
	event_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_label.add_theme_color_override("font_outline_color", Color("#171327"))
	event_label.add_theme_constant_override("outline_size", 5)
	event_row = HBoxContainer.new()
	event_row.add_theme_constant_override("separation", 6)
	event_row.hide()
	alert_stack.add_child(event_row)
	event_icon = TextureRect.new()
	event_icon.custom_minimum_size = Vector2(23, 23)
	event_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	event_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	event_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	event_row.add_child(event_icon)
	event_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_row.add_child(event_label)
	event_modifier_label = Label.new()
	event_modifier_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_modifier_label.add_theme_font_size_override("font_size", 14)
	event_modifier_label.add_theme_color_override("font_color", Color("#CEBAFF"))
	event_modifier_label.add_theme_color_override("font_outline_color", Color("#171327"))
	event_modifier_label.add_theme_constant_override("outline_size", 5)
	event_modifier_label.hide()
	alert_stack.add_child(event_modifier_label)

	reward_progress_label = Label.new()
	reward_progress_label.text = ""
	reward_progress_label.add_theme_font_size_override("font_size", 14)
	reward_progress_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reward_progress_label.visible = false
	alert_stack.add_child(reward_progress_label)

	reward_progress_bar = ProgressBar.new()
	reward_progress_bar.custom_minimum_size.y = 6
	reward_progress_bar.max_value = RunController.MASS_KILL_INTERVAL
	reward_progress_bar.value = 0.0
	reward_progress_bar.show_percentage = false
	style_run_bar(reward_progress_bar, Color("#B18BF2"))
	reward_progress_bar.visible = false
	alert_stack.add_child(reward_progress_bar)

	# Полноэкранная вспышка для уникальной способности.
	flash_overlay = ColorRect.new()
	flash_overlay.color = Color.WHITE
	flash_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_overlay.visible = false
	flash_overlay.modulate.a = 0.0
	flash_overlay.z_index = 100
	canvas.add_child(flash_overlay)


func create_vitals(canvas: CanvasLayer) -> void:
	var bottom_hud := PanelContainer.new()

	bottom_hud.anchor_left = 0.5
	bottom_hud.anchor_right = 0.5
	bottom_hud.anchor_top = 1.0
	bottom_hud.anchor_bottom = 1.0

	bottom_hud.name = "VitalsHUD"
	bottom_hud.offset_left = -181
	bottom_hud.offset_right = 181
	bottom_hud.offset_top = -66
	bottom_hud.offset_bottom = -10
	bottom_hud.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bottom_hud.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE

	use_hud_style(bottom_hud)
	canvas.add_child(bottom_hud)

	var vitals_row := HBoxContainer.new()
	vitals_row.add_theme_constant_override("separation", 26)
	vitals_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_hud.add_child(vitals_row)
	create_revive_hud(vitals_row)
	var bottom_layout := VBoxContainer.new()
	bottom_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_layout.add_theme_constant_override("separation", 3)
	bottom_layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vitals_row.add_child(bottom_layout)
	create_potion_hud(vitals_row)

	level_label = Label.new()
	level_label.text = "Уровень: 1"
	level_label.add_theme_font_size_override("font_size", 14)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom_layout.add_child(level_label)

	health_bar_holder = Control.new()
	health_bar_holder.custom_minimum_size.y = 19.0
	health_bar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_layout.add_child(health_bar_holder)
	health_bar = EncounterMeter.new()
	health_bar.health = true
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_bar.max_value = game.player.max_health
	health_bar.value = game.player.health
	health_bar_holder.add_child(health_bar)
	health_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	health_bar.configure_player(Color("#50D59E"))
	health_values = Label.new()
	health_values.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	health_values.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	health_values.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_values.add_theme_font_size_override("font_size", 14)
	health_values.add_theme_color_override("font_outline_color", Color("#151224"))
	health_values.add_theme_constant_override("outline_size", 3)
	health_bar.add_child(health_values)
	health_values.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	experience_bar = EncounterMeter.new()
	experience_bar.experience = true
	experience_bar.configure_player(Color("#A779E0"))
	bottom_layout.add_child(experience_bar)

	update_experience_ui()
	update_health_ui(game.player.health, game.player.max_health)


func create_run_dialogs() -> void:
	modal_layer = CanvasLayer.new()
	modal_layer.layer = 2
	modal_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	game.add_child(modal_layer)
	game.pause_menu = preload("res://scenes/main_menu/pause_menu.tscn").instantiate()
	modal_layer.add_child(game.pause_menu)
	game.pause_menu.visibility_changed.connect(update_pause_stats)
	game.pause_menu.connect("end_run_requested", game.end_run_from_pause)

	game.choice_overlay = RewardCards.new()
	game.choice_overlay.run_traits = game.run_traits
	game.choice_overlay.chosen.connect(game.rewards.record_choice)
	modal_layer.add_child(game.choice_overlay)


func create_test_panel(canvas: CanvasLayer) -> void:
	var test_panel := PanelContainer.new()
	test_panel.name = "ArenaTestPanel"
	test_panel.position = Vector2(14, 150)
	test_panel.custom_minimum_size = Vector2(158, 0)
	_refresh_test_panel(test_panel)
	var refresh := _refresh_test_panel.bind(test_panel)
	GameSettings.settings_saved.connect(refresh)
	test_panel.tree_exiting.connect(func() -> void:
		GameSettings.settings_saved.disconnect(refresh)
	, CONNECT_ONE_SHOT)

	use_hud_style(test_panel)
	canvas.add_child(test_panel)

	var test_layout := VBoxContainer.new()
	test_panel.add_child(test_layout)

	var test_toggle := Button.new()
	test_toggle.name = "TestPanelToggle"
	test_toggle.text = "Тесты арены  ▸"
	test_toggle.tooltip_text = "Развернуть панель тестирования"
	test_toggle.toggle_mode = true
	test_toggle.custom_minimum_size.y = 32.0
	test_layout.add_child(test_toggle)
	GameSettings.use_navigation_focus_style(test_toggle)

	var test_scroll := ScrollContainer.new()
	test_scroll.name = "TestPanelBody"
	test_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	test_scroll.follow_focus = true
	test_scroll.hide()
	test_layout.add_child(test_scroll)
	var test_body := VBoxContainer.new()
	test_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	test_scroll.add_child(test_body)
	var testing_notice := Label.new()
	testing_notice.text = "Запуск теста отключает достижения до конца забега."
	testing_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	testing_notice.add_theme_font_size_override("font_size", 13)
	test_body.add_child(testing_notice)
	var build_panel := canvas.get_node("BuildHUD") as PanelContainer
	var place_tests := func() -> void:
		var top := maxf(145.0, alert_stack.position.y + alert_stack.size.y + 9.0)
		if notification_panel.visible and notification_panel.global_position.x < 330.0:
			top = maxf(top, notification_panel.global_position.y + notification_panel.size.y + 9.0)
		var bottom := build_panel.position.y - 8.0
		test_panel.position.y = minf(top, maxf(0.0, bottom - 70.0))
		var remaining := maxf(22.0, bottom - test_panel.position.y - 52.0)
		test_scroll.custom_minimum_size = Vector2(277.0, minf(remaining, test_body.get_combined_minimum_size().y))
		test_panel.call_deferred("reset_size")
	alert_stack.resized.connect(place_tests, CONNECT_DEFERRED)
	build_panel.resized.connect(place_tests, CONNECT_DEFERRED)
	notification_panel.resized.connect(place_tests, CONNECT_DEFERRED)
	notification_panel.visibility_changed.connect(place_tests, CONNECT_DEFERRED)
	game.get_viewport().size_changed.connect(place_tests, CONNECT_DEFERRED)
	place_tests.call_deferred()
	test_toggle.toggled.connect(func(expanded: bool) -> void:
		test_scroll.visible = expanded
		test_toggle.text = "Тесты арены  ▾" if expanded else "Тесты арены  ▸"
		test_toggle.tooltip_text = "Свернуть панель тестирования" if expanded else "Развернуть панель тестирования"
		place_tests.call_deferred()
	)

	var test_grid := GridContainer.new()
	test_grid.columns = 2
	test_grid.add_theme_constant_override("h_separation", 7)
	test_grid.add_theme_constant_override("v_separation", 6)
	test_body.add_child(test_grid)
	var actions := {
		"Тест: Портал": game.start_test_quest.bind(0),
		"Тест: Кристаллы": game.start_test_quest.bind(1),
		"Тест: Маги": game.start_test_quest.bind(2),
		"Тест: Шторм": game.start_test_quest.bind(3),
		ArenaBoss.FORGE_NAME: game.start_test_boss.bind(0),
		ArenaBoss.ECLIPSE_NAME: game.start_test_boss.bind(1),
		"Волна слаймов": game.test_slime_wave,
		"Залп метеоритов": game.test_meteor_volley,
		"Магнит и сферы": game.test_experience_magnet,
		"Огненный шар": game.test_fireball,
		"Арканная вспышка": game.test_arcane_flash,
	}
	for label in actions:
		var button := Button.new()
		button.text = label
		button.custom_minimum_size = Vector2(119, 27)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 13)
		button.pressed.connect(game._run_arena_test.bind(actions[label]))
		test_grid.add_child(button)
		GameSettings.use_navigation_focus_style(button)

	var stop_test_button := Button.new()
	stop_test_button.text = "Остановить тест"
	stop_test_button.custom_minimum_size.y = 28
	stop_test_button.add_theme_font_size_override("font_size", 13)
	stop_test_button.pressed.connect(game._run_arena_test.bind(game.stop_test_encounter))
	test_body.add_child(stop_test_button)
	GameSettings.use_navigation_focus_style(stop_test_button)
	game.test_status = Label.new()
	game.test_status.add_theme_font_size_override("font_size", 12)
	game.test_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	test_body.add_child(game.test_status)
	create_event_debug_controls(test_body)
	create_build_debug_controls(test_body)
	create_boss_attack_controls(test_body)
	create_performance_controls(test_body)
	test_body.minimum_size_changed.connect(place_tests, CONNECT_DEFERRED)


func _refresh_test_panel(panel: Control) -> void:
	panel.visible = GameSettings.values["trial_panel"] and not game.tutorial_run


func create_boss_attack_controls(body: VBoxContainer) -> void:
	var chooser := OptionButton.new()
	chooser.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	chooser.add_item("Боссы · отдельные атаки")
	var attacks := [
		["Кузня · Пепельный обстрел", "Кузня · Кузнечный удар", "Кузня · Магматический разлом",
			"Кузня · Волна жара", "Кузня · Извержение", "Кузня · Поток пламени", "Кузня · Перегрев"],
		["Ткачиха · скачок и луч", "Ткачиха · кольцо и всплески", "Ткачиха · перекрёстные лучи", "Ткачиха · паутина арены"],
	]
	for boss_index in range(attacks.size()):
		for pattern in range(attacks[boss_index].size()):
			chooser.add_item(attacks[boss_index][pattern], boss_index * 16 + pattern)
	body.add_child(chooser)

	var setup := HBoxContainer.new()
	body.add_child(setup)
	var range_pick := OptionButton.new()
	range_pick.add_item("Как спавн")
	range_pick.add_item("Близко", 150)
	range_pick.add_item("Средне", 290)
	range_pick.add_item("Далеко", 520)
	setup.add_child(range_pick)
	var phase := CheckButton.new()
	phase.text = "½ HP"
	setup.add_child(phase)
	var geometry := CheckButton.new()
	geometry.text = "Хитбоксы"
	body.add_child(geometry)

	chooser.item_selected.connect(func(selection: int) -> void:
		var id := chooser.get_item_id(selection)
		chooser.select(0)
		if selection > 0:
			var distance := 0 if range_pick.selected == 0 else range_pick.get_selected_id()
			game._run_arena_test(game.start_test_boss_attack.bind(id >> 4, id % 16, phase.button_pressed, geometry.button_pressed, distance))
	)


func create_performance_controls(body: VBoxContainer) -> void:
	var chooser := OptionButton.new()
	chooser.add_item("Нагрузка · выбери число врагов")
	for count in [100, 250, 500]:
		chooser.add_item("%d врагов · 6 с замера" % count, count)
	body.add_child(chooser)
	chooser.item_selected.connect(func(index: int) -> void:
		var count := chooser.get_item_id(index)
		chooser.select(0)
		if index > 0:
			game._run_arena_test(game.start_performance_test.bind(count))
	)


func create_build_debug_controls(body: VBoxContainer) -> void:
	var chooser := OptionButton.new()
	chooser.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	chooser.custom_minimum_size.x = 240.0
	chooser.add_item("Билды · выбери действие")
	var actions: Array = [["Пересчитать и показать билд", "inspect", ""],
		["Сбросить временные эффекты", "clear", ""], ["Открыть галерею иконок", "gallery", ""]]
	for id: String in RunTraits.ORIGINS:
		actions.append(["Обет · " + RunTraits.ORIGINS[id].name, "origin", id])
	for id: String in RunTraits.CARD_DATA:
		actions.append(["Улучшение · " + id, "card", id])
	for id: String in RunEvolutions.DATA:
		actions.append([RunEvolutions.DATA[id][0], "evolution", id])
	for id: String in RunDiscoveries.SYNERGIES:
		actions.append([RunDiscoveries.SYNERGIES[id][0], "synergy", id])
	for id: String in RunDiscoveries.CURSES:
		actions.append([RunDiscoveries.CURSES[id][0], "curse", id])
	for index in RunController.AbyssRoster.NAMES.size():
		actions.append(["Враг · " + RunController.AbyssRoster.NAMES[index], "abyss_enemy", str(index)])
	for id: String in RunDiscoveries.ELITES:
		actions.append([RunDiscoveries.ELITES[id][0], "elite", id])
	for id: String in RunDiscoveries.LEGACIES:
		actions.append([RunDiscoveries.LEGACIES[id][0], "legacy", id])
	actions.append(["Создать алтарь", "altar", ""])
	actions.append(["Создать проклятый сундук", "cache", ""])
	for entry: Array in actions:
		chooser.add_item(entry[0])
	body.add_child(chooser)
	chooser.item_selected.connect(func(index: int) -> void:
		chooser.select(0)
		if index > 0:
			var row: Array = actions[index - 1]
			game._run_arena_test(game.apply_build_debug.bind(row[1], row[2]))
	)


func open_build_gallery() -> void:
	var window := AcceptDialog.new()
	window.title = "Библиотека артов"
	window.process_mode = Node.PROCESS_MODE_ALWAYS
	window.exclusive = true
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(682, 440)
	var grid := GridContainer.new()
	grid.columns = 8
	scroll.add_child(grid)
	window.add_child(scroll)
	for index in range(64):
		for width in [32, 48]:
			var icon := TextureRect.new()
			icon.texture = BuildArt.tile(index)
			icon.custom_minimum_size = Vector2(width, width)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			grid.add_child(icon)
	game.add_child(window)
	game.get_tree().paused = true
	window.popup_centered()
	var dismiss := func() -> void:
		game.get_tree().paused = false
		window.queue_free()
	window.confirmed.connect(dismiss)
	window.canceled.connect(dismiss)


func create_event_debug_controls(body: VBoxContainer) -> void:
	var chooser := OptionButton.new()
	chooser.add_theme_font_size_override("font_size", 12)
	for row in ArenaEventDirector.EVENTS:
		chooser.add_item(row[0])
	chooser.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	body.add_child(chooser)
	var seed_row := HBoxContainer.new()
	body.add_child(seed_row)
	var fixed_seed := CheckBox.new()
	fixed_seed.text = "Фикс. сид"
	seed_row.add_child(fixed_seed)
	var seed_field := SpinBox.new()
	seed_field.min_value = 0.0
	seed_field.max_value = 2147483647.0
	seed_field.value = 42.0
	seed_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_row.add_child(seed_field)
	var launch := Button.new()
	launch.text = "Запустить событие"
	launch.pressed.connect(func() -> void:
		game._run_arena_test(game.start_test_event.bind(chooser.selected, fixed_seed.button_pressed, int(seed_field.value))))
	body.add_child(launch)
	var weights := Button.new()
	weights.text = "Веса и ограничения"
	weights.pressed.connect(show_event_debug_weights)
	body.add_child(weights)
	for button in [chooser, fixed_seed, launch, weights]:
		GameSettings.use_navigation_focus_style(button)


func show_event_debug_weights() -> void:
	var rows := game.event_director.inspect_weights(game.event_context())
	var lines := PackedStringArray()
	for row in rows:
		var data: Array = ArenaEventDirector.EVENTS[row.kind]
		var availability: String = "%.2f" % row.weight if row.reason.is_empty() else row.reason
		lines.append("%s · %s · %s" % [data[0], ArenaEventDirector.RARITIES[data[4]], availability])
	var window := AcceptDialog.new()
	window.title = "Генератор событий"
	window.borderless = true
	window.ok_button_text = "Закрыть"
	window.dialog_text = "ГЕНЕРАТОР СОБЫТИЙ\n\n" + "\n".join(lines)
	var dialog_theme := Theme.new()
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("#151024", 0.98)
	surface.border_color = Color("#9272BE")
	surface.set_border_width_all(1)
	surface.content_margin_left = 21.0
	surface.content_margin_right = 21.0
	surface.content_margin_top = 14.0
	surface.content_margin_bottom = 12.0
	dialog_theme.set_stylebox(&"panel", &"AcceptDialog", surface)
	window.theme = dialog_theme
	window.confirmed.connect(window.queue_free)
	window.canceled.connect(window.queue_free)
	game.add_child(window)
	SealFrame.dress(window.get_ok_button(), SealFrame.VIOLET, false, true)
	window.popup_centered()


func show_reward_notice(title: String, description: String = "") -> void:
	notification_panel.show()
	quest_label.text = title
	quest_description_label.text = description
	game.notification_timer.start(4.0)


func play_health_impact(amount: float) -> void:
	if health_impact_tween != null:
		health_impact_tween.kill()
	shift_health_bar(0.0)
	var strength := GameSettings.hit_effect_strength()
	if strength <= 0.0:
		return
	var amplitude := lerpf(3.0, 6.0, clampf(amount / (game.player.max_health * 0.30), 0.0, 1.0)) * strength
	health_impact_tween = game.create_tween()
	health_impact_tween.tween_method(func(phase: float) -> void:
		shift_health_bar(sin(phase * TAU * 2.0) * pow(1.0 - phase, 1.5) * amplitude), 0.0, 1.0, 0.21)
	health_impact_tween.tween_callback(shift_health_bar.bind(0.0))


func show_event(kind: int) -> void:
	event_icon.texture = EventArt.icon(kind)
	event_row.modulate.a = 0.0
	var appear := event_row.create_tween()
	appear.tween_property(event_row, "modulate:a", 1.0, 0.28)
	event_label.add_theme_color_override("font_color", Color(ArenaEventDirector.CATEGORY_COLORS[ArenaEventDirector.EVENTS[kind][3]]))
	event_row.show()
	event_icon.show()
	event_modifier_label.show()


func show_boss(boss: ArenaBoss) -> void:
	boss_title.text = boss.boss_name
	boss_title.modulate = boss.accent.lightened(0.44)
	boss_health.configure_boss(boss.fight_style == ArenaBoss.Style.ECLIPSE, boss.max_health, boss.health)


func show_trial(title: String, description: String) -> void:
	notification_panel.show()
	quest_label.text = title
	quest_description_label.text = description


func show_trial_failure() -> void:
	notification_panel.visible = true

	quest_label.text = "Задание провалено!"

	if game.current_quest_index == 1:
		quest_description_label.text = "Время вышло. Кристаллы маны исчезли."
	elif game.current_quest_index == 3:
		quest_description_label.text = "Магический шторм оказался слишком сильным."
	else:
		quest_description_label.text = "Задание не выполнено."

	if not game.is_test_quest and game.completed_since_boss == RunController.QUESTS_PER_BOSS:
		quest_description_label.text += "\nПровалов: %d. Босс усилен." % game.failed_since_boss


func start_trial_progress(limit: float) -> void:
	rift_progress_bar.configure_trial(game.current_quest_index, limit)
	rift_progress_bar.show()


func update_rift(progress: float, inside: bool) -> void:
	rift_progress_bar.value = progress
	if inside:
		quest_description_label.text = ("Закрытие портала: %.1f / %.1f" % [progress, RunController.RIFT_SEAL_TIME]).replace(".", ",") + " сек."
	else:
		quest_description_label.text = "Вернись в круг портала · прогресс сохранён" if progress > 0.0 else "Встань в круг портала, чтобы начать запечатывание"


func update_wall_alert(wall: SlimeWall) -> void:
	if wall == null:
		wall_alert.hide()
		return
	var time_left := wall.time_until_player()
	wall_alert.visible = time_left > -0.45
	if wall_alert.visible:
		var timing := "%d с" % ceili(time_left) if time_left > 0.5 else "СЕЙЧАС"
		wall_alert.text = "%s Волна слаймов · %s\nИщи зелёный просвет" % [game.direction_hint(-wall.direction), timing]
