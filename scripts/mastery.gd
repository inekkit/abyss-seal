extends RefCounted

const SAVE_PATH := "user://mastery.cfg"
const CHARACTER_COST := 2500
const Characters = preload("res://scripts/player/characters.gd")
const COSTS := [12, 24, 42, 68, 100]
const CombatStats = preload("res://scripts/combat_stats.gd")
const UPGRADES := {
	"luck": {"name": "Удача", "label": "Бонус к урону атак", "step": 0.01, "format": "+%d%%", "scale": 100.0},
	"magnet": {"name": "Магнит опыта", "label": "Радиус сбора опыта", "step": 18.0, "format": "+%d ед."},
	"experience": {"name": "Изобилие опыта", "label": "Опыт за сферу", "step": 1.0, "format": "+%d XP"},
	"health": {"name": "Живучесть", "label": "Дополнительное здоровье", "step": 8.0, "format": "+%d HP"},
	"movement": {"name": "Лёгкий шаг", "label": "Скорость передвижения", "step": 0.03, "format": "+%d%%", "scale": 100.0},
	"vigor": {"name": "Мощь чар", "label": "Бонус к урону атак", "step": 0.03, "format": "+%d%%", "scale": 100.0},
	"cadence": {"name": "Ритм чар", "label": "Пауза между атаками", "step": 0.02, "format": "−%d%%", "scale": 100.0},
	"reach": {"name": "Размах", "label": "Дальность основных атак", "step": 0.03, "format": "+%d%%", "scale": 100.0},
	"attunement": {"name": "Созвучие", "label": "Перезарядка способности", "step": 0.03, "format": "−%d%%", "scale": 100.0, "note": "У каждой способности есть предел."},
	"crit_chance": {"name": "Точность", "label": "Шанс критического удара", "step": 0.02, "base": CombatStats.BASE_CRIT_CHANCE, "format": "%d%%", "scale": 100.0},
	"crit_damage": {"name": "Раскол", "label": "Крит. урон от обычного", "step": 0.10, "base": CombatStats.BASE_CRIT_DAMAGE, "format": "%d%%", "scale": 100.0},
	"dodge": {"name": "Неуловимость", "label": "Шанс уклонения", "step": 0.03, "format": "%d%%", "scale": 100.0},
	"ward": {"name": "Оберег", "label": "Снижение входящего урона", "step": 0.02, "format": "%d%%", "scale": 100.0},
	"omen": {"name": "Чутьё", "label": "Приоритет событий с добычей", "step": 0.13, "format": "+%d%%", "scale": 100.0, "note": "Эссенция, тайники и печати."},
}

static var balance: int = 0
static var ranks := {}
static var loaded := false
static var unlocked_characters: Dictionary = {}
static var pending_essence := 0


static func bonus(id: String, rank: int) -> float:
	return float(UPGRADES[id]["step"]) * clampi(rank, 0, COSTS.size())


static func value(id: String, rank: int) -> float:
	return float(UPGRADES[id].get("base", 0.0)) + bonus(id, rank)


static func value_text(id: String, rank: int) -> String:
	var definition: Dictionary = UPGRADES[id]
	var amount: float = value(id, rank) * float(definition.get("scale", 1.0))
	var pattern: String = definition["format"]
	if is_zero_approx(amount) and pattern.ends_with("%%"):
		return "0%"
	if definition.has("decimals"):
		return (pattern % amount).replace(".", ",")
	return pattern % roundi(amount)


static func rarity_thresholds(luck_rank: int) -> Vector3i:
	return Vector3i(67 - 3 * luck_rank, 91 - 2 * luck_rank, 97 - luck_rank)


