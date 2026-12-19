extends RefCounted

const ORIGINS := {
	"glass": {"name": "Хрупкая сила", "effect": "+22% к урону основных атак. −12 к максимуму HP.", "direction": "Урон, критические удары и взрывы.", "icon": "damage", "color": Color("#FFAE9D")},
	"swift": {"name": "Быстрые чары", "effect": "Пауза между атаками −15%, урон атак −8%.", "direction": "Темп, снаряды и повторные залпы.", "icon": "attack_speed", "color": Color("#B9D8FF")},
	"mystic": {"name": "Проводник", "effect": "Перезарядка способности −20%. Входящий урон +6%.", "direction": "Чаще применяй способность и получай бонусы после неё.", "icon": "ultimate", "color": Color("#D8B9FF")},
	"warden": {"name": "Хранитель", "effect": "Входящий урон −15%. Скорость движения −6%.", "direction": "Здоровье, защита и ответные удары.", "icon": "guard", "color": Color("#B5F0CD")},
	"hunter": {"name": "Дальний дозор", "effect": "Дальность атак +22%, но пауза между ними на 5% дольше.", "direction": "Дальность, зоны и контроль пространства.", "icon": "range", "color": Color("#F9CF95")},
	"harvester": {"name": "Собиратель", "effect": "+52 к радиусу сбора и +1 XP со сферы. Урон основных атак −8%.", "direction": "Опыт, притяжение сфер и бонусы за сбор.", "icon": "experience", "color": Color("#ACF6ED")},
}

const SIGILS := {
	"dusk": {"name": "Клятва сумерек", "effect": "При здоровье ниже 50% урон основных атак +20%.", "color": Color("#EE9AC4")},
	"echo": {"name": "Отзвук", "effect": "Перезарядка способности −13%, включая текущую.", "color": Color("#C6ADFF")},
	"reach": {"name": "Звёздный проводник", "effect": "Дальность основных атак +15%.", "color": Color("#ABD8FA")},
	"jade": {"name": "Живая яшма", "effect": "+16 к максимуму HP и лечение на 18% от нового максимума.", "color": Color("#B2EDB8")},
	"sapphire": {"name": "Сапфир", "effect": "Каждая восьмая сфера опыта восстанавливает 6 HP.", "color": Color("#96DAFF")},
	"pulse": {"name": "Ритуальный ритм", "effect": "Интервал основных атак −10%.", "color": Color("#FFCA9A")},
}

const DIRECTION_TAGS := {
	"glass": ["power", "crit", "area"], "swift": ["tempo", "projectile", "repeat"],
	"mystic": ["ability"], "warden": ["health", "guard", "heal", "dodge"],
	"hunter": ["reach", "area", "control", "projectile_speed"], "harvester": ["collection", "xp"],
}

