extends RefCounted

const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const Discoveries = preload("res://scripts/run_discoveries.gd")
const Evolutions = preload("res://scripts/run_evolutions.gd")
const EFFECTS = preload("res://art/ui/builds/effects.png")
const ATLAS := [
	preload("res://art/ui/builds/vow.png"), preload("res://art/ui/builds/curse.png"),
	preload("res://art/ui/builds/affix.png"), preload("res://art/ui/builds/altar.png"),
]


static func tile(index: int) -> AtlasTexture:
	return SealIcons.slice(ATLAS[index >> 4], "expansion/%d" % index, index % 16)


static func effect(index: int) -> AtlasTexture:
	return SealIcons.slice(EFFECTS, "expansion/effect/%d" % index, index)


static func icon(id: String) -> AtlasTexture:
	for collection: Dictionary in [Evolutions.DATA, Discoveries.CURSES, Discoveries.SYNERGIES, Discoveries.LEGACIES, Discoveries.ELITES, Discoveries.DEALS, Discoveries.EVENTS]:
		if collection.has(id):
			return tile(collection[id][2])
	return null

