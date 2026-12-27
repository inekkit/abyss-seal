extends RefCounted

const HeroRewards = preload("res://scripts/hero_rewards.gd")
const CombatStats = preload("res://scripts/combat_stats.gd")
const Characters = preload("res://scripts/player/characters.gd")
const CharacterAbility = preload("res://scripts/player/character_ability.gd")
const BuildChest = preload("res://scripts/build_chest.gd")
const RunTraits = preload("res://scripts/run_traits.gd")
const Mastery = preload("res://scripts/mastery.gd")
const JinwooCombat = preload("res://scripts/spells/jinwoo_combat.gd")
const RunDiscoveries = preload("res://scripts/run_discoveries.gd")
const RunEvolutions = preload("res://scripts/run_evolutions.gd")

var game: RunController
var pending_boss_reward := false
var pending_cursed_offer := false
var pending_vow_evolution := false
var selected_cards: Dictionary = {}
var history: Array[String] = []
var pending_quest_reward := false


func _init(controller: RunController) -> void:
	game = controller


func record_choice(category: String, title: String, description: String) -> void:
	history.append("%s · %s\n%s" % [category, title, description])
	selected_cards[category] = int(selected_cards.get(category, 0)) + 1


func show_origin_choices() -> void:
	game.choice_overlay.open_choice("Первый обет", "Выбери стиль боя до конца забега.")
	for id in game.run_traits.draft(RunTraits.ORIGINS.keys(), 3):
		var origin: Dictionary = RunTraits.ORIGINS[id]
		game.choice_overlay.add_choice_card({"id": id, "name": origin.name, "description": "%s\n\n%s" % [origin.effect, origin.direction], "icon_key": origin.icon}, choose_origin.bind(id), origin.color)
	game.choice_overlay.focus_card()


func choose_origin(id: String) -> void:
	if not RunTraits.ORIGINS.has(id) or not game.run_traits.origin.is_empty():
		return
	game.run_traits.origin = id
	match id:
		"glass":
			game.damage_multiplier *= 1.22
			var ratio: float = game.player.health / game.player.max_health
			game.player.max_health -= 12.0
			game.player.health = maxf(1.0, game.player.max_health * ratio)
			game.hud.update_health_ui(game.player.health, game.player.max_health)
		"swift":
			game.cooldown_multiplier *= 0.85
			game.damage_multiplier *= 0.92
		"mystic":
			game.abilities.shorten_cooldown(0.80)
			game.player.incoming_damage_multiplier *= 1.06
		"warden":
			game.player.incoming_damage_multiplier *= 0.85
			game.player.move_speed *= 0.94
		"hunter":
			game.attack_range_multiplier *= 1.22
			game.cooldown_multiplier *= 1.05
		"harvester":
			game.damage_multiplier *= 0.92
	game.update_spell_interval()
	game.hud.update_attack_range_hud()
	game.hud.update_build_hud()
	finish_upgrade_choice()


