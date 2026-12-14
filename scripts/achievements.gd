extends Node

signal achievement_unlocked(id: String)
signal progress_reset

const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const Mastery = preload("res://scripts/mastery.gd")
const AchievementsToast = preload("res://scripts/ui/achievements_toast.gd")
const ICON_ATLAS_PATH := "res://art/achievements/badges.png"
const ICON_SIZE := 128

const BADGES := [
	{"id": "survival", "name": "Пять минут до рассвета", "description": "Продержись 5 минут в одном забеге.", "metric": "seconds", "target": 300},
	{"id": "level", "name": "Маг двадцатого круга", "description": "Достигни 20-го уровня в одном забеге.", "metric": "level", "target": 20},
	{"id": "rift", "name": "По ту сторону печати", "description": "Запечатай разлом в обычном испытании.", "metric": "rifts", "target": 1},
	{"id": "first_boss", "name": "Трон опустел", "description": "Победи первого босса арены.", "metric": "bosses", "target": 1},
	{"id": "two_bosses", "name": "Две короны", "description": "Победи двух боссов за один забег.", "metric": "run_bosses", "target": 2},
	{"id": "duelist", "name": "Танец с бездной", "description": "Уклонись от 100 попаданий за все забеги.", "metric": "dodged_hits", "target": 100, "reward_icon": "stride"},
	{"id": "slime", "name": "Между каплями", "description": "Переживи волну слаймов без касания.", "metric": "clean_walls", "target": 1},
	{"id": "magnet", "name": "Закон притяжения", "description": "Подбери магнит опыта, появившийся на арене.", "metric": "magnets", "target": 1},
	{"id": "synergy", "name": "Две силы — одна воля", "description": "Открой синергию, подняв две ветки билда до II уровня.", "metric": "synergy", "target": 1},
	{"id": "sigils", "name": "Двойная печать", "description": "Собери две разных печати за один забег.", "metric": "sigils", "target": 2},
	{"id": "mastery", "name": "Грань совершенства", "description": "Доведи любое постоянное улучшение до V ранга.", "metric": "mastery", "target": 5},
	{"id": "orbs", "name": "Кристальный астроном", "description": "Собери 1 000 сфер опыта за все забеги.", "metric": "orbs", "target": 1000},
	{"id": "revived", "name": "Крылья над бездной", "description": "Переживи смертельный удар благодаря «Второму шансу».", "metric": "revivals", "target": 1, "reward_icon": "second_chance"},
	{"id": "eight_trials", "name": "Двойной круг испытаний", "description": "Пройди восемь испытаний в одном забеге.", "metric": "run_trials", "target": 8, "menu_icon": "achievement"},
	{"id": "relic_hunter", "name": "Охотник за реликвиями", "description": "Открой десять сундуков за все забеги.", "metric": "chests", "target": 10, "menu_icon": "chest"},
	{"id": "arena_veteran", "name": "Арена помнит", "description": "Победи 500 врагов за один забег.", "metric": "run_kills", "target": 500, "reward_icon": "hunter"},
	{"id": "critical_hits", "name": "Слабое место", "description": "Нанеси 250 критических ударов за все забеги.", "metric": "critical_hits", "reward_icon": "damage", "target": 250},
	{"id": "field_medic", "name": "Последняя капля", "description": "Выпей 20 зелий восстановления за все забеги.", "metric": "potions_drunk", "reward_icon": "recovery", "target": 20},
	{"id": "three_crowns", "name": "Башня корон", "description": "Победи трёх боссов за один забег.", "metric": "run_bosses", "target": 3, "menu_icon": "boss"},
	{"id": "nightmare_boss", "name": "Корона высшего круга", "description": "Победи босса, достигнув 45-го уровня в забеге.", "metric": "boss_level", "target": 45, "menu_icon": "boss"},
]

var stats: Dictionary = {}
var unlocked: Dictionary = {}
var dirty := false
var save_timer: Timer
var icon_atlas: Texture2D


func _ready() -> void:
	var config := Mastery.read_profile()
	for key in config.get_section_keys("achievement_stats") if config.has_section("achievement_stats") else []:
		stats[key] = maxi(0, int(config.get_value("achievement_stats", key, 0)))
	for id in config.get_section_keys("achievements") if config.has_section("achievements") else []:
		unlocked[id] = int(config.get_value("achievements", id, 0))
	save_timer = Timer.new()
	save_timer.wait_time = 6.0
	save_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	save_timer.timeout.connect(flush)
	add_child(save_timer)
	save_timer.start()

	var toast := AchievementsToast.new()
	toast.ledger = self
	add_child(toast)
	achievement_unlocked.connect(toast.enqueue)
	progress_reset.connect(toast.clear)
	Mastery.ensure_loaded()
	for rank in Mastery.ranks.values():
		record_max("mastery", rank)


func add_stat(metric: String, amount: int = 1) -> void:
	record_max(metric, stat(metric) + amount)


func record_max(metric: String, value: int) -> void:
	if value <= stat(metric):
		return
	stats[metric] = value
	dirty = true
	for badge in BADGES:
		if badge["metric"] == metric and value >= badge["target"] and not unlocked.has(badge["id"]):
			unlocked[badge["id"]] = int(Time.get_unix_time_from_system())
			flush()
			achievement_unlocked.emit(badge["id"])


func stat(metric: String) -> int:
	return stats.get(metric, 0)


func badge_for(id: String) -> Dictionary:
	for badge in BADGES:
		if badge["id"] == id:
			return badge
	return {}


func icon_for(id: String) -> Texture2D:
	var badge := badge_for(id)
	if badge.has("reward_icon"):
		return SealIcons.reward(badge["reward_icon"])
	if badge.has("menu_icon"):
		return SealIcons.menu(badge["menu_icon"])
	var index := BADGES.find(badge)
	var texture := AtlasTexture.new()
	if icon_atlas == null:
		icon_atlas = load(ICON_ATLAS_PATH)
	texture.atlas = icon_atlas
	texture.region = Rect2((index % 4) * ICON_SIZE, floori(index / 4.0) * ICON_SIZE, ICON_SIZE, ICON_SIZE)
	texture.filter_clip = true
	return texture


func flush() -> void:
	if not dirty:
		return
	var config := Mastery.read_profile()
	for key in stats:
		config.set_value("achievement_stats", key, stats[key])
	for id in unlocked:
		config.set_value("achievements", id, unlocked[id])
	dirty = Mastery.write_profile(config) != OK


func reset_progress() -> Error:
	var result := Mastery.reset_progress()
	if result != OK:
		return result
	dirty = false
	stats.clear()
	unlocked.clear()
	progress_reset.emit()
	return OK


func _exit_tree() -> void:
	flush()