static func upgrade_description(id: String, rank: int) -> String:
	var next_rank := mini(rank + 1, COSTS.size())
	var definition: Dictionary = UPGRADES[id]
	var text := "%s: %s" % [definition["label"], value_text(id, rank)]
	if next_rank > rank:
		text += " → " + value_text(id, next_rank)
	if id == "luck":
		var current := rarity_thresholds(rank)
		var next := rarity_thresholds(next_rank)
		var rare := "%d%%" % (current.y - current.x)
		var epic := "%d%%" % (current.z - current.y)
		var legendary := "%d%%" % (100 - current.z)
		if next_rank > rank:
			rare += " → %d%%" % (next.y - next.x)
			epic += " → %d%%" % (next.z - next.y)
			legendary += " → %d%%" % (100 - next.z)
		text += "\nРедкие: %s · Эпические: %s\nЛегендарные: %s" % [rare, epic, legendary]
	elif definition.has("note"):
		text += "\n" + str(definition["note"])
	return text


static func ensure_loaded() -> void:
	if loaded:
		return
	loaded = true
	var config := read_profile()
	balance = maxi(0, int(config.get_value("mastery", "essence", 0)))
	for id in UPGRADES:
		ranks[id] = clampi(int(config.get_value("ranks", id, 0)), 0, COSTS.size())
	unlocked_characters.clear()
	for key in config.get_section_keys("characters") if config.has_section("characters") else PackedStringArray():
		if config.get_value("characters", key, false) == true:
			unlocked_characters[key] = true


static func deposit(amount: int) -> Error:
	ensure_loaded()
	pending_essence += maxi(0, amount)
	if pending_essence == 0:
		return OK
	var result := save_profile(balance + pending_essence, ranks)
	if result == OK:
		balance += pending_essence
		pending_essence = 0
	return result


static func purchase(id: String) -> Error:
	if not UPGRADES.has(id):
		return ERR_INVALID_PARAMETER
	ensure_loaded()
	var result := deposit(0)
	if result != OK:
		return result
	var rank: int = ranks[id]
	if rank >= COSTS.size() or balance < COSTS[rank]:
		return ERR_UNAVAILABLE
	var upgraded := ranks.duplicate()
	upgraded[id] = rank + 1
	var remaining: int = balance - COSTS[rank]
	result = save_profile(remaining, upgraded)
	if result == OK:
		balance = remaining
		ranks = upgraded
	return result


static func character_unlocked(kind: int, _model: int = -1) -> bool:
	if not Characters.is_classic(kind):
		return false
	ensure_loaded()
	return kind == Characters.Kind.ARCANIST or unlocked_characters.has(str(kind))


static func unlock_character(kind: int, _model: int = -1) -> Error:
	if not Characters.is_classic(kind):
		return ERR_INVALID_PARAMETER
	if character_unlocked(kind):
		return ERR_ALREADY_EXISTS
	return buy_characters([str(kind)], CHARACTER_COST)


static func buy_characters(keys: Array[String], price: int) -> Error:
	var result := deposit(0)
	if result != OK:
		return result
	if balance < price:
		return ERR_UNAVAILABLE
	var config := read_profile()
	config.set_value("mastery", "essence", balance - price)
	for key in keys:
		config.set_value("characters", key, true)
	result = write_profile(config)
	if result == OK:
		balance -= price
		for key in keys:
			unlocked_characters[key] = true
	return result


static func read_profile() -> ConfigFile:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	return config


static func write_profile(config: ConfigFile) -> Error:
	var temporary := SAVE_PATH + ".tmp"
	var result := config.save(temporary)
	if result != OK:
		return result
	return DirAccess.rename_absolute(temporary, SAVE_PATH)


static func save_profile(essence: int, upgrades: Dictionary) -> Error:
	var config := read_profile()
	config.set_value("mastery", "essence", essence)
	for id in upgrades:
		config.set_value("ranks", id, upgrades[id])
	return write_profile(config)


static func reset_progress() -> Error:
	var empty := ConfigFile.new()
	empty.set_value("mastery", "essence", 0)
	var result := write_profile(empty)
	if result == OK:
		loaded = false
		pending_essence = 0
		ensure_loaded()
	return result