func show_upgrade_cards() -> void:
	game.choice_overlay.open_choice("Повышение уровня", "Уровень %d · Выбери одно улучшение" % game.player_level)

	var sweeping := game.has_sweep_attack()
	var weapon: String = {
		Characters.Kind.ARCANIST: "огненных шаров",
		Characters.Kind.ICE: "ледяных осколков",
		Characters.Kind.THUNDER: "ударов молнии",
		Characters.Kind.RUNES: "боевых рун",
		Characters.Kind.NAZUNA: "вампирских взмахов",
		Characters.Kind.REM: "ударов булавы",
		Characters.Kind.GOJO: "синих и красных сфер",
		Characters.Kind.EVA: "копья Лонгиния",
		Characters.Kind.RAM: "ветряных лезвий",
		Characters.Kind.FRIEREN: "Зольтраака",
		Characters.Kind.MARIN: "магических игл",
		Characters.Kind.JINWOO: "взмахов клинка",
		Characters.Kind.CAPRI: "цифровых импульсов",
	}.get(game.abilities.kind, "атак")
	var speed_description := "Пауза между основными атаками −%d%%"
	if game.abilities.eva != null:
		speed_description += ". Ева быстрее замахивается копьём."
	elif game.abilities.kind == Characters.Kind.REM:
		speed_description += ". Рем быстрее вращает булаву."
	var upgrades := [
		{"id": "damage", "name": "Сила %s" % weapon, "description": "Урон %s +%%d%%%%" % weapon},
		{"id": "cooldown", "name": "Скорость применения", "description": speed_description},
		{
			"id": "range",
			"name": "Широкое копьё" if game.abilities.eva != null else ("Длинный взмах" if sweeping else "Дальнобойные чары"),
			"description": "Ширина копья и радиус поиска цели +%d%%" if game.abilities.eva != null else ("Дальность взмаха +%d%%" if sweeping else "Дальность основных атак +%d%%"),
		},
	]
	if game.abilities.kind == Characters.Kind.REM:
		upgrades.append({"id": "flail_size", "name": "Тяжёлое звено", "description": "Размер булавы и её область контакта +%d%%"})
	elif game.abilities.kind == Characters.Kind.NAZUNA:
		upgrades.append({"id": "splash_power", "name": "Алый след", "description": "Урон взмаха по второстепенным целям +%d%%"})
	elif game.abilities.kind == Characters.Kind.FRIEREN:
		upgrades.append({"id": "beam_width", "name": "Широкий Зольтраак", "description": "Ширина луча Зольтраака +%d%%"})
	elif game.abilities.kind == Characters.Kind.MARIN:
		upgrades.append({"id": "marin_burst", "name": "Свободный крой", "description": "Радиус разрыва стежков +%d%%"})
	elif game.jinwoo_combat != null:
		upgrades.append({"id": "jinwoo_venom", "name": "Ядовитый клык", "description": "Урон яда за тик +%d%%"})
	elif game.abilities.kind == Characters.Kind.CAPRI:
		upgrades.append({"id": "capri_trace", "name": "Длинная трасса", "description": "Метка Капри держится на %d%% дольше."})
	else:
		var specialty: Array = HeroRewards.LEVEL[game.abilities.kind]
		if signature_bonus_limit(specialty[0]) > 0:
			upgrades.append({"id": specialty[0], "name": specialty[1], "description": specialty[2]})
	if game.jinwoo_combat != null and game.current_attack_range(false, false) >= JinwooCombat.MAX_BLADE_REACH:
		upgrades = upgrades.filter(func(upgrade: Dictionary) -> bool: return upgrade["id"] != "range")
	if game.crit_chance < CombatStats.MAX_CRIT_CHANCE - 0.0001:
		upgrades.append({"id": "crit_chance", "name": "Точное попадание", "description": "Шанс критического удара: %d%% → %d%%."})
	if game.crit_damage < CombatStats.MAX_CRIT_DAMAGE - 0.0001:
		upgrades.append({"id": "crit_damage", "name": "Разящий удар", "description": "Критический урон: %d%% → %d%% от обычного."})
	if game.cooldown_multiplier <= RunController.MIN_AUTOATTACK_COOLDOWN_SCALE:
		upgrades = upgrades.filter(func(upgrade: Dictionary) -> bool: return upgrade["id"] != "cooldown")
	if game.ultimate_upgrades < RunController.MAX_ULTIMATE_UPGRADES and can_upgrade_ultimate():
		var bonus_description := "Перезарядка уникальной способности −%d%%"
		if uses_berserk():
			bonus_description = "Длительность берсерка +%d%% (макс. 8 с)"
		upgrades.append({
			"id": "ultimate",
			"name": str(game.abilities.profile.get("ability", "Уникальная способность")),
			"description": bonus_description,
		})
	var signature_ids := ["flail_size", "splash_power", "beam_width", "marin_burst", "jinwoo_venom", "capri_trace"]
	if HeroRewards.LEVEL.has(game.abilities.kind):
		signature_ids.append(HeroRewards.LEVEL[game.abilities.kind][0])
	for entry in upgrades:
		entry["signature"] = entry.id in signature_ids
	for option in RunTraits.COMMON:
		if game.player_level < int(option[4]) or game.run_traits.rank(option[0]) >= int(option[5]):
			continue
		if option[0] == "projectile_speed" and (not uses_projectile_speed() or game.projectile_speed_multiplier > 1.80 / 1.08):
			continue
		upgrades.append({"id": option[0], "name": option[1], "description": option[2], "icon_key": option[3], "fixed": true})
	upgrades.append_array(game.run_traits.available_perks(game.player_level, game.run_trials))
	for card: Dictionary in upgrades:
		if card.id == "long_strike":
			card.description = game.long_strike_description()
		elif card.id == "experience":
			var rank := game.run_traits.rank("experience")
			card.description = "Доп. опыт с каждой пятой сферы: +%d → +%d ед." % [rank, rank + 1]
	var special := {}
	if not game.player.revive_spent and not game.player.revive_available and game.player_level >= 6 and randf() < 0.025:
		special = {"id": "second_chance", "name": "Второй шанс", "description": "Один раз за забег спасает от смерти, возвращает 40% здоровья и даёт защиту на 1,6 с."}
	elif game.run_traits.rank("recovery") < 4 and game.player.health / game.player.max_health <= 0.40 and randf() < 0.38:
		special = {"id": "recovery", "name": "Запас жизни", "description": "Максимум здоровья +12 HP. Сразу восстанавливает 30 HP."}
	elif game.player_level >= 8 and randf() < 0.18:
		var bargains: Array[Dictionary] = []
		if not game.keeper_bargain:
			bargains.append({"id": "keeper_bargain", "name": "Осколки жизни", "description": "Ниже 50% HP каждая восьмая сфера лечит 4 HP. Урон атак −5%.", "icon_fallback": 5})
		if not game.precision_bargain:
			var penalty := "дальность основных атак" if game.abilities.eva == null else "ширина копья и радиус поиска цели"
			bargains.append({"id": "precision_bargain", "name": "Тесный круг", "description": "Урон атак +14%%, %s −10%%." % penalty, "icon_fallback": 0})
		if not bargains.is_empty():
			special = bargains.pick_random()
	var spell_offers := game.evolutions.spell_offers(game.abilities.kind, game.run_traits.purchases)
	var normal_slots := 3 - spell_offers.size() - int(not special.is_empty())
	var candidates: Array[Dictionary] = []
	for upgrade: Dictionary in upgrades:
		var rarity := roll_upgrade_rarity(randi_range(1, 100))
		var fixed: bool = upgrade.get("fixed", false)
		var bonus := 0 if fixed else level_bonus(upgrade.id, rarity["bonus"])
		if not fixed and bonus <= 0:
			continue
		var card := upgrade.duplicate()
		card["description"] = upgrade.description if fixed else describe_level_upgrade(upgrade, bonus)
		card["rarity"] = ("Редкое" if card.get("perk", false) else "Обычное") if fixed else rarity["name"]
		card["accent"] = (RunTraits.ORIGINS[game.run_traits.origin].color if card.get("perk", false) else Color("#B899E6")) if fixed else rarity["color"]
		card["bonus"] = bonus
		candidates.append(card)
	var drafted := 0
	for card: Dictionary in game.run_traits.draft_upgrades(candidates, normal_slots, game.player_level):
		drafted += 1
		game.choice_overlay.add_choice_card(card, choose_upgrade.bind(card.id, card.bonus), card.accent)
	for id in spell_offers:
		game.choice_overlay.add_choice_card(RunEvolutions.card(id, "Эволюция чар"), choose_upgrade.bind(id, 0), Color("#9BD4FF"))
	if drafted == 0 and special.is_empty() and spell_offers.is_empty():
		special = {"id": "recovery_only", "name": "Передышка", "description": "Восстанавливает 24 HP.", "icon_key": "regeneration"}
	if not special.is_empty():
		var legendary: bool = special["id"] == "second_chance"
		if not special.has("rarity"):
			special["rarity"] = "Легендарное" if legendary else "Редкое"
		game.choice_overlay.add_choice_card(special, choose_upgrade.bind(special["id"], 0), Color("#FFC876") if legendary else Color("#79CFFF"))
	game.choice_overlay.focus_card()


func uses_projectile_speed() -> bool:
	return game.abilities.kind in [Characters.Kind.ARCANIST, Characters.Kind.ICE, Characters.Kind.RUNES,
		Characters.Kind.GOJO, Characters.Kind.EVA, Characters.Kind.RAM, Characters.Kind.MARIN, Characters.Kind.CAPRI]


func signature_bonus_limit(id: String) -> int:
	var bounds: Array = {
		"cinder_radius": [game.cinder_radius_scale, 2.0],
		"ice_hold": [game.ice_duration_scale, 1.90],
		"thunder_radius": [game.projectile_speed_multiplier, 1.80],
		"wind_speed": [game.projectile_speed_multiplier, 1.80],
		"rune_power": [game.rune_damage_scale, 1.65],
		"red_reach": [game.red_radius_scale, 1.90],
		"pierce_power": [game.spear_followthrough, 1.45],
	}.get(id, [])
	if bounds.is_empty():
		return 100
	return maxi(0, floori((float(bounds[1]) / float(bounds[0]) - 1.0) * 100.0 + 0.00001))


