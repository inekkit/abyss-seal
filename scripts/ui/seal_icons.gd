extends RefCounted

const MENU = preload("res://art/ui/seal/menu-icons.png")
const REWARDS = preload("res://art/ui/seal/reward-icons.png")
const STATS = preload("res://art/ui/seal/stat-icons.png")
const ESSENCE = preload("res://art/ui/seal/essence-shard.png")
const STAT_SLOTS := {
	"dodge": 0, "movement": 1, "stride": 1, "nomad": 1,
	"area": 2, "thunder_radius": 2, "capri_network": 2, "cinder_radius": 2, "beam_width": 2, "red_reach": 2, "flail_size": 2, "marin_burst": 2,
	"range": 3, "reach": 3, "sweep_range": 3,
	"damage": 4, "force": 4, "splash_power": 4, "capri_trace": 4, "precision_bargain": 4, "power": 4, "vigor": 4, "rune_power": 4, "pierce_power": 4, "jinwoo_venom": 4,
	"attack_speed": 5, "cooldown": 5, "cadence": 5, "tempo": 5,
	"ultimate": 6, "focus": 6, "attunement": 6, "ultimate_cooldown": 6,
	"crit_chance": 7, "crit_damage": 8,
	"health": 9, "vitality": 9,
	"regeneration": 10, "keeper_bargain": 10, "auto_heal": 10, "recovery": 10, "blood_swarm": 10,
	"guard": 11, "ward": 11, "warden": 11,
	"multi_shot": 12, "double_slash": 12, "double_spin": 12, "marin_double_stitch": 12, "rune_ring": 12,
	"speed": 13, "projectile_speed": 13, "wind_speed": 13, "ram_wind": 13,
	"experience": 14, "xp": 14, "harvester": 14, "magnet": 15,
}
const SECOND_CHANCE = preload("res://art/ui/seal/second-chance-wings.png")
const MENU_KEYS := [
	"play", "character", "book", "achievement",
	"mastery", "settings", "exit", "overview",
	"boss", "enemy", "ability", "chest",
	"back", "quill", "pause", "retry",
]
const REWARD_SLOTS := {
	"crit_chance": 2, "crit_damage": 0, "dodge": 7,
	"cinder_radius": 8, "ice_hold": 6, "rune_power": 10,
	"red_reach": 8, "pierce_power": 0, "wind_speed": 3,
	"damage": 0, "cooldown": 1, "range": 2, "sweep_range": 2,
	"speed": 3, "flail_size": 3, "ram_wind": 3,
	"multi_shot": 4, "double_slash": 4, "double_spin": 4,
	"auto_heal": 5, "vitality": 5, "blood_swarm": 5, "recovery": 5,
	"beam_width": 8, "marin_burst": 8, "marin_double_stitch": 4, "jinwoo_venom": 0, "jinwoo_legion": 11, "capri_trace": 13, "capri_network": 10,
	"guard": 6, "warden": 6, "stride": 7, "storm": 8,
	"rune_ring": 10, "mass_kill": 11, "power": 13,
	"focus": 13, "ultimate": 13, "mystic": 13, "luck": 14, "harvester": 14,
	"hunter": 15, "nomad": 15, "dusk": 13, "tempo": 1,
}

static var cache: Dictionary[String, AtlasTexture] = {}


static func menu(key: String) -> AtlasTexture:
	var index := MENU_KEYS.find(key)
	return slice(MENU, "menu/" + key, index) if index >= 0 else null


static func reward(key: String, fallback: int = 12) -> Texture2D:
	if key == "second_chance":
		return SECOND_CHANCE
	if key == "essence":
		return ESSENCE
	if STAT_SLOTS.has(key):
		var slot: int = STAT_SLOTS[key]
		return slice(STATS, "stat/%d" % slot, slot)
	var index: int = REWARD_SLOTS.get(key, fallback)
	return slice(REWARDS, "reward/%d" % index, index)


static func slice(sheet: Texture2D, key: String, index: int) -> AtlasTexture:
	if not cache.has(key):
		var tile := sheet.get_size() / 4.0
		var texture := AtlasTexture.new()
		texture.atlas = sheet
		texture.region = Rect2(Vector2(index % 4, floori(index / 4.0)) * tile, tile)
		texture.filter_clip = true
		cache[key] = texture
	return cache[key]
