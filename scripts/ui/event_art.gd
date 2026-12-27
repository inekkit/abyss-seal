extends RefCounted

const ALTAR = preload("res://art/arena/events/altar-standalone.png")
static var altars: Dictionary[bool, AtlasTexture] = {}
const ICONS = preload("res://art/arena/events/icons-v210.png")
const SITES = preload("res://art/arena/events/sites-v210.png")
static var props: Dictionary[int, AtlasTexture] = {}
static var icons: Dictionary[int, AtlasTexture] = {}


# Новые события используют родственные символы из существующего атласа.
static func icon(index: int) -> AtlasTexture:
	const Kind = preload("res://scripts/arena_event_director.gd").Kind
	match index:
		Kind.ECLIPSE: index = Kind.BLOOD_MOON
		Kind.GOLD_RUSH: index = Kind.ESSENCE
		Kind.INVASION: index = Kind.SURGE
		Kind.MERCHANT: index = Kind.ALTAR
		Kind.FRACTURE: index = Kind.ANOMALY
	if not icons.has(index):
		var texture := AtlasTexture.new()
		var cell := ICONS.get_size() / Vector2(5, 4)
		texture.atlas = ICONS
		texture.region = Rect2(Vector2(index % 5, index / 5) * cell, cell)
		texture.filter_clip = true
		icons[index] = texture
	return icons[index]


static func altar(spent: bool) -> AtlasTexture:
	if not altars.has(spent):
		var texture := AtlasTexture.new()
		var midpoint := floorf(ALTAR.get_width() * 0.5)
		texture.atlas = ALTAR
		texture.region = Rect2(float(spent) * midpoint, 0.0, midpoint, ALTAR.get_height())
		texture.filter_clip = true
		altars[spent] = texture
	return altars[spent]


static func altar_anchor(spent: bool) -> Vector2:
	# Точка привязки каждого кадра находится в центре основания постамента, за передней ступенью.
	return Vector2(0.473, 0.821) if spent else Vector2(0.525, 0.821)


static func prop(index: int) -> AtlasTexture:
	if not props.has(index):
		var texture := AtlasTexture.new()
		var cell := SITES.get_size() * 0.25
		texture.atlas = SITES
		texture.region = Rect2(Vector2(index % 4, index >> 2) * cell, cell).grow(-13.0)
		texture.filter_clip = true
		props[index] = texture
	return props[index]

