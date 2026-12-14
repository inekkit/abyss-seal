extends RefCounted

const MATERIALS = preload("res://art/bosses/forge-materials.png")
const MOTION = preload("res://art/bosses/forge-motion.png")
const Indices = preload("res://scripts/ui/seal_icons.gd")
const Common = preload("res://scripts/enemies/boss_attack_art.gd")
const Heat = preload("res://resources/forge-heat.gdshader")
const NAMES := ["Пепельный обстрел", "Кузнечный удар", "Магматический разлом", "Волна жара", "Извержение кузницы", "Поток пламени"]
const SPARK_COLOR := Color("#FFCB83")
static var cropped: Dictionary[int, AtlasTexture] = {}
static var air_material: ShaderMaterial


static func attack_name(kind: int) -> String:
	return NAMES[clampi(kind, 0, NAMES.size() - 1)]


static func frame(motion: bool, slot: int) -> AtlasTexture:
	if motion and (slot == 9 or slot == 10 or slot == 11):
		# Keep the blackstone nozzle on the first piece only.
		if not cropped.has(slot):
			var tile := MOTION.get_size() / 4.0
			var region := AtlasTexture.new()
			region.atlas = MOTION
			region.region = Rect2(Vector2((slot % 4) * tile.x + tile.x * 0.19, tile.y * 2 + 10.0),
				Vector2(tile.x * 0.81 - 2.0, tile.y - 20.0))
			region.filter_clip = true
			cropped[slot] = region
		return cropped[slot]
	return Indices.slice(MOTION if motion else MATERIALS, "forge/%s/%d" % [motion, slot], slot)


static func stamp(host: Node2D, motion: bool, slot: int, point: Vector2, size: float,
		angle: float, alpha: float) -> void:
	if alpha < 0.01:
		return
	var tex := frame(motion, slot)
	var natural := tex.get_size()
	var extent := natural * (size / maxf(natural.x, natural.y))
	host.draw_set_transform(point, angle)
	host.draw_texture_rect(tex, Rect2(-extent * 0.5, extent), false, Color(1, 1, 1, alpha))
	host.draw_set_transform(Vector2.ZERO)


static func impact(host: Node2D, radius: float, phase: float, detail: bool, eruption: bool) -> void:
	var fade := 1.0 - smoothstep(0.36, 1.0, phase)
	var core := radius * (1.67 if eruption else 1.57)
	stamp(host, false, 3, Vector2.ZERO, radius * 1.74, 0.0, (1.0 - smoothstep(0.61, 1.0, phase)) * 0.63)
	stamp(host, false, 0, Vector2.ZERO, radius * 1.72, 0.0, fade * 0.78)
	# Both rows are anchored at the ground rather than centered on the height of the plume.
	var first := 5 if eruption else 13
	var stage := 0 if phase < 0.19 else (1 if phase < 0.44 else 2)
	var lift := core * (0.29 if eruption else 0.19)
	stamp(host, true, first + stage, Vector2(0, -lift), core, 0.0, fade * (1.0 if detail else 0.79))
	if eruption and detail:
		stamp(host, false, 2, Vector2(0, -lift * 1.12), core * 0.84, 0.0, fade * 0.38)
	if phase < 0.24 and detail:
		host.draw_circle(Vector2.ZERO, radius * 0.56, Color(SPARK_COLOR, 0.18 * (1.0 - phase / 0.24)))
	for index in range(8 if detail else 3):
		var angle := index * 2.399 + radius * 0.17
		var length := radius * (0.18 + (index % 4) * 0.17) * sqrt(phase)
		var point := Vector2.from_angle(angle) * length - Vector2(0, sin(phase * PI) * (14.0 + index * 3.5))
		stamp(host, false, 13 if index % 3 == 0 else 12, point, 19.0 + index % 3 * 5.0, angle + phase * 4.0, fade)
	if detail:
		stamp(host, false, 11, Vector2(radius * phase * 0.28, -radius * (0.31 + phase * 0.65)),
			core * 0.55, phase * 0.22, sin(phase * PI) * 0.37)


static func lane(host: Node2D, length: float, radius: float, progress: float, alpha: float, age: float,
		jet: bool, detail: bool, active: bool) -> void:
	var start := -length * 0.5
	var front := start + length * progress
	var count := maxi(1, ceili(length / (96.0 if jet else 105.0)))
	var step := length / count
	for index in range(count):
		var left := start + index * step
		if left >= front:
			break
		var center := Vector2(left + step * 0.5, sin(index * 2.72) * 2.5)
		var reveal := clampf((front - left) / (step * 0.78), 0.0, 1.0)
		var illuminated := 1.0 - smoothstep(step * 0.3, step * 2.2, front - center.x)
		var slot := 4 + index % 4
		if jet and active:
			slot = 8 if index == 0 else (11 if index == count - 1 else 9 + (index + int(age * 18.0)) % 2)
		var shade := (0.36 + illuminated * 0.64) if active else 0.86
		if jet and active and index != 0:
			# Join alternating flame tails over the glowing bed instead of repeating the nozzle.
			var flame_scale := step * (1.28 + 0.20 * illuminated)
			stamp(host, false, 10, center + Vector2(-step * 0.10, 0.0), flame_scale * 1.22, 0.0, alpha * reveal * shade * 0.63)
			stamp(host, true, slot, center, flame_scale, 0.0, alpha * reveal * shade)
		else:
			stamp(host, jet and active, slot, center, step * 1.22, 0.0, alpha * reveal * shade)
		if detail and active and illuminated > 0.36 and index % 2 == 0:
			stamp(host, false, 12, center + Vector2(0.0, sin(age * 17.0 + index) * radius * 0.36),
				29.0, age * 3.0, alpha * illuminated * 0.68)
	if active and age < length / 930.0:
		if jet:
			stamp(host, false, 10, Vector2(front - radius * 0.85, 0.0), radius * 2.97, 0.0, alpha * 0.94)
			if detail:
				for side in [-1.0, 1.0]:
					var y: float = side * radius * (0.43 + sin(age * 24.0 + side) * 0.09)
					stamp(host, false, 12, Vector2(front - radius * 0.34, y), radius * 0.91, side * 0.31, alpha * 0.74)
		else:
			stamp(host, false, 1, Vector2(front - 9.0, -radius * 0.16), radius * 1.56, 0.0, alpha * 0.79)


