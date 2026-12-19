extends RefCounted

const DEFAULT_CENTER := Vector2(0.0, -25.0)

# Попадания рассчитываются в плоскости арены. Высота спрайта влияет только на отображение траектории.
var muzzle_offset: Vector2
var target_offset: Vector2
var target_distance: float

static var frame_bounds: Dictionary[int, Rect2] = {}


func _init(caster: Node2D, target: Node2D = null) -> void:
	muzzle_offset = body_center(caster) - caster.global_position
	target_offset = DEFAULT_CENTER
	target_distance = 125.0
	if is_instance_valid(target) and not target.is_queued_for_deletion():
		target_offset = body_center(target) - target.global_position
		target_distance = maxf(1.0, caster.global_position.distance_to(target.global_position))


func offset_at(distance: float) -> Vector2:
	return muzzle_offset.lerp(target_offset, clampf(distance / target_distance, 0.0, 1.0))


static func spiral_direction(heading: Vector2, total_curve: float, time_fraction: float) -> Vector2:
	return heading.rotated(total_curve * time_fraction)


static func body_under_cursor(cursor: Vector2, enemies: Array[Node]) -> Node2D:
	var nearest: Node2D
	var best := 25.0 * 25.0
	for enemy: Node2D in enemies:
		if enemy.is_queued_for_deletion() or enemy.global_position.distance_squared_to(cursor) > 180.0 * 180.0:
			continue
		var distance := body_center(enemy).distance_squared_to(cursor)
		if distance < best:
			nearest = enemy
			best = distance
	return nearest


static func body_center(actor: Node2D) -> Vector2:
	var sprite := actor.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null:
		sprite = actor.get_node_or_null("Animation") as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		return actor.global_position + DEFAULT_CENTER
	if sprite.frame >= sprite.sprite_frames.get_frame_count(sprite.animation):
		return actor.global_position + DEFAULT_CENTER
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null:
		return actor.global_position + DEFAULT_CENTER
	var id := texture.get_instance_id()
	if not frame_bounds.has(id):
		var image := texture.get_image()
		if texture is AtlasTexture:
			var atlas := texture as AtlasTexture
			image = atlas.atlas.get_image().get_region(Rect2i(atlas.region))
		frame_bounds[id] = Rect2(image.get_used_rect()) if image != null else Rect2()
	var bounds := frame_bounds[id]
	if not bounds.has_area():
		return actor.global_position + DEFAULT_CENTER
	var point := bounds.get_center()
	if sprite.centered:
		point -= texture.get_size() * 0.5
	point += sprite.offset
	if sprite.flip_h:
		point.x = -point.x
	if sprite.flip_v:
		point.y = -point.y
	return sprite.to_global(point)
