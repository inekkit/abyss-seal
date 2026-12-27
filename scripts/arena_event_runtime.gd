extends RefCounted

const BuildFeedback = preload("res://scripts/ui/build_feedback.gd")
const Director = preload("res://scripts/arena_event_director.gd")
const Site = preload("res://scripts/quests/procedural_event_site.gd")
const Kind = Director.Kind
const Encounters = preload("res://scripts/arena_encounters.gd")
var encounters := Encounters.new()
const BLOOD_STAT := ["здоровье", "скорость", "урон"]
const INTERACT_RANGE := 92.0
const ALTAR_RADIUS := Site.ALTAR_RADIUS
const BOON_TEXT := ["Урон +%d%% · скорость −10%%", "Темп атак +%d%% · входящий урон +10%%",
	"Скорость +%d%% · урон чар −12%%"]

var plan: Dictionary = {}
var rng := RandomNumberGenerator.new()
var sites: Array[Site] = []
var touched: Array[WeakRef] = []
var elite: Node2D
var debug := false
var interval_left := 0.0
var charges := 0
var income := 0
var base_spell := 1.0
var base_move := 1.0
var base_guard := 1.0
var summary := ""
var outcome := ""
var source_active := false


func begin(game, generated: Dictionary, practice: bool) -> bool:
	plan = generated
	debug = practice
	rng.seed = plan.position_seed
	var strength: float = plan.strength
	var percent := roundi(strength * 100.0)
	var variant: int = plan.variant
	var reward: int = plan.reward
	base_spell = game.event_spell_multiplier
	base_move = game.player.event_move_multiplier
	base_guard = game.player.event_guard_multiplier
	interval_left = 1.5
	match int(plan.kind):
		Kind.ECLIPSE, Kind.GOLD_RUSH, Kind.INVASION, Kind.FRACTURE:
			summary = encounters.begin(game, plan, practice)
		Kind.MERCHANT:
			if not add_sites(game, 1):
				return false
			summary = "Цена дара · %d эссенции" % Director.TRADE_COST
		Kind.RESONANCE:
			game.event_spell_multiplier *= 1.0 + strength
			summary = "Урон основных чар +%d%%" % percent
		Kind.SURGE:
			game.event_spawn_multiplier *= 1.0 / (1.0 + strength)
			summary = "Темп появления врагов +%d%%" % percent
		Kind.RESPITE:
			game.event_spawn_multiplier *= 1.0 / (1.0 - strength)
			summary = "Темп появления врагов −%d%%" % percent
		Kind.MOONWELL:
			var points := positions(game, 1, 125.0)
			if points.is_empty():
				return false
			game.start_moonwell_event(points[0])
			game.moonwell.heal_rate = strength
			summary = "Лечение: %d%% макс. здоровья/с" % percent
		Kind.STARLIGHT:
			game.start_starlight_event()
			game.player.event_move_multiplier = base_move * (1.0 + strength)
			summary = "Скорость +%d%% · притяжение сфер +85 ед." % percent
		Kind.SEALS:
			var points := positions(game, plan.count, 38.0)
			if points.is_empty():
				return false
			game.start_seal_event(points.size(), points)
			summary = "Печатей: %d · награда: сфера опыта" % points.size()
		Kind.HEALING:
			summary = "До %d%% максимального здоровья за событие" % percent
		Kind.BLOOD_MOON:
			for enemy in game.get_tree().get_nodes_in_group("regular_enemies"):
				on_enemy(enemy)
			summary = "У врагов: %s +%d%%" % [BLOOD_STAT[variant], percent]
		Kind.MANA:
			game.event_attack_interval_scale = 1.0 / (1.0 + strength)
			summary = "Темп основных атак +%d%% · действует нижний предел интервала" % percent
		Kind.ESSENCE:
			income = reward
			summary = "По +1 эссенции со сферы · максимум %d" % reward
		Kind.ANOMALY:
			if not add_sites(game, int(plan.count), true):
				return false
			summary = "Областей: %d · радиус %d · урон: %d%% макс. HP" % [sites.size(), roundi(plan.radius), percent]
		Kind.POWER_SOURCE:
			if not add_sites(game, 1):
				return false
			summary = "Подбери реликвию · урон +%d%% · область +%d%%" % [percent, roundi(float(plan.area_bonus) * 100.0)]
		Kind.ELITE:
			var points := positions(game, 1, 68.0)
			if points.is_empty():
				return false
			elite = game.spawn_champion(points[0], strength, practice)
			summary = "Здоровье чемпиона +%d%% · награда: %d эссенции" % [percent, reward]
		Kind.UNSTABLE:
			match variant:
				0:
					game.event_spell_multiplier *= 1.0 + strength
					game.player.event_move_multiplier *= 0.90
				1:
					game.event_attack_interval_scale = 1.0 / (1.0 + strength)
					game.player.event_guard_multiplier *= 1.10
				2:
					game.player.event_move_multiplier *= 1.0 + strength
					game.event_spell_multiplier *= 0.88
			summary = BOON_TEXT[variant] % percent
		Kind.RIFTS:
			if not add_sites(game, mini(3, int(plan.count))):
				return false
			charges = mini(14, sites.size() * 4 + int(plan.intensity > 0.6) * 2)
			summary = "Разломов: %d · выброс каждые %.1f с · до %d врагов" % [sites.size(), plan.interval, charges]
		Kind.OVERLOAD:
			game.event_spell_multiplier *= 1.0 + strength
			game.event_spawn_multiplier *= 1.0 / (1.0 + strength * 0.68)
			summary = "Урон чар +%d%% · темп появления врагов +%d%%" % [percent, roundi(strength * 68.0)]
		Kind.CACHE:
			if not add_sites(game, 1):
				return false
			# Фиксируем сумму при появлении тайника, чтобы она совпала с подсказкой.
			plan.cache_xp = maxi(reward * 2, ceili(game.experience_to_next_level * 0.4))
			plan.cache_essence = reward * 3 if variant == 2 else (reward if variant == 0 else 0)
			match variant:
				0: summary = "+%d эссенции и зелье (при полном запасе +%d опыта вместо зелья)" % [plan.cache_essence, plan.cache_xp]
				1: summary = "+%d опыта" % plan.cache_xp
				2: summary = "+%d эссенции" % plan.cache_essence
		Kind.ALTAR, Kind.CURSED_CACHE:
			if not add_sites(game, 1):
				return false
			summary = "Подойди, чтобы взаимодействовать"
			if plan.kind == Kind.ALTAR:
				game.arena.set_altar_ward(sites[0], ALTAR_RADIUS)
	return true