func level_bonus(id: String, rolled: int) -> int:
	var current := 1.0
	var maximum := 2.0
	match id:
		"crit_chance":
			return mini(ceili(rolled * 0.19), floori((CombatStats.MAX_CRIT_CHANCE - game.crit_chance) * 100.0 + 0.0001))
		"crit_damage":
			return mini(roundi(rolled * 0.78), floori((CombatStats.MAX_CRIT_DAMAGE - game.crit_damage) * 100.0 + 0.0001))
		"cooldown":
			return mini(roundi(rolled * 0.57), floori((1.0 - RunController.MIN_AUTOATTACK_COOLDOWN_SCALE / game.cooldown_multiplier) * 100.0 + 0.0001))
		"ultimate":
			if uses_berserk():
				return mini(roundi(rolled * 0.60), floori((game.abilities.eva.MAX_BERSERK_DURATION / game.abilities.eva.berserk_duration - 1.0) * 100.0 + 0.0001))
			return mini(roundi(rolled * 0.65), floori((1.0 - game.abilities.minimum_cooldown() / game.abilities.get_cooldown()) * 100.0 + 0.0001))
		"damage":
			current = game.damage_multiplier
			maximum = 4.25
		"range":
			current = game.attack_range_multiplier
			maximum = 2.10
			if game.jinwoo_combat != null:
				maximum = minf(maximum, current * JinwooCombat.MAX_BLADE_REACH / game.current_attack_range(false, false))
		"beam_width":
			current = game.beam_width_multiplier
		"marin_burst":
			current = game.marin_threadwork.burst_scale
		"jinwoo_venom":
			current = game.jinwoo_combat.venom_scale
		"capri_trace":
			current = game.capri_trace_scale
		"splash_power":
			current = game.nazuna_splash_power
		"flail_size":
			current = game.abilities.rem_flail_radius / CharacterAbility.REM_FLAIL_RADIUS
			maximum = minf(2.0, game.current_attack_range(false, false) * 0.45 / CharacterAbility.REM_FLAIL_RADIUS)
		_:
			return mini(roundi(rolled * 0.84), signature_bonus_limit(id))
	var diminishing := 1.0 - 0.72 * smoothstep(1.35, maximum, current)
	return mini(roundi(rolled * diminishing), floori((maximum / current - 1.0) * 100.0 + 0.0001))


func describe_level_upgrade(upgrade: Dictionary, bonus: int) -> String:
	var pattern: String = upgrade["description"]
	match upgrade["id"]:
		"crit_chance":
			return pattern % [roundi(game.crit_chance * 100.0), roundi(game.crit_chance * 100.0) + bonus]
		"crit_damage":
			return pattern % [roundi(game.crit_damage * 100.0), roundi(game.crit_damage * 100.0) + bonus]
	return pattern % bonus


func roll_upgrade_rarity(roll: int) -> Dictionary:
	var thresholds := Mastery.rarity_thresholds(int(game.mastery_ranks.get("luck", 0)))
	if roll <= thresholds.x:
		return {"name": "Обычное", "bonus": randi_range(6, 8), "color": Color("#BA98D4")}
	if roll <= thresholds.y:
		return {"name": "Редкое", "bonus": randi_range(9, 12), "color": Color("#79CFFF")}
	if roll <= thresholds.z:
		return {"name": "Эпическое", "bonus": randi_range(13, 17), "color": Color("#D08AF4")}
	return {"name": "Легендарное", "bonus": randi_range(18, 24), "color": Color("#FFC876")}


func choose_upgrade(upgrade_id: String, percent: int) -> void:
	if RunEvolutions.DATA.has(upgrade_id):
		if upgrade_id not in game.evolutions.spell_offers(game.abilities.kind, game.run_traits.purchases):
			return
		game.evolutions.weapon = upgrade_id
		game.record_build_discovery(upgrade_id)
		game.hud.update_build_hud()
		game.hud.show_combat_feedback(RunEvolutions.DATA[upgrade_id][0])
		finish_upgrade_choice()
		return
	if game.run_traits.is_perk(upgrade_id) and not game.run_traits.available_perks(game.player_level, game.run_trials).any(
			func(option: Dictionary) -> bool: return option.id == upgrade_id):
		return
	game.run_traits.learn(upgrade_id)
	var bonus := percent / 100.0
	match upgrade_id:
		"crit_chance":
			game.crit_chance = minf(game.crit_chance + bonus, CombatStats.MAX_CRIT_CHANCE)
		"crit_damage":
			game.crit_damage = minf(game.crit_damage + bonus, CombatStats.MAX_CRIT_DAMAGE)
		"damage":
			game.damage_multiplier *= 1.0 + bonus

		"cooldown":
			game.cooldown_multiplier = maxf(RunController.MIN_AUTOATTACK_COOLDOWN_SCALE, game.cooldown_multiplier * (1.0 - bonus))
			game.update_spell_interval()

		"ultimate":
			if game.ultimate_upgrades < RunController.MAX_ULTIMATE_UPGRADES:
				game.ultimate_upgrades += 1
				upgrade_ultimate(bonus)
		"cinder_radius":
			game.cinder_radius_scale *= 1.0 + bonus
		"ice_hold":
			game.ice_duration_scale *= 1.0 + bonus
		"rune_power":
			game.rune_damage_scale *= 1.0 + bonus
		"red_reach":
			game.red_radius_scale *= 1.0 + bonus
		"pierce_power":
			game.spear_followthrough *= 1.0 + bonus
		"thunder_radius", "wind_speed":
			game.projectile_speed_multiplier *= 1.0 + bonus

		"range":
			game.attack_range_multiplier *= 1.0 + bonus
			game.hud.update_attack_range_hud()
		"beam_width":
			game.beam_width_multiplier *= 1.0 + bonus
		"marin_burst":
			if game.marin_threadwork != null:
				game.marin_threadwork.burst_scale *= 1.0 + bonus
		"jinwoo_venom":
			if game.jinwoo_combat != null:
				game.jinwoo_combat.venom_scale *= 1.0 + bonus
		"capri_trace":
			game.capri_trace_scale *= 1.0 + bonus
		"recovery":
			game.player.max_health += 12.0
			game.player.restore_health(30.0)
		"recovery_only":
			game.player.restore_health(24.0)
		"second_chance":
			game.player.revive_available = true
			game.hud.show_combat_feedback("Второй шанс · готов к срабатыванию")
		"keeper_bargain":
			game.keeper_bargain = true
			game.damage_multiplier *= 0.95
		"precision_bargain":
			game.precision_bargain = true
			game.damage_multiplier *= 1.14
			game.attack_range_multiplier *= 0.90
			game.hud.update_attack_range_hud()
		"flail_size":
			game.abilities.rem_flail_radius = minf(game.abilities.rem_flail_radius * (1.0 + bonus), game.current_attack_range(false, false) * 0.45)
		"splash_power":
			game.nazuna_splash_power *= 1.0 + bonus
		"vitality":
			game.player.max_health += 8.0
			game.hud.update_health_ui(game.player.health, game.player.max_health)
		"vow_guard":
			game.player.incoming_damage_multiplier *= 0.97
		"magnet":
			for orb in game.get_tree().get_nodes_in_group("experience_orbs"):
				orb.magnet_radius += 24.0
		"projectile_speed":
			game.projectile_speed_multiplier = minf(1.80, game.projectile_speed_multiplier * 1.08)
		"lethal_focus":
			game.damage_multiplier *= 1.14
			var limit: float = game.player.max_health * 0.93
			game.player.health *= 0.93
			game.player.max_health = limit
			game.hud.update_health_ui(game.player.health, limit)
		"arcane_expansion":
			game.apply_vow_area_upgrade()

	game.hud.update_build_hud()
	finish_upgrade_choice()


