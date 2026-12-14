extends Control

const Characters = preload("res://scripts/player/characters.gd")
const PLAYER = preload("res://scenes/player/player.tscn")
const INK = preload("res://scripts/ui/play_character_silhouette.gdshader")

var figure := AnimatedSprite2D.new()
var frames_fallback: SpriteFrames
var bounds := Rect2()
var fade: Tween


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	show_behind_parent = true
	resized.connect(place_figure)
	figure.centered = false
	figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var ink := ShaderMaterial.new()
	ink.shader = INK
	figure.material = ink
	add_child(figure)
	hide()


func show_character(kind: int, variant: int) -> void:
	var frames := Characters.frames_for(kind, variant)
	var motion := &"idle"
	if frames == null:
		if frames_fallback == null:
			var base := PLAYER.instantiate()
			frames_fallback = (base.get_node("AnimatedSprite2D") as AnimatedSprite2D).sprite_frames
			base.free()
		frames = frames_fallback
		motion = &"walk"
	if figure.sprite_frames != frames:
		figure.sprite_frames = frames
		bounds = Rect2()
		for index in range(frames.get_frame_count(motion)):
			var texture := frames.get_frame_texture(motion, index)
			var image := texture.get_image()
			if texture is AtlasTexture:
				image = texture.atlas.get_image().get_region(Rect2i(texture.region))
			var used := Rect2(image.get_used_rect())
			if used.has_area():
				bounds = bounds.merge(used) if bounds.has_area() else used
	figure.play(motion)
	var profile := Characters.profile_for(kind, variant)
	var accent: Color = profile["color"]
	(figure.material as ShaderMaterial).set_shader_parameter("ink", accent.lerp(Color("#F5DFFF"), 0.55))
	if fade != null:
		fade.kill()
	if not visible:
		modulate.a = 0.0
	show()
	place_figure()
	fade = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade.tween_property(self, "modulate:a", 0.58, 0.22)


func hide_character() -> void:
	if not visible:
		return
	if fade != null:
		fade.kill()
	fade = create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.16)
	fade.tween_callback(hide)
	fade.tween_callback(figure.pause)


func place_figure() -> void:
	if not bounds.has_area() or size.x <= 0.0 or size.y <= 0.0:
		return
	var factor := minf(size.x * 0.86 / bounds.size.x, size.y * 1.12 / bounds.size.y)
	figure.scale = Vector2.ONE * factor
	var anchor := size * Vector2(0.55, 0.54)
	figure.position = (anchor - bounds.get_center() * factor).round()
