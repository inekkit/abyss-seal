extends RefCounted

enum Kind { ARCANIST, ICE, THUNDER, RUNES, NAZUNA, REM, GOJO, EVA, RAM, FRIEREN, MARIN, JINWOO, CAPRI }
enum EvaVariant { UNIT_00, UNIT_01, UNIT_02 }
enum GojoSpell { BLUE, RED, PURPLE }

const SPRITE_FRAMES := {
	Kind.ARCANIST: preload("res://resources/arcanist-v2-frames.tres"),
	Kind.ICE: preload("res://resources/ice-weaver-v2-frames.tres"),
	Kind.THUNDER: preload("res://resources/storm-herald-v2-frames.tres"),
	Kind.RUNES: preload("res://resources/rune-keeper-v2-frames.tres"),
}
const ROSTER := [
	{
		"name": "Арканист",
		"description": "Огненный шар летит в ближайшего врага и наносит урон при попадании.",
		"ability": "Огненный катаклизм",
		"effect": "Пять мощных огненных шаров летят в ближайших врагов и взрываются при попадании.",
		"cooldown": 48.0, "min_cooldown": 18.0,
		"color": Color("#C6A5FF"),
		"tint": Color.WHITE,
	},
	{
		"name": "Ледоткач",
		"description": "Ледяной осколок ранит цель и замедляет её на 2 секунды.",
		"ability": "Абсолютный ноль",
		"effect": "Ледяная волна наносит урон, замораживает обычных врагов на 2,6 с и замедляет боссов. Осколки наносят замороженным целям на 25% больше урона.",
		"cooldown": 45.0, "min_cooldown": 17.0,
		"color": Color("#8CE5FF"),
		"tint": Color.WHITE,
	},
	{
		"name": "Громовест",
		"description": "Молния падает прямо на цель. Враги рядом получают часть урона.",
		"ability": "Гнев небес",
		"effect": "Молния переходит между пятью ближайшими врагами. Каждый следующий удар слабее предыдущего.",
		"cooldown": 38.0, "min_cooldown": 15.0,
		"color": Color("#FFE18B"),
		"tint": Color.WHITE,
	},
	{
		"name": "Хранитель рун",
		"description": "Четыре руны разлетаются от героя в разные стороны. За испытания можно добавить руны.",
		"ability": "Великая печать",
		"effect": "Вращающиеся руны наносят урон 5 с и снижают получаемый урон на 22%. В конце выпускают мощную волну и залп.",
		"cooldown": 55.0, "min_cooldown": 20.0,
		"color": Color("#8EFFC8"),
		"tint": Color.WHITE,
	},
]

static var selected: int = Kind.ARCANIST
static var eva_variant: int = EvaVariant.UNIT_00


static func available() -> Array[int]:
	return [Kind.ARCANIST, Kind.ICE, Kind.THUNDER, Kind.RUNES]


static func is_classic(kind: int) -> bool:
	return kind >= Kind.ARCANIST and kind <= Kind.RUNES


static func profile_for(kind: int, _variant: int = -1) -> Dictionary:
	return ROSTER[kind if is_classic(kind) else Kind.ARCANIST]


static func frames_for(kind: int, _variant: int = -1) -> SpriteFrames:
	return SPRITE_FRAMES.get(kind, SPRITE_FRAMES[Kind.ARCANIST]) as SpriteFrames