func uses_berserk() -> bool:
	return game.abilities.eva != null and game.abilities.eva.variant == Characters.EvaVariant.UNIT_01


func can_upgrade_ultimate() -> bool:
	if uses_berserk():
		return game.abilities.eva.berserk_duration < game.abilities.eva.MAX_BERSERK_DURATION
	return game.abilities.get_cooldown() > game.abilities.minimum_cooldown()


func upgrade_ultimate(bonus: float) -> void:
	if uses_berserk():
		game.abilities.eva.extend_berserk(1.0 + bonus)
	else:
		game.abilities.shorten_cooldown(1.0 - bonus)
	game.hud.update_ability_hud(0.0)


func show_quest_reward_cards() -> bool:
	var available_rewards: Array[Dictionary] = []
	if game.run_traits.rank("trial_dodge") < RunController.TRIAL_DODGE_RANK_LIMIT and game.player.dodge_chance < CombatStats.MAX_DODGE_CHANCE - 0.0001:
		available_rewards.append({"id": "trial_dodge", "name": "След миража", "description":
			"Шанс уклонения от входящего урона: %d%% → %d%%." % [
				roundi(game.player.dodge_chance * 100.0),
				roundi(minf(game.player.dodge_chance + RunController.TRIAL_DODGE_BONUS, CombatStats.MAX_DODGE_CHANCE) * 100.0),
			]})

	if game.abilities.kind == Characters.Kind.RUNES:
		for option in HeroRewards.RUNE_TRIALS:
			var rank := game.rune_spiral_rank if option[0] == "rune_spiral" else game.rune_echo_rank
			if rank < 2:
				available_rewards.append({
					"id": option[0], "name": option[1], "icon_key": option[2],
					"description": "%s (%d/2)" % [option[3][rank], rank + 1],
				})
		if game.rune_count < RunController.MAX_RUNES:
			var next_count := mini(game.rune_count + RunController.RUNE_STEP, RunController.MAX_RUNES)
			available_rewards.append({
				"id": "rune_ring",
				"name": "Рунный венец",
				"description": "Рун в каждом залпе: %d → %d (максимум: %d)." % [
					game.rune_count, next_count, RunController.MAX_RUNES,
				],
			})
	elif game.has_sweep_attack():
		var reach := game.current_attack_range(false, false)
		if game.sweep_rank < RunController.MAX_SWEEP_RANK and (game.jinwoo_combat == null or reach < JinwooCombat.MAX_BLADE_REACH):
			var next_reach := reach + RunController.SWEEP_REACH_STEP * game.attack_range_multiplier
			if game.jinwoo_combat != null:
				next_reach = minf(next_reach, JinwooCombat.MAX_BLADE_REACH)
			available_rewards.append({
				"id": "sweep_range",
				"name": "Клык охотника" if game.jinwoo_combat != null else "Широкий взмах",
				"description": "Дальность: %d → %d ед. (%d/%d)." % [
					roundi(reach), roundi(next_reach), game.sweep_rank + 1, RunController.MAX_SWEEP_RANK,
				],
			})
	elif game.projectile_count < RunController.MAX_PROJECTILES:
		var unit := "ударов молнии" if game.abilities.kind == Characters.Kind.THUNDER else "снарядов"
		unit = {
			Characters.Kind.ARCANIST: "огненных шаров",
			Characters.Kind.ICE: "ледяных осколков",
			Characters.Kind.EVA: "копий Лонгиния",
			Characters.Kind.GOJO: "сфер",
			Characters.Kind.RAM: "ветряных лезвий",
			Characters.Kind.FRIEREN: "лучей Зольтраака",
			Characters.Kind.MARIN: "игл в веере",
			Characters.Kind.CAPRI: "цифровых импульсов",
		}.get(game.abilities.kind, unit)
		available_rewards.append({
			"id": "multi_shot",
			"name": "Запас игл" if game.abilities.kind == Characters.Kind.MARIN else "Раздвоение чар",
			"description": "Число %s за залп: %d → %d." % [unit, game.projectile_count, game.projectile_count + 1]
		})

	if game.auto_heal_percent + 0.0001 < RunController.AUTO_HEAL_MAX_PERCENT:
		var next_heal_percent := (game.auto_heal_percent + RunController.AUTO_HEAL_STEP_PERCENT) * 100.0
		available_rewards.append({
			"id": "auto_heal",
			"name": "Живительный поток",
			"description": "Автоматически восстанавливает " + str(int(round(next_heal_percent))) + "% здоровья каждые " + str(int(RunController.AUTO_HEAL_INTERVAL)) + " сек."
		})

	if not game.mass_kill_unlocked:
		available_rewards.append({
			"id": "mass_kill",
			"name": "Арканная вспышка",
			"description": "Раз в %d с бьёт обычных врагов в радиусе %d ед. Урон каждому: %d + %d%% его макс. HP." % [int(RunController.MASS_KILL_INTERVAL), int(RunController.ARCANE_FLASH_RADIUS), int(RunController.ARCANE_FLASH_BASE_DAMAGE), roundi(RunController.ARCANE_FLASH_HEALTH_FRACTION * 100.0)]
		})

	if available_rewards.is_empty() and game.hero_trial_perk:
		game.hud.show_reward_notice("Все награды за испытания достигнуты", "Испытание засчитано.")
		return false
	if game.choice_overlay.visible:
		pending_quest_reward = true
		return true

	game.choice_overlay.open_choice("Награда за испытание", "Выбери одну награду. Некоторые можно усилить в следующих испытаниях.")
	available_rewards.assign(game.run_traits.draft_upgrades(available_rewards, 3, game.player_level))
	if not game.hero_trial_perk:
		available_rewards.push_front(HeroRewards.card("hero_trial", HeroRewards.TRIAL[game.abilities.kind], HeroRewards.trial_icon(game.abilities.kind)))
	for reward in available_rewards.slice(0, 3):
		game.choice_overlay.add_choice_card(reward, choose_quest_reward.bind(reward["id"]), Color("#B797E4"))
	game.choice_overlay.focus_card()
	return true