func update(game, delta: float) -> bool:
	if plan.is_empty():
		return false
	var strength: float = plan.strength
	var hero: Vector2 = game.player.global_position
	match int(plan.kind):
		Kind.ECLIPSE, Kind.INVASION, Kind.FRACTURE:
			encounters.update(game, plan, delta, rng)
		Kind.HEALING:
			game.player.restore_health(game.player.max_health * strength * delta / float(plan.duration))
		Kind.ANOMALY:
			interval_left -= delta
			if interval_left <= 0.0:
				interval_left = 1.35
				var hit := false
				for site in sites:
					site.pulse()
					hit = hit or (site.age >= site.warning and site.global_position.distance_squared_to(hero) <= site.radius ** 2)
				if hit:
					game.player.take_damage(game.player.max_health * strength, false, "Магическая аномалия")
		Kind.POWER_SOURCE:
			if not source_active and sites[0].global_position.distance_squared_to(hero) <= 52.0 ** 2:
				source_active = true
				game.artifact_damage_scale = 1.0 + strength
				game.artifact_area_scale = 1.0 + float(plan.area_bonus)
				game.event_duration_timer.start(float(plan.duration))
				game.event_intro_left = 2.5
				var site := sites[0]
				site.retire(true)
				sites.clear()
				BuildFeedback.flash(game, hero, 14, 134.0, 0.64)
				BuildFeedback.play(game, "evolution")
				summary = "Урон +%d%% · область +%d%%" % [roundi(strength * 100.0), roundi(float(plan.area_bonus) * 100.0)]
		Kind.ELITE:
			if is_instance_valid(elite) and elite.defeated:
				if not debug:
					game.essence_earned += int(plan.reward)
					game.drop_experience_orb(elite.global_position, int(plan.reward))
				outcome = "Элита побеждена"
				return true
		Kind.RIFTS:
			interval_left -= delta
			if interval_left <= 0.0 and charges > 0:
				interval_left = float(plan.interval)
				for site in sites:
					if charges <= 0 or game.get_tree().get_node_count_in_group("enemies") >= game.max_enemies:
						break
					if hero.distance_squared_to(site.global_position) < 145.0 ** 2:
						continue
					site.pulse()
					var enemy: Node2D = game.spawn_regular_enemy(site.global_position, false, debug)
					enemy.modulate.a = 0.1
					var reveal := enemy.create_tween()
					reveal.tween_property(enemy, "modulate:a", 1.0, 0.28)
					charges -= 1
		Kind.CACHE:
			if sites[0].global_position.distance_squared_to(hero) <= 42.0 ** 2:
				collect_cache(game)
				sites[0].retire(true)
				BuildFeedback.play(game, "cursed-cache")
				outcome = "Тайник открыт"
				return true
		Kind.ALTAR, Kind.CURSED_CACHE, Kind.MERCHANT:
			sites[0].nearby = sites[0].global_position.distance_squared_to(hero) <= INTERACT_RANGE ** 2 and (not game.shared_interaction_hint() or game.altar_has_priority())
			sites[0].prompt = GameSettings.altar_button_hint() + " — " + {Kind.ALTAR: "Взаимодействовать", Kind.CURSED_CACHE: "Открыть", Kind.MERCHANT: "Торговать"}[plan.kind]
	return false