# Здесь заданы теги и базовый вес карт. Герой и пределы характеристик учитываются при составлении списка доступных карт.
const CARD_DATA := {
	"damage": [["power"], 1.0], "crit_chance": [["crit"], 0.80], "crit_damage": [["crit"], 0.82],
	"cooldown": [["tempo"], 1.0], "ultimate": [["ability"], 1.15], "range": [["reach"], 0.95],
	"cinder_radius": [["area", "power"], 0.95], "ice_hold": [["control"], 0.98], "thunder_radius": [["area"], 1.0],
	"rune_power": [["power"], 1.0], "red_reach": [["area"], 1.0], "pierce_power": [["power"], 1.0],
	"wind_speed": [["projectile", "projectile_speed"], 1.0], "flail_size": [["area"], 1.0],
	"splash_power": [["area", "power"], 1.0], "beam_width": [["area"], 1.0], "marin_burst": [["area"], 1.0],
	"jinwoo_venom": [["power"], 0.9], "capri_trace": [["control", "power"], 0.95],
	"projectile_speed": [["projectile", "projectile_speed"], 0.88], "vitality": [["health"], 0.79],
	"vow_guard": [["guard"], 0.66], "regeneration": [["heal"], 0.66], "magnet": [["collection"], 0.80],
	"experience": [["xp"], 0.70], "rune_ring": [["projectile"], 1.0], "rune_spiral": [["area", "control"], 1.12],
	"rune_echo": [["repeat", "projectile"], 1.12], "multi_shot": [["projectile"], 1.0],
	"dodge": [["dodge"], 1.0], "recovery": [["health", "heal"], 1.0], "keeper_bargain": [["collection", "heal"], 1.0],
	"precision_bargain": [["power"], 1.0], "second_chance": [["guard"], 1.0], "auto_heal": [["heal"], 1.0],
	"sweep_range": [["reach", "area"], 1.0], "mass_kill": [["area", "power"], 0.8],
	"force": [["power"], 1.0], "focus": [["ability"], 1.0], "stride": [["tempo"], 0.75],
	"guard": [["guard"], 1.0], "power": [["power"], 1.0], "tempo": [["tempo", "xp"], 1.0],
	"dusk": [["power"], 1.0], "echo": [["ability"], 1.0], "reach": [["reach"], 1.0],
	"jade": [["health", "heal"], 1.0], "sapphire": [["collection", "heal"], 1.0],
	"pulse": [["tempo"], 1.0], "double_slash": [["repeat"], 1.0], "double_spin": [["repeat"], 1.0],
	"ram_wind": [["control", "projectile"], 1.0], "jinwoo_legion": [["ability"], 1.0],
	"capri_network": [["area", "ability"], 1.0], "blood_swarm": [["area", "heal"], 1.0],
}
const COMMON := [
	["vitality", "Крепкая кровь", "Максимум здоровья +8 HP.", "health", 4, 4],
	["vow_guard", "Каменная кожа", "Входящий урон −3%.", "guard", 3, 6],
	["regeneration", "Заживление", "Раз в 4 с восстанавливает 1 HP за ранг.", "regeneration", 3, 5],
	["magnet", "Тяготение", "Радиус сбора сфер +24 ед.", "magnet", 3, 4],
	["experience", "Искра знаний", "Каждая пятая сфера даёт +1 XP за каждый ранг.", "experience", 3, 6],
	["projectile_speed", "Быстрый полёт", "Скорость снарядов +8%.", "projectile_speed", 3, 4],
]

# Каждая строка задаёт идентификатор, название, эффект, значок, минимальный уровень и необходимое число карт этой ветки.
const PERKS := {
	"glass": [
		["last_stand", "Последний рубеж", "Ниже 35% HP урон чар +18%.", "damage", 6, 1],
		["crushing_pulse", "Разрушительный импульс", "Крит даёт малый взрыв рядом с целью. Не чаще раза в 1,7 с.", "crit_damage", 9, 2],
		["lethal_focus", "Смертельная концентрация", "Урон чар +14%. Максимум здоровья −7%.", "damage", 12, 3],
	],
	"swift": [
		["magic_echo", "Магическое эхо", "14% шанс повторить основную атаку с 33% урона. Откат 2 с.", "multi_shot", 6, 1],
		["rhythm", "Ускорение ритма", "Каждая основная атака сокращает интервал на 3%, до 12%. Спадает без атак.", "attack_speed", 9, 2],
		["double_impulse", "Двойной импульс", "Каждая шестая основная атака даёт повтор с 38% урона.", "multi_shot", 12, 3],
	],
	"mystic": [
		["resonance", "Резонанс", "После запуска способности основные атаки сильнее на 16% в течение 4 с.", "ultimate", 6, 1],
		["accumulator", "Магический накопитель", "Убийство сокращает текущий откат на 0,6 с. Не чаще раза в секунду.", "ultimate", 9, 2],
		["afterglow", "Остаточная энергия", "После окончания способности скорость движения +12% на 4 с.", "movement", 12, 3],
	],
	"warden": [
		["retaliation", "Ответный удар", "При потере HP отталкивает и ранит ближайших врагов. Откат 4 с.", "guard", 6, 1],
		["unyielding", "Несокрушимость", "При падении ниже 33% HP урон по тебе −22% на 3 с. Откат 16 с.", "guard", 9, 2],
		["evasive_guard", "Защитный резонанс", "После уклонения следующая основная атака в течение 4 с сильнее на 25%.", "dodge", 12, 3],
	],
	"hunter": [
		["long_strike", "Дальний удар", "Урон плавно растёт с расстоянием до цели.", "range", 6, 1],
		["arcane_expansion", "Расширение магии", "Радиус основных атак и размер их зон поражения выше до 12%.", "area", 9, 2],
		["repelling_pulse", "Отталкивающий импульс", "Раз в 8 с отталкивает обычных врагов рядом с героем.", "area", 12, 3],
	],
	"harvester": [
		["orb_charge", "Магическое насыщение", "Каждая 12-я сфера усиливает основные атаки на 14% на 5 с.", "experience", 6, 1],
		["living_orb", "Живительная сфера", "Каждая пятая сфера восстанавливает 3 HP.", "regeneration", 9, 2],
		["energy_pull", "Притяжение энергии", "Каждые 8 с притягивает сферы в радиусе 175 ед.", "magnet", 12, 3],
	],
}