func choose_quest_reward(reward_id: String) -> void:
	if reward_id == "trial_dodge" and (game.run_traits.rank(reward_id) >= RunController.TRIAL_DODGE_RANK_LIMIT or game.player.dodge_chance >= CombatStats.MAX_DODGE_CHANCE):
		return
	game.run_traits.learn(reward_id)
	match reward_id:
		"trial_dodge":
			game.player.dodge_chance = minf(CombatStats.MAX_DODGE_CHANCE, game.player.dodge_chance + RunController.TRIAL_DODGE_BONUS)
			game.run_traits.learn("dodge")
		"hero_trial":
			game.hero_trial_perk = true
			match game.abilities.kind:
				Characters.Kind.RUNES:
					game.attack_range_multiplier *= 1.15
				Characters.Kind.REM:
					game.abilities.rem_flail_radius *= 1.20
				Characters.Kind.MARIN:
					game.marin_threadwork.burst_scale *= 1.24
				Characters.Kind.JINWOO:
					game.jinwoo_combat.venom_scale *= 1.20
			game.hud.update_attack_range_hud()
		"rune_spiral":
			if game.abilities.kind == Characters.Kind.RUNES:
				game.rune_spiral_rank = mini(game.rune_spiral_rank + 1, 2)
		"rune_echo":
			if game.abilities.kind == Characters.Kind.RUNES:
				game.rune_echo_rank = mini(game.rune_echo_rank + 1, 2)
		"rune_ring":
			if game.abilities.kind == Characters.Kind.RUNES:
				game.rune_count = mini(game.rune_count + RunController.RUNE_STEP, RunController.MAX_RUNES)

		"sweep_range":
			if game.has_sweep_attack():
				game.sweep_rank = mini(game.sweep_rank + 1, RunController.MAX_SWEEP_RANK)
				game.hud.update_attack_range_hud()

		"multi_shot":
			game.projectile_count = mini(game.projectile_count + 1, RunController.MAX_PROJECTILES)
			print("Награда: количество снарядов = ", game.projectile_count)

		"auto_heal":
			game.auto_heal_percent = minf(
				snappedf(game.auto_heal_percent + RunController.AUTO_HEAL_STEP_PERCENT, RunController.AUTO_HEAL_STEP_PERCENT),
				RunController.AUTO_HEAL_MAX_PERCENT
			)

			if game.auto_heal_percent > 0.0 and game.auto_heal_timer != null:
				if game.auto_heal_timer.is_stopped():
					game.auto_heal_timer.start()

			print("Награда: автоматическое лечение = ", game.auto_heal_percent * 100.0, "%")

		"mass_kill":
			if game.mass_kill_unlocked:
				return

			game.mass_kill_unlocked = true

			if game.mass_kill_timer != null:
				game.mass_kill_timer.start(RunController.MASS_KILL_INTERVAL)

			print("Награда: Арканная вспышка разблокирована.")

	game.hud.update_reward_progress_ui()
	close_reward_cards()


func close_reward_cards() -> void:

	game.notification_timer.stop()
	game.hud.show_reward_notice("Награда получена!", "")
	finish_upgrade_choice()


func show_boss_reward() -> void:
	game.choice_overlay.open_choice("Реликвия босса", "Выбери один дар до конца забега.")
	var relics: Array[Dictionary] = []
	if can_upgrade_ultimate():
		relics.append({"id": "focus", "name": "Осколок вечности", "description": "Берсерк длится на 20% дольше (макс. 8 с)." if uses_berserk() else "Перезарядка способности: " + cooldown_change(0.20)})
	if game.boss_guard_rank < 3:
		relics.append({"id": "guard", "name": "Печать покрова", "description": "Снижает входящий урон на 12%% (%d/3)." % (game.boss_guard_rank + 1)})
	if game.boss_stride_rank < RunController.MAX_BOSS_STRIDE_RANK:
		relics.append({
			"id": "stride",
			"name": "След скитальца",
			"description": "Скорость передвижения +%d%% (%d/%d)." % [
				roundi(RunController.BOSS_STRIDE_BONUS * 100.0), game.boss_stride_rank + 1, RunController.MAX_BOSS_STRIDE_RANK,
			],
		})
	if game.abilities.kind == Characters.Kind.NAZUNA and not game.nazuna_double_slash:
		relics.push_front({
			"id": "double_slash",
			"name": "Двойной взмах",
			"description": "Назуна одновременно наносит удар вперёд и назад. Действует до конца забега.",
		})
	if game.abilities.kind == Characters.Kind.REM and game.abilities.rem_spin_turns == 1:
		relics.push_front({
			"id": "double_spin",
			"name": "Двойной оборот",
			"description": "Булава делает два полных оборота и повторно ранит врагов при касании.",
		})
	if game.abilities.kind == Characters.Kind.RAM and game.ram_wind_pierce == 3:
		relics.push_front({
			"id": "ram_wind",
			"name": "Пронзающий шквал",
			"description": "Лезвие ветра пробивает до пяти врагов и медленнее теряет урон.",
		})
	if game.abilities.kind == Characters.Kind.NAZUNA and not game.abilities.nazuna_swarm_enhanced:
		relics.push_front({
			"id": "blood_swarm",
			"name": "Багровый рой",
			"description": "Радиус Ночного пира +24%. Предел исцеления за рой повышается с 32 до 48 HP.",
		})
	if game.marin_threadwork != null and game.marin_threadwork.stitches_required == 3:
		relics = game.run_traits.draft_upgrades(relics, relics.size(), game.player_level)
		relics = relics.slice(0, 2)
		relics.push_front({
			"id": "marin_double_stitch",
			"name": "Двойной стежок",
			"description": "Разрыв нити с площадным уроном срабатывает при двух стежках даже по живой цели.",
		})
	if game.jinwoo_combat != null and game.jinwoo_combat.shadow_limit < JinwooCombat.UPGRADED_SHADOW_LIMIT:
		relics = game.run_traits.draft_upgrades(relics, relics.size(), game.player_level)
		relics = relics.slice(0, 2)
		relics.push_front({
			"id": "jinwoo_legion",
			"name": "Легион Монарха",
			"description": "«Восстань» поднимает до четырёх теней за раз.",
		})
	if game.abilities.kind == Characters.Kind.CAPRI and game.capri_overload_scale == 1.0:
		relics = game.run_traits.draft_upgrades(relics, relics.size(), game.player_level)
		relics = relics.slice(0, 2)
		relics.push_front({
			"id": "capri_network", "name": "Расширенный контур",
			"description": "Радиус Перегрузки +25% до конца забега.",
		})
	var distinctive: Array = HeroRewards.EVA[game.abilities.eva.variant] if game.abilities.eva != null else HeroRewards.BOSS.get(game.abilities.kind, [])
	if not distinctive.is_empty() and not game.hero_boss_perk:
		relics.push_front(HeroRewards.card("hero_boss", distinctive, HeroRewards.boss_icon(game.abilities.kind, -1 if game.abilities.eva == null else game.abilities.eva.variant)))
	if game.player.dodge_chance < CombatStats.MAX_DODGE_CHANCE - 0.0001:
		var gain := minf(CombatStats.RELIC_DODGE, CombatStats.MAX_DODGE_CHANCE - game.player.dodge_chance)
		relics.insert(mini(1, relics.size()), {"id": "dodge", "name": "Шаг сквозь тень", "description": "Шанс уклонения: %d%% → %d%%. Максимум: 67%%." % [roundi(game.player.dodge_chance * 100.0), roundi((game.player.dodge_chance + gain) * 100.0)], "icon_fallback": 7})
	if relics.size() < 2:
		relics.append({"id": "force", "name": "Сердце короны", "description": "Урон атак +6% до конца забега.", "icon_fallback": 0})
	var legacy_ids: Array = RunDiscoveries.LEGACIES.keys().filter(func(id: String) -> bool:
		return RunDiscoveries.LEGACIES[id][3] == game.discoveries.last_boss and id not in game.discoveries.legacies
	)
	if not legacy_ids.is_empty():
		relics.insert(mini(1, relics.size()), RunDiscoveries.card(legacy_ids[game.run_traits.rng.randi_range(0, legacy_ids.size() - 1)], RunDiscoveries.LEGACIES, "Наследие"))
	for relic in relics.slice(0, 3):
		game.choice_overlay.add_choice_card(relic, choose_boss_relic.bind(relic["id"]), Color("#F2BE7F"))
	game.choice_overlay.focus_card()


