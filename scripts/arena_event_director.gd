extends RefCounted

enum Kind { RESONANCE, SURGE, RESPITE, MOONWELL, STARLIGHT, SEALS, HEALING, BLOOD_MOON,
	MANA, ESSENCE, ANOMALY, POWER_SOURCE, ELITE, UNSTABLE, RIFTS, OVERLOAD, CACHE, ALTAR, CURSED_CACHE,
	ECLIPSE, GOLD_RUSH, INVASION, MERCHANT, FRACTURE }
const TRADE_COST := 12
const INTERACTIVE := [Kind.ALTAR, Kind.CURSED_CACHE, Kind.MERCHANT]
enum Affix { POWER, CURRENT, HARVEST, PRESSURE, FOCUS, SHELTER }
enum Category { BOON, THREAT, NEUTRAL, EXPLORATION, LOOT, RISK }

# Индексы типов событий должны оставаться постоянными. В каждой строке заданы название, описание, значок, категория, редкость и вес,
# а также первая доступная минута, диапазон длительности и пределы интенсивности.
const EVENTS := [
	["Магический всплеск", "Больше урона от основных чар", "damage", Category.BOON, 0, 1.0, 0.0, Vector2(19, 28), Vector2(0.26, 0.47)],
	["Наплыв врагов", "Обычные враги приходят чаще", "enemy", Category.THREAT, 0, 0.8, 0.0, Vector2(17, 25), Vector2(0.18, 0.39)],
	["Передышка", "Новые враги появляются реже", "guard", Category.NEUTRAL, 0, 0.7, 0.0, Vector2(11, 18), Vector2(0.43, 0.72)],
	["Лунный колодец", "В центре лечение, у края враги замедлены", "regeneration", Category.BOON, 0, 0.85, 0.0, Vector2(20, 29), Vector2(0.12, 0.23)],
	["Звёздный порыв", "Быстрее бег и притяжение сфер", "movement", Category.BOON, 0, 0.85, 0.0, Vector2(16, 24), Vector2(0.15, 0.26)],
	["Звёздные печати", "Собери все печати для награды", "experience", Category.EXPLORATION, 1, 0.88, 0.45, Vector2(25, 34), Vector2(0.10, 0.20)],
	["Живительный поток", "Постепенно восстанавливает здоровье", "regeneration", Category.BOON, 0, 0.78, 0.0, Vector2(13, 21), Vector2(0.20, 0.35)],
	["Кровавая луна", "Обычные враги получают одно усиление", "enemy", Category.THREAT, 1, 0.88, 1.0, Vector2(19, 29), Vector2(0.14, 0.27)],
	["Избыток маны", "Основные заклинания применяются чаще", "attack_speed", Category.BOON, 0, 0.95, 0.0, Vector2(17, 25), Vector2(0.12, 0.24)],
	["Эссенциальная лихорадка", "Сферы дают дополнительную эссенцию", "essence", Category.LOOT, 1, 0.86, 0.5, Vector2(18, 26), Vector2(0.12, 0.24)],
	["Магическая аномалия", "Опасные зоны предупреждают перед ударом", "area", Category.THREAT, 1, 0.96, 0.8, Vector2(16, 24), Vector2(0.09, 0.15)],
	["Магический артефакт", "Подбери реликвию, чтобы усилить основные атаки", "area", Category.EXPLORATION, 1, 0.90, 0.5, Vector2(25, 40), Vector2(0.20, 0.35)],
	["Охота на элиту", "Победи усиленного стража за награду", "boss", Category.RISK, 2, 0.93, 1.6, Vector2(23, 35), Vector2(0.15, 0.36)],
	["Нестабильная магия", "Усиление ценой другой характеристики", "crit_damage", Category.RISK, 1, 0.83, 0.85, Vector2(16, 25), Vector2(0.14, 0.24)],
	["Магические разломы", "Разломы призывают обычных врагов", "area", Category.THREAT, 2, 0.92, 1.8, Vector2(17, 25), Vector2(0.12, 0.23)],
	["Перегрузка заклинаний", "Больше урона, чаще новые враги", "attack_speed", Category.RISK, 2, 0.90, 1.45, Vector2(15, 23), Vector2(0.18, 0.33)],
	["Тайник древних", "Найди тайник и забери содержимое", "chest", Category.LOOT, 1, 0.85, 0.55, Vector2(19, 30), Vector2(0.12, 0.20)],
	["Алтарь сделок", "Подойди к алтарю и выбери цену дара", "altar_event", Category.RISK, 2, 0.65, 1.6, Vector2(32, 44), Vector2(0.10, 0.20)],
	["Проклятый тайник", "Реликвия с даром и проклятием", "cursed_cache", Category.LOOT, 2, 0.37, 2.3, Vector2(29, 40), Vector2(0.10, 0.20)],
	["Затмение", "Сумрак сужает обзор. Сферы дают больше опыта.", "focus", Category.RISK, 2, 0.95, 1.65, Vector2(15, 20), Vector2(0.1, 0.2)],
	["Золотая лихорадка", "Побеждай врагов с золотой меткой", "essence", Category.LOOT, 1, 1.05, 0.65, Vector2(20, 27), Vector2(0.1, 0.2)],
	["Вторжение", "Отряды наступают с разных сторон", "enemy", Category.THREAT, 1, 0.9, 1.35, Vector2(17, 21), Vector2(0.1, 0.2)],
	["Древний торговец", "Обменяй эссенцию забега на временный дар", "chest", Category.EXPLORATION, 1, 1.0, 1.0, Vector2(30, 40), Vector2(0.1, 0.2)],
	["Раскол земли", "Выйди из полосы до выброса энергии", "area", Category.THREAT, 1, 0.90, 1.25, Vector2(17, 23), Vector2(0.12, 0.17)],
]
const CATEGORY_COLORS := ["#8FE4B5", "#FF9C91", "#D9C4EE", "#9CDDF1", "#FFDA9D", "#EAB1FA"]
const CATEGORY_NAMES := ["Помощь", "Опасность", "Нейтральное", "Исследование", "Добыча", "Риск и награда"]
const RARITIES := ["Частое", "Необычное", "Редкое"]
const THREAT_BLOCKING_CONTEXTS := ["boss", "trial", "wall"]
const TAGS := {
	Kind.ECLIPSE: ["pressure", "loot"], Kind.GOLD_RUSH: ["enemy", "loot"],
	Kind.INVASION: ["spawn", "pressure"], Kind.MERCHANT: ["site", "tradeoff"],
	Kind.FRACTURE: ["hazard", "pressure"],
	Kind.RESONANCE: ["offense"], Kind.SURGE: ["spawn", "pressure"], Kind.RESPITE: ["spawn"],
	Kind.MOONWELL: ["heal", "site"], Kind.STARLIGHT: ["move", "orbit"], Kind.SEALS: ["site", "loot"],
	Kind.HEALING: ["heal"], Kind.BLOOD_MOON: ["enemy", "pressure"], Kind.MANA: ["cadence"],
	Kind.ESSENCE: ["loot"], Kind.ANOMALY: ["hazard", "site", "pressure"], Kind.POWER_SOURCE: ["site", "offense"],
	Kind.ELITE: ["enemy", "pressure", "loot"], Kind.UNSTABLE: ["offense", "tradeoff"],
	Kind.RIFTS: ["spawn", "site", "pressure"], Kind.OVERLOAD: ["spawn", "offense", "pressure"], Kind.CACHE: ["site", "loot"], Kind.ALTAR: ["site", "loot", "tradeoff"], Kind.CURSED_CACHE: ["site", "loot", "tradeoff"],
}

