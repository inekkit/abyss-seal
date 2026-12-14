extends RefCounted

const FORGE = preload("res://art/bosses/forge-effects-v2.png")
const ECLIPSE = preload("res://art/bosses/eclipse-effects-v2.png")
const Slice = preload("res://scripts/ui/seal_icons.gd")


static func high_detail(host: Node) -> bool:
	var settings := host.get_node_or_null("/root/GameSettings")
	return settings == null or (settings.values["screen_flashes"] and settings.hit_effect_strength() >= 0.5)


static func stamp(host: Node2D, eclipse: bool, slot: int, point: Vector2, size: float,
		angle: float, alpha: float, flipped := false) -> void:
	if alpha <= 0.005 or size <= 0.0:
		return
	var atlas := Slice.slice(ECLIPSE if eclipse else FORGE, "boss/%d/%d" % [int(eclipse), slot], slot)
	var extent := atlas.get_size() * (size / maxf(atlas.get_width(), atlas.get_height()))
	host.draw_set_transform(point, angle, Vector2(-1.0 if flipped else 1.0, 1.0))
	host.draw_texture_rect(atlas, Rect2(-extent * 0.5, extent), false, Color(1, 1, 1, alpha))
	host.draw_set_transform(Vector2.ZERO)


static func textile(host: Node2D, half_width: float, half_height: float, progress: float,
		alpha: float, strands: int) -> void:
	var left := -half_width
	var right := lerpf(left, half_width, progress)
	if right <= left:
		return
	for index in range(strands):
		var across := (float(index) / maxi(1, strands - 1) - 0.5) * 1.62
		var points := PackedVector2Array()
		for i in range(13):
			var x := lerpf(left, right, i / 12.0)
			var y := across * half_height + sin(x * 0.025 + index * 1.51) * half_height * 0.14
			points.append(Vector2(x, y))
		host.draw_polyline(points, Color("#6328BE", alpha * 0.58), 7.0 if index % 2 == 0 else 4.0, true)
		host.draw_polyline(points, Color("#E5C4FF", alpha * 0.88), 2.1 if index % 2 == 0 else 1.05, true)


static func lane(host: Node2D, eclipse: bool, length: float, radius: float, progress: float,
		alpha: float, special: bool, detail: bool, variant: int) -> void:
	var half := length * 0.5
	var glyphs := clampi(ceili(length / (117.0 if detail else 156.0)), 2, 10)
	var stride := length / glyphs
	var cell := minf(radius * 1.88, stride * 1.18)
	if eclipse:
		textile(host, half, radius, progress, alpha, 7 if special and detail else 4)
		for index in range(glyphs):
			var ratio := (index + 0.5) / glyphs
			if ratio > progress:
				break
			var x := lerpf(-half, half, ratio)
			var side := 1.0 if index % 2 == 0 else -1.0
			stamp(host, true, 1, Vector2(x, side * radius * 0.45), cell * 0.84, side * 0.30, alpha * 0.82)
			stamp(host, true, 8 if special else (12 if variant == 0 else 4), Vector2(x, 0), cell * 1.14, side * 0.22, alpha * 0.91)
			if detail and special:
				host.draw_line(Vector2(x - 18, -radius * 0.65), Vector2(x + 25, radius * 0.71), Color("#DEAAFF", alpha * 0.58), 1.4, true)
		stamp(host, true, 2, Vector2(-half + cell * 0.44, 0), cell, 0.0, alpha)
		if progress > 0.88:
			stamp(host, true, 3, Vector2(half - cell * 0.44, 0), cell, 0.0, alpha)
	else:
		for index in range(glyphs):
			var ratio := (index + 0.5) / glyphs
			if ratio > progress:
				break
			var point := Vector2(lerpf(-half, half, ratio), sin(index * 2.3) * radius * 0.28)
			stamp(host, false, 12 if index % 2 == 0 else 5, point, cell * 1.08, sin(index * 1.9) * 0.26, alpha)
			if detail:
				stamp(host, false, 13, point + Vector2(0, sin(index * 2.3) * 10), cell * 0.50, index, alpha * 0.63)
		stamp(host, false, 14, Vector2(-half + cell * 0.43, 0), cell, 0, alpha)
		if progress > 0.88:
			stamp(host, false, 15, Vector2(half - cell * 0.43, 0), cell, 0, alpha)


static func burst(host: Node2D, eclipse: bool, radius: float, phase: float,
		alpha: float, detail: bool, variant: int, special: bool) -> void:
	var scale := lerpf(0.48, 1.0, sqrt(phase))
	var center_slot := (15 if special or variant == 1 else (9 if variant == 0 else 6)) if eclipse else (4 if variant == 1 else 3)
	stamp(host, eclipse, 7 if eclipse else 8, Vector2.ZERO, radius * 1.56, 0, alpha * 0.64)
	stamp(host, eclipse, center_slot, Vector2.ZERO, radius * 1.76 * scale, phase * 0.32, alpha)
	for index in range(9 if detail else 4):
		var spin := (1.9 if eclipse else 2.398) * index + variant * 0.73
		var direction := Vector2.from_angle(spin + phase * 0.19)
		var spill := radius * lerpf(0.24, 0.80 + index % 3 * 0.09, sqrt(phase))
		stamp(host, eclipse, 10 if eclipse else (6 if index % 3 == 0 else 13), direction * spill,
			radius * (0.23 + 0.045 * (index % 3)), spin + phase, alpha * (1.0 - phase * 0.6))


static func ring(host: Node2D, eclipse: bool, inner: float, outer: float, phase: float,
		alpha: float, detail: bool, special: bool) -> void:
	var width := outer - inner
	var front := lerpf(inner, outer, sqrt(phase))
	var size := clampf(width * 0.84, 34.0, 92.0)
	var segments := clampi(roundi(TAU * front / (74.0 if detail else 133.0)), 6, 34 if detail else 20)
	for i in range(segments):
		var angle := i * TAU / segments + phase * (0.17 if eclipse else -0.05)
		var direction := Vector2.from_angle(angle)
		var slot := (1 if i % 3 == 0 else (5 if special else 11)) if eclipse else (7 if i % 2 == 0 else 5)
		stamp(host, eclipse, slot, direction * front, size, angle + PI / 2.0, alpha * (0.93 if i % 3 == 0 else 0.67))
		if detail and i % 3 == 0:
			stamp(host, eclipse, 10 if eclipse else 13, direction * minf(outer, front + size * 0.29), size * 0.63, angle, alpha * 0.76)

