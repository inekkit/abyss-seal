extends RefCounted

const VOWS := {
	"glass": ["berserker", "crusher"], "swift": ["archmage", "void_echo"],
	"mystic": ["energy_lord", "resonator"], "warden": ["bastion", "phantom_guard"],
	"hunter": ["sniper", "space_lord"], "harvester": ["knowledge_eater", "soul_alchemist"],
}
const DATA := {
	"berserker": ["Берсерк", "Чем меньше здоровья, тем выше урон основных атак (до +40% при 15% HP). Ниже 35% HP интервал атак −12%.", 0],
	"crusher": ["Разрушитель", "Шанс крита +6%, множитель крита +15%. Крит создаёт взрыв вокруг цели не чаще раза в 2 с.", 1],
	"archmage": ["Архимаг", "Каждая основная атака уменьшает интервал на 4%, до пяти зарядов. Через 4 с без атаки заряды начинают угасать.", 2],
	"void_echo": ["Эхо пустоты", "Основные атаки имеют шанс 18% повториться с 40% урона. Повторения не порождают новых залпов.", 3],
	"energy_lord": ["Повелитель энергии", "Откат активной способности −16%. Убийства снимают ещё 0,7 с, не чаще раза в 1,2 с.", 4],
	"resonator": ["Магический резонатор", "Активная способность сильнее на 15%. После её применения урон основных атак +24% на 5 с.", 5],
	"bastion": ["Бастион", "+24 к максимуму HP и −10% входящего урона. Получение урона вызывает ударную волну раз в 4 с.", 6],
	"phantom_guard": ["Призрачный страж", "+9% к шансу уклонения. После уклонения следующая основная атака сильнее на 24%.", 7],
	"sniper": ["Снайпер", "Дальность +12%. У внешней границы атаки бонус к урону достигает +24%.", 8],
	"space_lord": ["Повелитель пространства", "Увеличивает область атаки. Каждые 5 с волна отбрасывает и замедляет обычных врагов.", 9],
	"knowledge_eater": ["Пожиратель знаний", "+1 XP за сферу и +26 к радиусу сбора. Каждые 12 сфер дают +20% урона основных атак на 5 с.", 10],
	"soul_alchemist": ["Алхимик душ", "Каждая четвёртая сфера лечит 3 HP, каждая двенадцатая даёт импульс и временное усиление.", 11],
	"meteor_barrage": ["Метеоритный шквал", "При попадании огненный шар взрывается и ненадолго поджигает землю.", 12],
	"phoenix_flame": ["Пламя феникса", "Огненные шары пронзают ещё две цели и оставляют горящий след.", 13],
	"permafrost": ["Вечная мерзлота", "Попадания оставляют морозную область, которая наносит урон и замедляет врагов.", 14],
	"shard_apocalypse": ["Осколочный апокалипсис", "Попадания выпускают три коротких ослабленных осколка.", 15],
	"thunder_cascade": ["Грозовой каскад", "Удар молнии перескакивает на три соседние цели с убывающим уроном.", 16],
	"sky_wrath": ["Гнев небес", "Не чаще раза в 2,5 с молния вызывает сильный дополнительный удар по области.", 17],
	"endless_vortex": ["Бесконечный вихрь", "Руны возвращаются к магу, нанося 50% урона и снова поражая цели.", 18],
	"rune_storm": ["Рунный шторм", "После атаки следуют два ослабленных круговых залпа под разными углами.", 19],
}
const SPELLS := {
	0: {"meteor_barrage": {"damage": 3, "cinder_radius": 1}, "phoenix_flame": {"cooldown": 2, "multi_shot": 1, "range": 1}},
	1: {"permafrost": {"range": 2, "ice_hold": 2}, "shard_apocalypse": {"crit_chance": 2, "cooldown": 2, "multi_shot": 1}},
	2: {"thunder_cascade": {"range": 2, "cooldown": 2, "multi_shot": 1}, "sky_wrath": {"damage": 2, "crit_damage": 2, "thunder_radius": 1}},
	3: {"endless_vortex": {"rune_ring": 1, "rune_spiral": 1, "range": 1}, "rune_storm": {"rune_echo": 1, "cooldown": 2, "rune_ring": 1}},
}
const AFFINITY := {
	"berserker": ["damage", "vitality", "cinder_radius"], "crusher": ["crit_chance", "crit_damage"],
	"archmage": ["cooldown", "rhythm"], "void_echo": ["multi_shot", "magic_echo"],
	"energy_lord": ["ultimate", "accumulator"], "resonator": ["ultimate", "resonance"],
	"bastion": ["vitality", "retaliation", "regeneration"], "phantom_guard": ["evasive_guard", "speed"],
	"sniper": ["range", "long_strike"], "space_lord": ["range", "repelling_pulse"],
	"knowledge_eater": ["experience", "orb_charge"], "soul_alchemist": ["magnet", "living_orb"],
}

var vow := ""
var weapon := ""
var tempo := 0
var empower_attack := false


func spell_offers(kind: int, ranks: Dictionary) -> Array[String]:
	var result: Array[String] = []
	if not weapon.is_empty() or not SPELLS.has(kind):
		return result
	for id: String in SPELLS[kind]:
		var requirements: Dictionary = SPELLS[kind][id]
		if requirements.keys().all(func(key: String) -> bool: return ranks.get(key, 0) >= requirements[key]):
			result.append(id)
	return result


func spell_offer(kind: int, ranks: Dictionary) -> String:
	var offers := spell_offers(kind, ranks)
	return "" if offers.is_empty() else offers[0]


static func condition_text(id: String) -> String:
	var names := {"damage": "урон", "cinder_radius": "радиус огня", "cooldown": "темп атак", "multi_shot": "раздвоение чар",
		"range": "дальность", "ice_hold": "заморозка", "crit_chance": "шанс крита", "crit_damage": "урон крита",
		"thunder_radius": "радиус молнии", "rune_ring": "рунный венец", "rune_spiral": "спираль древних", "rune_echo": "рунное эхо"}
	for kind: int in SPELLS:
		if not SPELLS[kind].has(id):
			continue
		var ranks: Dictionary = SPELLS[kind][id]
		var parts := PackedStringArray()
		for key: String in ranks:
			parts.append("%s ×%d" % [names.get(key, key), ranks[key]])
		var heroes := ["Арканист", "Ледоткач", "Громовест", "Хранитель рун"]
		return "\n%s · %s" % [heroes[kind], ", ".join(parts)]
	return ""


static func card(id: String, category: String) -> Dictionary:
	var entry: Array = DATA[id]
	return {"id": id, "name": entry[0], "description": entry[1], "rarity": category, "fixed": true}