static func wave(host: Node2D, front: float, outer: float, age: float, alpha: float, detail: bool) -> void:
	var count := clampi(roundi(TAU * front / (72.0 if detail else 104.0)), 8, 29 if detail else 20)
	var segment := TAU * front / count
	for index in range(count):
		var angle := index * TAU / count
		var direction := Vector2.from_angle(angle)
		var flicker := sin(age * 22.0 + index * 1.87)
		var point := direction * minf(outer, front + flicker * 5.0)
		var slot := (int(age * 19.0) + (index % 4)) % 4
		stamp(host, true, slot, point, segment * 1.34, angle + PI * 0.5, alpha * (0.93 + flicker * 0.07))
		if detail and index % 4 == 0:
			stamp(host, false, 12, point - direction * (12.0 + flicker * 5.0), 29.0, angle, alpha * 0.5)


static func projectile(host: Node2D, head: Vector2, backwards: Vector2, flight: float, age: float, variant: int, detail: bool) -> void:
	var angle := backwards.angle() + PI
	for index in range(4 if detail else 2, 0, -1):
		var distance := (index * 23.0 + 9.0) * minf(1.0, flight * 4.0)
		stamp(host, false, 10, head + backwards * distance, 95.0 - index * 12.0, angle, 0.97 - index * 0.17)
	for index in range(5 if detail else 2):
		var point := head + backwards * (12.0 + index * 14.0) + backwards.orthogonal() * sin(age * 25 + index * 2.4) * 17.0
		stamp(host, false, 12, point, 14.0 + index % 3 * 3.0, angle, flight * 0.78)
	stamp(host, false, 8 + variant, head, 54.0 + 21.0 * flight, angle + age * (4.7 if variant == 0 else -5.8), 1.0)


static func create_air_distortion(host: Node2D, circular: bool) -> Node2D:
	if air_material == null:
		air_material = ShaderMaterial.new()
		air_material.shader = Heat
		air_material.set_shader_parameter(&"air_only", true)
	var layer := Node2D.new()
	layer.material = air_material
	layer.show_behind_parent = true
	layer.draw.connect(func() -> void:
		var elapsed: float = host.age - host.warning
		var distance: float = host.front_offset(elapsed)
		var strength := smoothstep(0.0, 0.12, elapsed) * (1.0 - smoothstep(0.70, 1.0, elapsed / host.travel_time))
		if circular:
			for index in range(6):
				var angle := index * TAU / 6.0 + elapsed * 0.30
				layer.draw_set_transform(Vector2.from_angle(angle) * (distance + 12.0), angle + PI * 0.5)
				layer.draw_rect(Rect2(-33.0, -11.0, 66.0, 22.0), Color(1, 1, 1, strength * 0.38))
			layer.draw_set_transform(Vector2.ZERO)
		else:
			var width: float = host.radius * 1.72
			layer.draw_rect(Rect2(distance - 23.0, -width * 0.5, 46.0, width), Color(1, 1, 1, strength * 0.45))
	)
	host.add_child(layer)
	layer.hide()
	return layer


static func create_overheat(host: Node2D, height: float) -> Node2D:
	var overlay := Node2D.new()
	var shimmer := Sprite2D.new()
	shimmer.texture = frame(false, 15)
	shimmer.position.y = -height * 0.48
	shimmer.scale = Vector2.ONE * (height * 0.72 / shimmer.texture.get_width())
	if Common.high_detail(host):
		var material := ShaderMaterial.new()
		material.shader = Heat
		shimmer.material = material
	overlay.add_child(shimmer)
	overlay.draw.connect(func() -> void:
		var heat: float = host.forge_heat
		shimmer.modulate.a = heat * 0.46
		if not Common.high_detail(host):
			return
		var elapsed: float = 6.65 - host.phase_left
		for index in range(5):
			var cycle := fposmod(elapsed * 0.8 + index * 0.27, 1.0)
			var point := Vector2(cos(index * 2.43 + elapsed) * 62.0, -16.0 - cycle * height * 0.88)
			stamp(overlay, false, 12 if index % 2 == 0 else 11, point, 13.0 + cycle * 22.0, index, heat * sin(PI * cycle) * 0.56)
	)
	host.add_child(overlay)
	overlay.visible = false
	return overlay