var origin := ""
var sigils: Array[String] = []
var collected_for_sapphire := 0
var purchases: Dictionary[String, int] = {}
var timers: Dictionary[String, float] = {}
var orb_count := 0
var attack_count := 0
var rhythm := 0
var cast_scale := 1.0
var specialization: Array = []
var proc_depth := 0
var repeating_cast := false
var proc_frame := -1
var proc_left := 0
var awaiting_afterglow := false
var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.randomize()


func rank(id: String) -> int:
	return purchases.get(id, 0)


func allow_combat_proc() -> bool:
	var frame := Engine.get_physics_frames()
	if frame != proc_frame:
		proc_frame = frame
		proc_left = 6
	if proc_depth > 0 or proc_left <= 0:
		return false
	proc_left -= 1
	return true


func owns(id: String) -> bool:
	return rank(id) > 0


func learn(id: String) -> void:
	purchases[id] = rank(id) + 1


func active(id: String) -> bool:
	return timers.has(id)


func arm(id: String, seconds: float) -> void:
	timers[id] = seconds


func tick(delta: float) -> void:
	for id in timers.keys():
		timers[id] -= delta
		if timers[id] <= 0.0:
			timers.erase(id)


func belongs(id: String) -> bool:
	for data in PERKS.get(origin, []):
		if data[0] == id:
			return true
	var tags: Array = CARD_DATA.get(id, [[], 1.0])[0]
	var favored: Array = DIRECTION_TAGS.get(origin, [])
	return tags.any(func(tag: String) -> bool: return tag in favored)


func branch_cards() -> int:
	var count := 0
	for id in purchases:
		if CARD_DATA.has(id) and belongs(id):
			count += rank(id)
	return count


func is_perk(id: String) -> bool:
	for branch in PERKS.values():
		if branch.any(func(data: Array) -> bool: return data[0] == id):
			return true
	return false


func available_perks(level: int, trials: int) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var depth := branch_cards() + mini(trials, 2)
	for data in PERKS.get(origin, []):
		if not owns(data[0]) and level >= int(data[4]) and depth >= int(data[5]):
			options.append({"id": data[0], "name": data[1], "description": data[2], "icon_key": data[3], "fixed": true, "perk": true})
	return options


func card_weight(card: Dictionary, level: int) -> float:
	var id: String = card.id
	if card.get("perk", false):
		return 1.25 + minf(level * 0.044, 0.75)
	var data: Array = CARD_DATA.get(id, [[], 1.0])
	var weight: float = data[1]
	if belongs(id):
		weight *= 2.6
	if id in specialization:
		weight *= 1.55
	if level >= 12 and ("ability" in data[0] or "guard" in data[0]):
		weight *= 1.12
	weight *= maxf(0.48, 1.0 - rank(id) * 0.15)
	if card.get("signature", false):
		weight *= 1.31
	return weight


func draft_upgrades(candidates: Array, count: int, level: int) -> Array:
	var pool := candidates.duplicate()
	var picked := []
	for slot in range(count):
		if pool.is_empty():
			break
		var eligible := pool
		if slot == 0 and not origin.is_empty():
			var favored := pool.filter(func(item: Dictionary) -> bool: return belongs(item.id))
			if not favored.is_empty():
				eligible = favored
		elif slot == 1 and not origin.is_empty():
			var hybrids := pool.filter(func(item: Dictionary) -> bool: return not belongs(item.id) and not item.get("perk", false))
			if not hybrids.is_empty():
				eligible = hybrids
		var weights := PackedFloat32Array()
		for candidate: Dictionary in eligible:
			weights.append(card_weight(candidate, level))
		var chosen: Dictionary = eligible[rng.rand_weighted(weights)]
		picked.append(chosen)
		pool.erase(chosen)
	return picked


func draft(candidates: Array, count: int) -> Array:
	var pool := candidates.duplicate()
	var choices := []
	while not pool.is_empty() and choices.size() < count:
		var index := rng.randi_range(0, pool.size() - 1)
		choices.append(pool.pop_at(index))
	return choices


func available_sigils() -> Array:
	return SIGILS.keys().filter(func(id: String) -> bool: return not sigils.has(id))
