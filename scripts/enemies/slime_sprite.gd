@tool
extends AnimatedSprite2D

const SHEETS := {
	"idle": "idle.png",
	"walk": "walk.png",
	"run": "run.png",
	"jump": "jump.png",
	"attack": "attack_1.png",
	"attack_2": "attack_2.png",
	"attack_3": "attack_3.png",
	"run_attack": "run+attack.png",
	"hurt": "hurt.png",
	"death": "dead.png",
}

@export_dir var sprite_directory := "res://art/enemies/refresh/slimes/blue"
@export var frame_size := Vector2i.ZERO
@export var sheet_frame_sizes: Dictionary[StringName, Vector2i] = {}
@export_tool_button("Обновить кадры из PNG") var import_button: Callable = load_sheets


func _ready() -> void:
	if sprite_frames.get_frame_count(&"idle") == 0:
		load_sheets()


func load_sheets() -> void:
	# Список файлов читаем через загрузчик ресурсов, чтобы поиск работал и после упаковки игры.
	var paths := {}
	for file in ResourceLoader.list_directory(sprite_directory):
		if file.get_extension().to_lower() == "png":
			paths[file.to_lower()] = sprite_directory.path_join(file)

	if paths.is_empty():
		return

	var updated := sprite_frames.duplicate() as SpriteFrames
	for state in SHEETS:
		var path: String = paths.get(SHEETS[state], "")
		if path.is_empty():
			continue
		var texture := ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_REPLACE) as Texture2D
		if texture == null:
			continue
		var dimensions := Vector2i(texture.get_width(), texture.get_height())
		var cell: Vector2i = sheet_frame_sizes.get(StringName(state), frame_size)
		if cell == Vector2i.ZERO:
			cell = infer_cell(dimensions)
		if cell.x <= 0 or cell.y <= 0 or dimensions.x % cell.x != 0 or dimensions.y % cell.y != 0:
			push_warning("Slime: %s (%s) cannot be divided into %s frames." % [path, dimensions, cell])
			continue

		updated.clear(state)
		for y in range(0, dimensions.y, cell.y):
			for x in range(0, dimensions.x, cell.x):
				var frame := AtlasTexture.new()
				frame.atlas = texture
				frame.region = Rect2(Vector2(x, y), Vector2(cell))
				frame.filter_clip = true
				updated.add_frame(state, frame)

	sprite_frames = updated
	if sprite_frames.get_frame_count(&"idle") > 0:
		play(&"idle")


func infer_cell(dimensions: Vector2i) -> Vector2i:
	var side := mini(dimensions.x, dimensions.y)
	if side > 0 and maxi(dimensions.x, dimensions.y) % side == 0:
		return Vector2i(side, side)
	return dimensions