func choose_boss_relic(relic: String) -> void:
	if RunDiscoveries.LEGACIES.has(relic) and relic not in game.discoveries.legacies:
		game.discoveries.legacies.append(relic)
		game.record_build_discovery(relic)
	game.run_traits.learn(relic)
	match relic:
		"dodge":
			game.player.dodge_chance = minf(CombatStats.MAX_DODGE_CHANCE, game.player.dodge_chance + CombatStats.RELIC_DODGE)
		"hero_boss":
			game.hero_boss_perk = true
			match game.abilities.kind:
				Characters.Kind.ARCANIST:
					game.cinder_radius_scale *= 1.35
				Characters.Kind.ICE:
					game.abilities.frost_radius *= 1.25
				Characters.Kind.THUNDER:
					game.abilities.lightning_limit += 2
				Characters.Kind.RUNES:
					game.abilities.ward_radius *= 1.30
				Characters.Kind.EVA:
					game.abilities.eva.form_relic = true
		"focus":
			upgrade_ultimate(0.20)
		"guard":
			if game.boss_guard_rank < 3:
				game.boss_guard_rank += 1
				game.player.incoming_damage_multiplier *= 0.88
		"force":
			game.damage_multiplier *= 1.06
		"stride":
			if game.boss_stride_rank < RunController.MAX_BOSS_STRIDE_RANK:
				game.boss_stride_rank += 1
				game.player.move_speed *= 1.0 + RunController.BOSS_STRIDE_BONUS
		"double_slash":
			if game.abilities.kind == Characters.Kind.NAZUNA:
				game.nazuna_double_slash = true
				game.hud.update_attack_range_hud()
		"double_spin":
			if game.abilities.kind == Characters.Kind.REM:
				game.abilities.rem_spin_turns = 2
				game.hud.update_attack_range_hud()
		"ram_wind":
			if game.abilities.kind == Characters.Kind.RAM:
				game.ram_wind_pierce = 5
				game.hud.update_attack_range_hud()
		"marin_double_stitch":
			if game.marin_threadwork != null:
				game.marin_threadwork.stitches_required = 2
				game.hud.update_attack_range_hud()
		"jinwoo_legion":
			if game.jinwoo_combat != null:
				game.jinwoo_combat.shadow_limit = JinwooCombat.UPGRADED_SHADOW_LIMIT
				game.hud.update_attack_range_hud()
		"capri_network":
			game.capri_overload_scale = 1.25
		"blood_swarm":
			if game.abilities.kind == Characters.Kind.NAZUNA:
				game.abilities.nazuna_swarm_enhanced = true
	finish_upgrade_choice()


func open_build_chest() -> void:
	if not is_instance_valid(game.build_chest) or game.build_chest.global_position.distance_to(game.player.global_position) > BuildChest.OPEN_RANGE:
		return

	game.build_chest.queue_free()
	game.build_chest = null
	if game.achievement_run:
		Achievements.add_stat("chests")
	game.hud.update_build_hud()
	game.choice_overlay.open_choice("Сундук с реликвиями", "Выбери печать или усили ветку. Две ветки II уровня открывают синергию.")
	var branch_ids := RunController.BUILD_BRANCHES.keys().filter(func(id: String) -> bool: return game.build_ranks[id] < RunController.MAX_BUILD_RANK)
	var sigils := game.run_traits.draft(game.run_traits.available_sigils(), 1)
	var branches := branch_ids.map(func(id: String) -> Dictionary: return {"id": id})
	for option in game.run_traits.draft_upgrades(branches, 3 - sigils.size(), game.player_level):
		var id: String = option.id
		var rank: int = game.build_ranks[id]
		if rank == RunController.MAX_BUILD_RANK:
			continue
		var branch: Dictionary = RunController.BUILD_BRANCHES[id]
		var description: String = branch["mastery"] if rank + 1 == RunController.MAX_BUILD_RANK else branch["description"]
		for synergy in RunController.BUILD_SYNERGIES:
			if rank + 1 != RunController.BUILD_SYNERGY_RANK or id not in [synergy["first"], synergy["second"]]:
				continue
			var partner: String = synergy["second"] if id == synergy["first"] else synergy["first"]
			if game.build_ranks[partner] >= RunController.BUILD_SYNERGY_RANK:
				description += "\n%s — %s" % [synergy["name"], synergy["effect"]]
		var card := {
			"id": id,
			"name": "%s · %d/%d" % [branch["name"], rank + 1, RunController.MAX_BUILD_RANK],
			"description": description,
		}
		game.choice_overlay.add_choice_card(card, choose_build_upgrade.bind(id), branch["color"])
	for id in sigils:
		var sigil: Dictionary = RunTraits.SIGILS[id]
		game.choice_overlay.add_choice_card({"id": id, "name": sigil["name"], "description": sigil["effect"], "icon_fallback": 10}, choose_sigil.bind(id), sigil["color"])
	game.choice_overlay.focus_card()


func choose_sigil(id: String) -> void:
	if not RunTraits.SIGILS.has(id) or game.run_traits.sigils.has(id):
		return
	game.run_traits.sigils.append(id)
	game.run_traits.learn(id)
	if game.achievement_run:
		Achievements.record_max("sigils", game.run_traits.sigils.size())
	match id:
		"echo":
			game.abilities.shorten_cooldown(0.87)
		"reach":
			game.attack_range_multiplier *= 1.15
		"jade":
			game.player.max_health += 16.0
			game.player.restore_health(game.player.max_health * 0.18)
		"pulse":
			game.cooldown_multiplier *= 0.90
	game.update_spell_interval()
	game.hud.update_attack_range_hud()
	game.hud.update_build_hud()
	game.spawn_build_chest()
	finish_upgrade_choice()