func collect_cache(game) -> void:
	var variant := int(plan.variant)
	var potion: bool = variant == 0 and game.potion_inventory < game.POTION_LIMIT
	var xp := int(plan.cache_xp) if variant == 1 or (variant == 0 and not potion) else 0
	var essence: int = plan.cache_essence
	var at: Vector2 = sites[0].global_position
	if not debug:
		game.essence_earned += essence
		if potion:
			game.potion_inventory += 1
			game.hud.refresh_potion_hud()
		if xp > 0:
			game.add_experience(xp)
	game.hud.show_cache_loot(at, potion, xp, essence, debug)


func collect_essence() -> int:
	if income <= 0 or debug:
		return 0
	income -= 1
	return 1


func on_enemy(enemy: Node2D, game = null) -> void:
	if not plan.is_empty() and plan.kind == Kind.GOLD_RUSH:
		encounters.mark(game, enemy)
		return
	if plan.is_empty() or plan.kind != Kind.BLOOD_MOON or enemy.is_in_group("champions") or enemy.defeated:
		return
	if enemy.has_meta(&"arena_blood_moon"):
		return
	enemy.set_meta(&"arena_blood_moon", true)
	touched.append(weakref(enemy))
	var scale := 1.0 + float(plan.strength)
	match int(plan.variant):
		0:
			enemy.event_health_buffer = enemy.max_health * float(plan.strength)
		1:
			enemy.event_speed_scale = scale
		2:
			enemy.event_damage_scale = scale


func add_sites(game, count: int, hazardous := false) -> bool:
	var radius: float = plan.radius
	var at := positions(game, count, radius if hazardous else (ALTAR_RADIUS + 24.0 if plan.kind == Kind.ALTAR else 30.0))
	for point in at:
		var site := Site.new()
		site.position = game.to_local(point)
		site.radius = radius
		site.kind = int(plan.kind)
		site.duration = float(plan.duration)
		site.tint = Color("#FF916F") if hazardous else Color(Director.CATEGORY_COLORS[Director.EVENTS[plan.kind][3]])
		game.add_child(site)
		sites.append(site)
	return not sites.is_empty()


func positions(game, count: int, clearance: float) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var origin: Vector2 = game.player.global_position
	var minimum: float = 315.0 if plan.kind == Kind.ELITE else (245.0 if plan.kind in [Kind.ANOMALY, Kind.RIFTS] else 174.0)
	for attempt in range(116):
		if result.size() >= count:
			break
		var at := origin + Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(minimum, 640.0)
		if not game.arena.is_clear(at, clearance):
			continue
		if result.any(func(other: Vector2) -> bool: return other.distance_squared_to(at) < pow(clearance * 2.0 + 52.0, 2)):
			continue
		if not game.arena.is_clear(at.lerp(origin, 0.12), 18.0):
			continue
		result.append(at)
	return result


func details(game) -> String:
	if plan.kind == Kind.ESSENCE:
		return summary + " · осталось %d" % income
	if plan.kind in [Kind.POWER_SOURCE, Kind.CACHE, Kind.ELITE, Kind.ALTAR, Kind.CURSED_CACHE, Kind.MERCHANT]:
		var anchor: Node2D = elite if plan.kind == Kind.ELITE else (sites[0] if not sites.is_empty() else null)
		if is_instance_valid(anchor):
			if plan.kind in Director.INTERACTIVE and anchor.nearby:
				return "Взаимодействовать · %s" % GameSettings.altar_button_hint()
			return summary + "  " + game.direction_hint(anchor.global_position - game.player.global_position)
	return summary


func allows_slime_wall() -> bool:
	if plan.is_empty():
		return true
	var tags: Array = Director.TAGS[plan.kind]
	return "pressure" not in tags and "site" not in tags and plan.affix != Director.Affix.PRESSURE


func finish() -> void:
	encounters.finish()
	for site in sites:
		if is_instance_valid(site):
			site.retire(false)
	sites.clear()
	for reference in touched:
		var enemy: Variant = reference.get_ref()
		if is_instance_valid(enemy):
			enemy.event_health_buffer = 0.0
			enemy.event_speed_scale = 1.0
			enemy.event_damage_scale = 1.0
			enemy.remove_meta(&"arena_blood_moon")
	touched.clear()
	if is_instance_valid(elite) and not elite.defeated:
		elite.queue_free()
	elite = null
	income = 0
	charges = 0
	source_active = false
	plan = {}
	summary = ""
	outcome = ""
