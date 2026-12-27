extends RefCounted

const SCENES := [
	preload("res://scenes/enemies/wraith.tscn"),
	preload("res://scenes/enemies/necromancer.tscn"),
	preload("res://scenes/enemies/blight.tscn"),
	preload("res://scenes/enemies/sentinel.tscn"),
]
const NAMES := ["Призрачный рыцарь", "Некромант", "Заражённый слайм", "Каменный страж"]
const HINTS := [
	"Перед рывком показывает путь. Уйди в сторону.",
	"Призывает двух прислужников. Уничтожь его первым.",
	"После гибели оставляет ядовитую лужу на несколько секунд.",
	"Медленно движется и поглощает 25% урона. Держи дистанцию.",
]
const START := [45.0, 90.0, 25.0, 65.0]
const LIMIT := [3, 2, 5, 3]


static func roll(tree: SceneTree, seconds: float) -> int:
	if randf() >= 0.26:
		return -1
	var candidates := PackedInt32Array()
	for index in SCENES.size():
		if seconds >= START[index] and tree.get_node_count_in_group("abyss_" + str(index)) < LIMIT[index]:
			candidates.append(index)
	return -1 if candidates.is_empty() else candidates[randi_range(0, candidates.size() - 1)]


static func configure(enemy, index: int, practice: bool) -> void:
	enemy.set_meta(&"damage_name", NAMES[index])
	enemy.max_health *= [1.12, 1.15, 0.75, 1.55][index]
	enemy.move_speed *= [0.94, 0.72, 0.91, 0.63][index]
	enemy.contact_damage *= [1.0, 0.82, 0.78, 1.32][index]
	enemy.experience_reward = 0 if practice else [5, 6, 3, 6][index]
	if index == 3:
		enemy.armor_scale = 0.75