func choose_build_upgrade(id: String) -> void:
	game.run_traits.learn(id)
	if not game.build_ranks.has(id) or game.build_ranks[id] >= RunController.MAX_BUILD_RANK:
		return
	game.build_ranks[id] += 1
	if game.achievement_run and RunController.BUILD_SYNERGIES.any(func(pair: Dictionary) -> bool: return game.has_build_synergy(pair["first"], pair["second"])):
		Achievements.record_max("synergy", 1)
	if id == "vitality":
		game.player.max_health += 20.0
		game.player.health += 20.0
		game.hud.update_health_ui(game.player.health, game.player.max_health)
		if game.build_ranks[id] == RunController.MAX_BUILD_RANK:
			game.player.incoming_damage_multiplier *= 0.88
	game.update_spell_interval()
	game.spawn_build_chest()
	game.hud.update_build_hud()
	finish_upgrade_choice()


func show_merchant(practice: bool) -> void:
	var cost := RunController.ArenaEventDirector.TRADE_COST
	var note := "Проверка без списания эссенции" if practice else "Цена дара — %d эссенции из %d за забег" % [cost, game.essence_earned]
	game.choice_overlay.open_choice("Древний торговец", note)
	game.choice_overlay.add_choice_card({"id": "merchant_power", "name": "Порошок силы", "icon_key": "damage",
		"description": "Основные атаки наносят на 30% больше урона в течение 45 секунд."}, buy_boon.bind("merchant_power", practice), Color("#FFB27A"))
	game.choice_overlay.add_choice_card({"id": "merchant_guard", "name": "Звёздный доспех", "icon_key": "guard",
		"description": "Получаешь на 25% меньше обычного урона в течение 45 секунд."}, buy_boon.bind("merchant_guard", practice), Color("#81D8FF"))
	game.choice_overlay.add_choice_card({"id": "back", "name": "Уйти", "description": "Сохранить эссенцию. Торговец покинет арену."}, finish_upgrade_choice, Color("#B5A4CB"))
	game.choice_overlay.focus_card()


func buy_boon(id: String, practice: bool) -> void:
	var cost := RunController.ArenaEventDirector.TRADE_COST
	if not practice:
		if game.essence_earned < cost:
			finish_upgrade_choice()
			return
		game.essence_earned -= cost
	game.run_traits.arm(id, 45.0)
	finish_upgrade_choice()


func show_altar_deals() -> void:
	var options := RunDiscoveries.DEALS.keys()
	if game.player.max_health < 55.0:
		options.erase("flesh")
		options.erase("soul")
	if game.discoveries.curses.size() >= 3:
		options.erase("void_deal")
	if game.crit_chance >= CombatStats.MAX_CRIT_CHANCE - 0.01:
		options.erase("defense")
	if uses_berserk():
		options.erase("exchange")
	if uses_berserk() or not can_upgrade_ultimate():
		options.erase("conductor")
	if game.current_experience < 3:
		options.erase("knowledge")
	if game.cooldown_multiplier <= RunController.MIN_AUTOATTACK_COOLDOWN_SCALE:
		options.erase("soul")
	var preference: String = {"glass": "blood", "swift": "soul", "warden": "flesh", "mystic": "conductor",
		"hunter": "defense", "harvester": "knowledge"}.get(game.run_traits.origin, "blood")
	game.choice_overlay.open_choice("Алтарь сделок", "Выбери сделку либо уйди. Цена списывается сразу.")
	for _index in range(mini(2, options.size())):
		var index := options.find(preference) if _index == 0 and options.has(preference) else game.run_traits.rng.randi_range(0, options.size() - 1)
		var id: String = options.pop_at(index)
		game.choice_overlay.add_choice_card(altar_card(id), take_altar_deal.bind(id), Color("#B897EC"))
	game.choice_overlay.add_choice_card({"id": "back", "name": "Уйти", "description": "Ничего не менять."}, finish_upgrade_choice, Color("#998AB5"))
	game.choice_overlay.focus_card(-1)


func altar_card(id: String) -> Dictionary:
	var card := RunDiscoveries.card(id, RunDiscoveries.DEALS, "Сделка")
	match id:
		"flesh":
			var benefit := "Урон основных атак +16%."
			if game.abilities.kind == Characters.Kind.RUNES:
				if game.rune_count < RunController.MAX_RUNES:
					benefit = "+1 руна в каждом залпе."
			elif not game.has_sweep_attack() and game.projectile_count < RunController.MAX_PROJECTILES:
				benefit = "+1 снаряд в каждом залпе."
			card.description = "Максимум здоровья −18 HP. " + benefit
		"defense":
			card.description = "Входящий урон +12%%. Шанс критического удара: %d%% → %d%%." % [
				roundi(game.crit_chance * 100), roundi(minf(CombatStats.MAX_CRIT_CHANCE, game.crit_chance + 0.08) * 100)]
		"conductor":
			card.description = "Урон атак −10%%. Перезарядка способности: %s." % cooldown_change(0.16)
	return card


func cooldown_change(reduction: float) -> String:
	var before := game.abilities.get_cooldown()
	var after := maxf(game.abilities.minimum_cooldown(), before * (1.0 - reduction))
	return ("%.1f → %.1f с" % [before, after]).replace(".", ",")


func take_altar_deal(id: String) -> void:
	match id:
		"flesh":
			change_build_max_health(game.player.max_health - 18.0)
			if game.abilities.kind == Characters.Kind.RUNES and game.rune_count < RunController.MAX_RUNES:
				game.rune_count += 1
			elif game.abilities.kind != Characters.Kind.RUNES and not game.has_sweep_attack() and game.projectile_count < RunController.MAX_PROJECTILES:
				game.projectile_count += 1
			else:
				game.damage_multiplier *= 1.16
		"blood":
			game.player.health = maxf(1.0, game.player.health * 0.70)
			game.hud.update_health_ui(game.player.health, game.player.max_health)
			game.damage_multiplier *= 1.14
		"soul":
			change_build_max_health(game.player.max_health - 12.0)
			game.cooldown_multiplier *= 0.87
		"defense":
			game.player.incoming_damage_multiplier *= 1.12
			game.crit_chance = minf(CombatStats.MAX_CRIT_CHANCE, game.crit_chance + 0.08)
		"knowledge":
			game.current_experience -= ceili(game.current_experience * 0.40)
			game.hud.update_experience_ui()
			match game.run_traits.rng.randi_range(0, 2):
				0: game.damage_multiplier *= 1.14
				1:
					game.attack_range_multiplier *= 1.12
					game.hud.update_attack_range_hud()
				2: game.cooldown_multiplier *= 0.88
		"void_deal":
			var options := eligible_curses()
			if game.discoveries.curses.size() >= 3 or options.is_empty():
				return
			game.player.move_speed *= 0.92
			game.discoveries.deals.append(id)
			game.record_build_discovery(id)
			take_cursed_relic(options[game.run_traits.rng.randi_range(0, options.size() - 1)])
			return
		"exchange":
			game.abilities.shorten_cooldown(1.15)
			game.damage_multiplier *= 1.18
		"conductor":
			game.damage_multiplier *= 0.90
			upgrade_ultimate(0.16)
	game.update_spell_interval()
	game.discoveries.deals.append(id)
	game.record_build_discovery(id)
	game.hud.show_combat_feedback(RunDiscoveries.DEALS[id][0])
	finish_upgrade_choice()


