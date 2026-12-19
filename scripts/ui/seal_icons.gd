extends RefCounted

const BADGE_ALPHA = preload("res://resources/badge_alpha.gdshader")
static var badge_material: ShaderMaterial
const BADGE_SHEET = preload("res://art/achievements/badges.png")
const CHEST_SHEET = preload("res://art/ui/seal/trial-sigils-chest.png")
const POTION = preload("res://art/items/healing-potion.png")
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

# Двухцветные пиксельные силуэты. Каждая строка значка занимает 14 бит.
const BADGES := {
	"play": [0x0007,0x000f,0x001e,0x003c,0x1878,0x0cf0,0x07e0,0x03c0,0x07e0,0x0c30,0x1818,0x3800,0x3000],
	"character": [0x03c0,0x07e0,0x0ff0,0x1e78,0x1c38,0x1a58,0x1818,0x0c30,0x07e0,0x1ff8,0x3bdc,0x318c,0x2004],
	"book": [0,0x1e3c,0x33e6,0x2184,0x2184,0x2184,0x2184,0x2184,0x2184,0x3ffc,0x1ff8,0x03c0],
	"achievement": [0x0ff0,0x3ffc,0x2ff4,0x2ff4,0x1ff8,0x07e0,0x03c0,0x0180,0x0180,0x03c0,0x07e0,0x0ff0],
	"mastery": [0x0180,0x03c0,0x07e0,0x03c0,0x0180,0x0180,0x0ff0,0x0810,0x1c38,0x3e7c,0x1c38,0x0810],
	"settings": [0x03c0,0x03c0,0x1ff8,0x1ff8,0x0e70,0x3c3c,0x3c3c,0x0e70,0x1ff8,0x1ff8,0x03c0,0x03c0],
	"exit": [0x1fc0,0x1040,0x1040,0x1008,0x100c,0x13fe,0x13fe,0x100c,0x1008,0x1040,0x1040,0x1fc0],
	"overview": [0x1ff0,0x2018,0x2ffc,0x2004,0x2ff4,0x2004,0x2ff4,0x2004,0x2f04,0x2004,0x3ffc],
	"boss": [0x2004,0x300c,0x381c,0x1ff8,0x0ff0,0x1ff8,0x1818,0x1a58,0x1ff8,0x07e0,0x0660],
	"enemy": [0x07e0,0x0ff0,0x1ff8,0x1ff8,0x1998,0x1998,0x0ff0,0x0660,0x07e0,0x05a0],
	"ability": [0x0180,0x0180,0x03c0,0x03c0,0x0e70,0x3c3c,0x0e70,0x03c0,0x03c0,0x0180,0x0180],
	"chest": [0,0x0ff0,0x1998,0x318c,0x318c,0x3ffc,0x23c4,0x2184,0x2004,0x3ffc],
	"back": [0,0x0300,0x0600,0x0c00,0x1ff8,0x3ffc,0x1c0c,0x0c0c,0x060c,0x0318,0x0030],
	"quill": [0x000e,0x003e,0x007e,0x00fc,0x01f0,0x03fc,0x03f0,0x07c0,0x0780,0x0c00,0x1800,0x3000],
	"pause": [0,0x0e70,0x0e70,0x0e70,0x0e70,0x0e70,0x0e70,0x0e70,0x0e70,0x0e70],
	"retry": [0,0x07e4,0x0ffc,0x181c,0x303c,0x3000,0x3000,0x300c,0x1818,0x0ff0,0x07e0],
	"diamond": [0x0180,0x03c0,0x07e0,0x0ff0,0x1ff8,0x3ffc,0x3ffc,0x1ff8,0x0ff0,0x07e0,0x03c0,0x0180],
	"screen": [0,0x3ffc,0x2004,0x2004,0x2004,0x2004,0x2004,0x3ffc,0x0180,0x0180,0x07e0],
	"sound": [0x0040,0x00c8,0x01c4,0x0fd2,0x0fd2,0x0fd2,0x0fd2,0x01c4,0x00c8,0x0040],
}
static var cache: Dictionary[String, AtlasTexture] = {}
static var badges: Dictionary[String, ImageTexture] = {}