var rng := RandomNumberGenerator.new()
var last_kind := -1
var last_affix := -1
var history: Array[int] = []
var negative_streak := 0


func _init() -> void:
	rng.randomize()


func set_seed(value: int) -> void:
	rng.seed = value
	history.clear()
	negative_streak = 0
	last_kind = -1
	last_affix = -1


func inspect_weights(context: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var health: float = context.get("health", 1.0)
	var density: int = context.get("nearby", 0)
	var enemies: int = context.get("enemies", 0)
	var level: int = context.get("level", 1)
	var wave: int = context.get("wave", 1)
	var time: float = context.get("time", 0.0)
	var mastery: Dictionary = context.get("mastery", {})
	var build: Dictionary = context.get("build", {})
	var stage := clampf(time / 240.0 + float(wave - 1) * 0.035 + float(level - 1) * 0.021, 0.0, 1.4)
	for kind in range(EVENTS.size()):
		var row: Array = EVENTS[kind]
		var tags: Array = TAGS[kind]
		var reason := ""
		if time < float(row[6]) * 60.0:
			reason = "Слишком рано для события"
		elif context.get("active", false):
			reason = "Другое событие уже активно"
		elif kind == last_kind:
			reason = "Это было последнее событие"
		elif kind == Kind.MERCHANT and context.get("essence", 0) < TRADE_COST:
			reason = "Недостаточно эссенции забега"
		elif kind == Kind.ECLIPSE and health < 0.4:
			reason = "Недостаточно здоровья для затмения"
		elif kind == Kind.CURSED_CACHE and context.get("cursed_relics", 0) >= 3:
			reason = "лимит проклятых реликвий"
		elif kind == Kind.ELITE and context.get("champion", false):
			reason = "Элитный враг уже на арене"
		elif kind in [Kind.MOONWELL, Kind.HEALING] and health > 0.94:
			reason = "Здоровье почти полное"
		if reason.is_empty():
			for conflict in THREAT_BLOCKING_CONTEXTS:
				if context.get(conflict, false) and (conflict != "wall" or "pressure" in tags or "site" in tags):
					reason = {"boss": "Идёт бой с боссом", "trial": "Активно испытание", "wall": "Идёт волна слаймов"}[conflict]
					break
		if reason.is_empty() and negative_streak >= 2 and is_negative(kind):
			reason = "Уже было два опасных события подряд"
		var weight: float = row[5]
		weight *= [1.0, 0.72, 0.37 + stage * 0.27][row[4]]
		weight *= pow(0.52, history.count(kind))
		if is_negative(kind):
			var offense := float(build.get("power", 0)) * 0.06 + float(mastery.get("cadence", 0)) * 0.025
			weight *= clampf(0.44 + health * 0.70 + stage * 0.21 + offense, 0.30, 1.65)
			weight *= clampf(1.15 - density * 0.045 - enemies * 0.002, 0.20, 1.15)
		elif kind in [Kind.HEALING, Kind.MOONWELL, Kind.RESPITE]:
			var vulnerability := clampf(1.0 - health + maxf(0.0, 110.0 - float(context.get("max_health", 110.0))) * 0.002, 0.0, 1.0)
			weight *= 0.65 + vulnerability * 2.0
		if kind in [Kind.ESSENCE, Kind.CACHE, Kind.SEALS, Kind.GOLD_RUSH]:
			weight *= 1.0 + float(mastery.get("omen", 0)) * 0.13
		if (context.get("origin", "") == "harvester" or context.get("character", "") in ["frieren", "nazuna"]) and kind in [Kind.POWER_SOURCE, Kind.SEALS]:
			weight *= 1.32
		result.append({"kind": kind, "weight": weight if reason.is_empty() else 0.0, "reason": reason})
	return result


func next_event(wave: int, health_ratio: float, level: int = 1, mastery: Dictionary = {},
		build: Dictionary = {}, origin: String = "", details: Dictionary = {}) -> Dictionary:
	var context := {"wave": wave, "health": health_ratio, "level": level,
		"mastery": mastery, "build": build, "origin": origin}
	context.merge(details, true)
	var weights := PackedFloat32Array()
	var total := 0.0
	for entry in inspect_weights(context):
		weights.append(entry.weight)
		total += entry.weight
	if total <= 0.0:
		return {}
	var plan := plan_for(rng.rand_weighted(weights), context)
	last_kind = plan.kind
	last_affix = plan.affix
	history.push_front(last_kind)
	if history.size() > 6:
		history.pop_back()
	negative_streak = negative_streak + 1 if is_negative(last_kind) else 0
	return plan


func plan_for(kind: int, context: Dictionary) -> Dictionary:
	var row: Array = EVENTS[kind]
	var tags: Array = TAGS[kind]
	var stage := clampf(float(context.get("level", 1)) * 0.025 + float(context.get("time", 0.0)) / 460.0, 0.0, 1.0)
	var duration := rng.randf_range(row[7].x, row[7].y)
	var effect_range: Vector2 = row[8]
	var strength := clampf(rng.randf_range(effect_range.x, effect_range.y) + stage * 0.025, effect_range.x, effect_range.y)
	var affixes := PackedFloat32Array([1.0, 1.0, 0.8, 0.48, 0.85, 0.82])
	if "offense" in tags:
		affixes[Affix.POWER] = 0.0
	if "pressure" in tags or "spawn" in tags or "heal" in tags or "loot" in tags or float(context.get("health", 1.0)) < 0.52:
		affixes[Affix.PRESSURE] = 0.0
	if "move" in tags or "tradeoff" in tags:
		affixes[Affix.CURRENT] = 0.0
	if "loot" in tags:
		affixes[Affix.HARVEST] = 0.0
	if last_affix >= 0:
		affixes[last_affix] = 0.0
	var affix := rng.rand_weighted(affixes) if rng.randf() < (0.60 if row[4] > 0 else 0.45) else -1
	var count := clampi(rng.randi_range(2, 3) + int(stage > 0.75), 2, 4)
	return {"kind": kind, "affix": affix, "strength": strength, "affix_strength": rng.randf_range(0.08, 0.16),
		"duration": duration, "count": count, "seal_count": count, "intensity": stage,
		"radius": rng.randf_range(82.0, 123.0), "interval": rng.randf_range(2.9, 4.2),
		"variant": rng.randi_range(0, 2), "reward": rng.randi_range(5, 9) + roundi(stage * 8.0),
		"position_seed": rng.randi(), "area_bonus": rng.randf_range(0.15, 0.25)}


func is_negative(kind: int) -> bool:
	return EVENTS[kind][3] in [Category.THREAT, Category.RISK]


func next_delay(wave: int, level: int = 1) -> float:
	if last_kind < 0:
		return rng.randf_range(20.0, 28.0)
	return rng.randf_range(39.0, 55.0) - minf(wave * 0.8 + level * 0.55, 14.0)