func eligible_curses() -> Array:
	return RunDiscoveries.CURSES.keys().filter(func(id: String) -> bool:
		return id not in game.discoveries.curses and (id != "sacrifice_seal" or game.abilities.eva == null)
	)


func show_cursed_offer() -> void:
	var options := eligible_curses()
	if game.discoveries.curses.size() >= 3 or options.is_empty():
		finish_upgrade_choice()
		return
	game.choice_overlay.open_choice("Проклятая реликвия", "Дар действует до конца забега. Можно отказаться.")
	for _index in range(mini(2, options.size())):
		var id: String = options.pop_at(game.run_traits.rng.randi_range(0, options.size() - 1))
		game.choice_overlay.add_choice_card(RunDiscoveries.card(id, RunDiscoveries.CURSES, "Проклятие"), take_cursed_relic.bind(id), Color("#D578A9"))
	game.choice_overlay.add_choice_card({"id": "back", "name": "Отказаться", "description": "Оставить реликвии нетронутыми."}, finish_upgrade_choice, Color("#998AB5"))
	game.choice_overlay.focus_card(-1)


func take_cursed_relic(id: String) -> void:
	if not RunDiscoveries.CURSES.has(id) or id in game.discoveries.curses or game.discoveries.curses.size() >= 3:
		return
	game.discoveries.curses.append(id)
	match id:
		"abyss_heart":
			game.damage_multiplier *= 1.65
			change_build_max_health(game.player.max_health * 0.70)
		"broken_hourglass":
			game.cooldown_multiplier /= 1.40
			game.player.move_speed *= 0.85
		"cursed_echo":
			game.cooldown_multiplier *= 1.20
		"glass_crown":
			game.crit_chance = minf(CombatStats.MAX_CRIT_CHANCE, game.crit_chance + 0.15)
			game.crit_damage = minf(CombatStats.MAX_CRIT_DAMAGE, game.crit_damage + 0.20)
			game.player.incoming_damage_multiplier *= 1.25
		"sacrifice_seal":
			if not uses_berserk():
				game.abilities.shorten_cooldown(0.70)
		"abyss_eye":
			game.apply_vow_area_upgrade(1.50)
			game.cooldown_multiplier *= 1.25
		"blood_coin":
			game.player.healing_multiplier *= 0.70
		"phantom_chains":
			change_build_max_health(game.player.max_health * 0.80)
			game.player.dodge_chance = minf(CombatStats.MAX_DODGE_CHANCE, game.player.dodge_chance + 0.15)
		"unstable_core":
			game.player.incoming_damage_multiplier *= 1.15
	game.update_spell_interval()
	game.record_build_discovery(id)
	game.hud.show_combat_feedback(RunDiscoveries.CURSES[id][0])
	game.hud.update_build_hud()
	finish_upgrade_choice()


func change_build_max_health(value: float) -> void:
	game.player.max_health = maxf(25.0, value)
	game.player.health = minf(game.player.health, game.player.max_health)
	game.hud.update_health_ui(game.player.health, game.player.max_health)


func update_discovered_synergies() -> void:
	for id: String in RunDiscoveries.SYNERGIES:
		if id in game.discoveries.synergies:
			continue
		var required: Dictionary = RunDiscoveries.SYNERGIES[id][3]
		if not required.keys().all(func(key: String) -> bool: return game.run_traits.rank(key) >= required[key]):
			continue
		game.discoveries.synergies.append(id)
		game.record_build_discovery(id)
		game.hud.show_combat_feedback("Синергия · " + RunDiscoveries.SYNERGIES[id][0])
	game.hud.update_build_hud()


func show_vow_evolution() -> void:
	pending_vow_evolution = false
	game.choice_overlay.open_choice("Эволюция обета", "Выбери специализацию · %s" % RunTraits.ORIGINS[game.run_traits.origin].name)
	for id: String in RunEvolutions.VOWS[game.run_traits.origin]:
		game.choice_overlay.add_choice_card(RunEvolutions.card(id, "Эволюция обета"), choose_vow_evolution.bind(id), RunTraits.ORIGINS[game.run_traits.origin].color)
	game.choice_overlay.focus_card()


func choose_vow_evolution(id: String) -> void:
	if not game.evolutions.vow.is_empty() or id not in RunEvolutions.VOWS[game.run_traits.origin]:
		return
	game.evolutions.vow = id
	game.record_build_discovery(id)
	game.run_traits.specialization = RunEvolutions.AFFINITY[id]
	match id:
		"crusher":
			game.crit_chance = minf(CombatStats.MAX_CRIT_CHANCE, game.crit_chance + 0.06)
			game.crit_damage = minf(CombatStats.MAX_CRIT_DAMAGE, game.crit_damage + 0.15)
		"energy_lord":
			if not uses_berserk():
				upgrade_ultimate(0.16)
		"resonator":
			game.abilities.ultimate_power_scale = 1.15
		"bastion":
			game.player.max_health += 24.0
			game.player.restore_health(24.0)
			game.player.incoming_damage_multiplier *= 0.90
		"phantom_guard":
			game.player.dodge_chance = minf(CombatStats.MAX_DODGE_CHANCE, game.player.dodge_chance + 0.09)
		"sniper":
			game.attack_range_multiplier *= 1.12
			game.hud.update_attack_range_hud()
		"space_lord":
			game.apply_vow_area_upgrade()
	game.hud.update_build_hud()
	game.hud.show_combat_feedback(RunEvolutions.DATA[id][0])
	finish_upgrade_choice()


# Сначала выдаём отложенные награды. Накопленный опыт обрабатываем после закрытия последней карточки.
func finish_upgrade_choice() -> void:
	game.choice_overlay.close_choice()
	update_discovered_synergies()
	if pending_boss_reward:
		pending_boss_reward = false
		show_boss_reward()
	elif pending_vow_evolution:
		show_vow_evolution()
	elif pending_cursed_offer:
		pending_cursed_offer = false
		show_cursed_offer()
	elif pending_quest_reward:
		pending_quest_reward = false
		if not show_quest_reward_cards():
			game.check_level_up()
	else:
		game.check_level_up()