# Значки главного меню. Один элемент сетки занимает два экранных пикселя.
const MENU_PIXELS := {
	"play": [
		"..........oHHH",
		".........oHHLo",
		"........oHHLo.",
		".......oHHLo..",
		"......oHHLo...",
		"..G..oHHLo....",
		"..GGohHLo.....",
		"...GGHLo......",
		"...oAGG.......",
		"..oLo.GG......",
		".oLo...G......",
		"GGo...........",
		"GA............",
		"..............",
	],
	"book": [
		"..............",
		".ooooo..ooooo.",
		"ohHHHHooHHHHho",
		"oLoooLhhLoooLo",
		"oLoGoLhhLoGoLo",
		"oLoGoLhhLoGoLo",
		"oLoooLhhLoooLo",
		"oLhhhLhhLhhhLo",
		"oLoooLhhLoooLo",
		"oHHHHLhhLHHHHo",
		"ohhhhLGGLhhhho",
		"oLLLLooooLLLLo",
		".....oooo.....",
		"..............",
	],
	"achievement": [
		"..............",
		"..oHHHHHHHHo..",
		"oooGAGGGGGGooo",
		"GGoGAGGGGGAoGG",
		"GoLGAHGGGGAoAG",
		"AGoGAHGGGGAoGA",
		".AGoGAGGGGoGA.",
		"..AAoGAGGoAA..",
		".....oGGo.....",
		"......HA......",
		".....oGAo.....",
		"....oHHGGo....",
		"...oLLLLLLo...",
		"..............",
	],
	"mastery": [
		"......GG......",
		".....GHAG.....",
		"....GHGGAG....",
		".....GAAG.....",
		"......GG......",
		"......hh......",
		"..hhhhhhhhhh..",
		"..h...h....h..",
		".oHo..h...oHo.",
		"oHLLo.H..oHLLo",
		".oLo.HLHo.oLo.",
		"....oHLLLo....",
		".....oLLo.....",
		"......oo......",
	],
	"settings": [
		".....oHHo.....",
		"..HH.oHLo.HH..",
		".HHHHHHHHHHHL.",
		".oHLhhhhhLhLo.",
		"..HLhhoohhLL..",
		"oHHhhoGGoLhHHo",
		"HHhhoGHAGoLhhL",
		"LhhhoGAAAoLhhL",
		"oLLhhoAAoLhLLo",
		"..LLhhoohhLL..",
		".oLLhhhhhLLLo.",
		".oLLLLLLLLLLo.",
		"..oo.oLLo.oo..",
		".....oLLo.....",
	],
	"quill": [
		".........oHHHH",
		".......oHHHHLo",
		"......oHHHhLLo",
		".....oHHHhLLo.",
		"....oHHHhLo...",
		"....oHHhLLLo..",
		"...oHHhLLLo...",
		"...oLhLoo.....",
		"...oGLLo......",
		"...GAoo.......",
		"..GA..........",
		".GA...oHHHHHo.",
		"G....oLLLLLLo.",
		"..............",
	],
	"exit": [
		"..oooooo......",
		".oHHHHHHo.....",
		".oHLooLLo.....",
		".oHL.oLLo.G...",
		".oHL.oLo..HG..",
		".oHL.o....GHG.",
		".oHL.GHHHHHHHG",
		".oHL.AGGGGGGGA",
		".oHL.o....GGA.",
		".oHL.oLo..GA..",
		".oHL.oLLo.A...",
		".oHLooLLo.....",
		".oHHHHHHo.....",
		"..oooooo......",
	],
}
const MENU_COLORS := {
	"o": Color("#382451"), "L": Color("#936DCA"), "h": Color("#C7AEFF"),
	"H": Color("#FFF3E3"), "G": Color("#FFD07E"), "A": Color("#C67A48"),
}


static func main_menu(key: String) -> ImageTexture:
	var cache_key := "main/" + key
	if badges.has(cache_key):
		return badges[cache_key]
	var image := Image.create_empty(28, 28, false, Image.FORMAT_RGBA8)
	var rows: Array = MENU_PIXELS[key]
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if row[x] != ".":
				image.fill_rect(Rect2i(2 * x, 2 * y, 2, 2), MENU_COLORS[row[x]])
	badges[cache_key] = ImageTexture.create_from_image(image)
	return badges[cache_key]


static func menu(key: String) -> ImageTexture:
	if MENU_PIXELS.has(key):
		return main_menu(key)
	if not BADGES.has(key):
		return null
	if badges.has(key):
		return badges[key]
	var rows: Array = BADGES[key]
	var image := Image.create_empty(28, 28, false, Image.FORMAT_RGBA8)
	var warm := key in ["play", "achievement", "diamond"]
	var mid := Color("#FFCD75") if warm else Color("#C7AEFF")
	var low := Color("#BD6C41") if warm else Color("#8665C3")
	for y in range(rows.size()):
		for x in range(14):
			var bit := 1 << (13-x)
			if not (rows[y] & bit):
				continue
			var color := mid if y < 7 else low
			if y == 0 or not (rows[y-1] & bit):
				color = Color("#FFF4D1") if warm else Color("#F7EAFF")
			image.fill_rect(Rect2i(x*2, y*2 + 1, 2, 2), color)
	badges[key] = ImageTexture.create_from_image(image)
	return badges[key]



# Статистика использует детальные символы, навигация — компактные силуэты.
static func set_detail(icon: TextureRect, texture: Texture2D) -> void:
	icon.texture = texture
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if texture is AtlasTexture and texture.atlas == BADGE_SHEET:
		if badge_material == null:
			badge_material = ShaderMaterial.new()
			badge_material.shader = BADGE_ALPHA
		icon.material = badge_material
	else:
		icon.material = null


static func metric(key: String) -> Texture2D:
	match key:
		"time": return reward("ultimate_cooldown")
		"level": return badge(1)
		"bosses": return badge(4)
		"trials": return badge(9)
		"kills": return badge(3)
		"damage_dealt": return reward("damage")
		"damage_taken": return reward("guard")
		"dps": return reward("tempo")
		"healing": return reward("regeneration")
		"potions": return POTION
		"chest": return slice(CHEST_SHEET, "chest", 0, 2)
		_: return reward(key)


static func badge(index: int) -> AtlasTexture:
	return slice(BADGE_SHEET, "badge/%d" % index, index)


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


static func slice(sheet: Texture2D, key: String, index: int, columns: int = 4) -> AtlasTexture:
	if not cache.has(key):
		var tile := Vector2.ONE * (sheet.get_width() / float(columns))
		var texture := AtlasTexture.new()
		texture.atlas = sheet
		texture.region = Rect2(Vector2(index % columns, floori(index / float(columns))) * tile, tile)
		texture.filter_clip = true
		cache[key] = texture
	return cache[key]
