extends Control

const VIOLET := Color("#CA9AEF")
const TITLE_FONT = preload("res://resources/seal_title_font.tres")
const REWARD_ART = preload("res://art/ui/seal/reward-card.png")

var accent := VIOLET
var button: Button
var input_settings: Node
var primary := false
var compact := false
var divider := false
var glow := 0.0
var pulse := 0.0
var press_amount := 0.0
var panel_style: StyleBox
var icon: Texture2D
var expand_selected := false
var use_card_art := false
var card_lift := 0.0


static func dress(target: Button, tint: Color = VIOLET, highlighted := false, bevel := false, badge: Texture2D = null, grow := false) -> Control:
	var empty := StyleBoxEmpty.new()
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		empty.set_content_margin(side, 8.0)
	for state in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		target.add_theme_stylebox_override(state, empty)
	target.add_theme_color_override("font_color", Color("#EDE1F6"))
	target.add_theme_color_override("font_hover_color", Color.WHITE)
	target.add_theme_color_override("font_focus_color", Color("#EDE1F6"))
	target.add_theme_color_override("font_pressed_color", Color.WHITE)
	target.add_theme_color_override("font_disabled_color", Color("#9686A8"))
	var frame := new()
	frame.button = target
	frame.input_settings = target.get_node("/root/GameSettings")
	frame.accent = tint
	frame.primary = highlighted
	frame.compact = bevel
	frame.icon = badge
	frame.expand_selected = grow
	frame.show_behind_parent = true
	frame.attach(target)
	target.button_up.connect(frame.flash)
	target.mouse_entered.connect(frame.focus_from_pointer)
	target.gui_input.connect(frame.focus_on_motion)
	return frame


static func dress_reward(target: Button, tint: Color, highlighted: bool) -> void:
	var frame := dress(target, tint, highlighted)
	frame.use_card_art = true


func focus_from_pointer() -> void:
	if input_settings.ui_uses_pointer and not button.disabled and not button.has_focus() and button.focus_mode != Control.FOCUS_NONE:
		button.grab_focus()


func focus_on_motion(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		focus_from_pointer()


static func progress(bar: ProgressBar, tint: Color = VIOLET) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#110C22", 0.84)
	track.border_color = Color(tint, 0.42)
	track.set_border_width_all(1)
	track.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", track)

	var fill := StyleBoxFlat.new()
	fill.bg_color = tint.darkened(0.12)
	fill.border_width_top = 1
	fill.border_color = tint.lightened(0.52)
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill)


static func ornament(parent: Control) -> void:
	var line := new()
	line.divider = true
	line.custom_minimum_size.y = 21.0
	line.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(line)
	line.resized.connect(line.queue_redraw)
	line.set_process(false)


static func dialog(target: PanelContainer, tint: Color = VIOLET) -> void:
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("#120E20", 0.98)
	surface.border_color = Color(tint, 0.14)
	surface.set_border_width_all(1)
	surface.set_corner_radius_all(9)
	surface.content_margin_left = 22.0
	surface.content_margin_right = 22.0
	surface.content_margin_top = 18.0
	surface.content_margin_bottom = 18.0
	surface.shadow_size = 9
	surface.shadow_color = Color(tint.darkened(0.70), 0.34)
	target.add_theme_stylebox_override("panel", surface)
	border(target, tint)


static func border(target: Control, tint: Color = VIOLET) -> void:
	var frame := new()
	frame.accent = tint
	if target is PanelContainer:
		frame.panel_style = target.get_theme_stylebox("panel")
	frame.attach(target)
	frame.set_process(false)


func attach(target: Control) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	target.add_child(self)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	resized.connect(queue_redraw)


func flash() -> void:
	if input_settings.ui_highlighted(button):
		pulse = 1.0
	queue_redraw()


func _process(delta: float) -> void:
	var engaged: bool = input_settings.ui_highlighted(button)
	var next := move_toward(glow, 1.0, delta * 14.0) if engaged else 0.0
	var next_pulse := move_toward(pulse, 0.0, delta * 2.7) if engaged else 0.0
	var next_press := move_toward(press_amount, float(engaged and button.is_pressed() and not expand_selected), delta * 12.0)
	if expand_selected:
		var active := button.button_pressed
		var goal := 1.045 if active else 1.0
		button.pivot_offset = button.size * 0.5
		button.scale = Vector2.ONE * move_toward(button.scale.x, goal, delta * 0.46)
		button.z_index = 2 if active else 0
	if use_card_art:
		card_lift = move_toward(card_lift, float(engaged), delta * 7.0)
		button.pivot_offset = button.size * Vector2(0.5, 0.82)
		button.scale = Vector2.ONE * (1.0 + 0.065 * card_lift)
		button.z_index = 3 if engaged else 0
		button.modulate = Color.WHITE.lerp(Color("#D9D2E4"), 1.0 - card_lift)
	if next != glow or next_pulse != pulse or next_press != press_amount:
		glow = next
		pulse = next_pulse
		press_amount = next_press
		queue_redraw()


func _draw() -> void:
	if size.x < 20.0 or size.y < 14.0:
		return
	if divider:
		draw_divider()
		return
	if use_card_art:
		draw_reward_art()
		return

	var inset := 4.0 + press_amount * 3.0
	var bounds := Rect2(Vector2.ONE * inset, size - Vector2.ONE * inset * 2.0)
	if panel_style != null:
		bounds = bounds.grow_individual(
			panel_style.get_margin(SIDE_LEFT) - 2.0, panel_style.get_margin(SIDE_TOP) - 2.0,
			panel_style.get_margin(SIDE_RIGHT) - 2.0, panel_style.get_margin(SIDE_BOTTOM) - 2.0)
	var cut := minf(17.0 if compact else 9.0, minf(bounds.size.x, bounds.size.y) * 0.45)
	var x := bounds.position.x
	var y := bounds.position.y
	var right := bounds.end.x
	var bottom := bounds.end.y
	var middle := bounds.get_center()
	var corners := PackedVector2Array([
		Vector2(x + cut, y), Vector2(right - cut, y), Vector2(right, y + cut), Vector2(right, bottom - cut),
		Vector2(right - cut, bottom), Vector2(x + cut, bottom), Vector2(x, bottom - cut), Vector2(x, y + cut),
	])
	if button != null:
		var light := glow * 0.65 + pulse * 0.24
		var upper := Color("#221631").lerp(accent.darkened(0.53), light * 0.66)
		var lower := Color("#100D20").lerp(accent.darkened(0.64), light * 0.32)
		var gradient := PackedColorArray()
		for corner in corners:
			gradient.append(upper.lerp(lower, (corner.y - y) / bounds.size.y))
		draw_polygon(corners, gradient)

	var outline := corners.duplicate()
	outline.append(corners[0])
	var lit := glow + pulse * 0.65
	if lit > 0.01:
		draw_polyline(outline, Color(accent, 0.17 * lit), 14.0, true)
		draw_polyline(outline, Color(accent, 0.42 * lit), 5.2, true)
	if pulse > 0.0:
		var echo := PackedVector2Array()
		for point in outline:
			echo.append(middle + (point - middle) * Vector2(1.0 + 0.09 * (1.0 - pulse), 1.0 + 0.23 * (1.0 - pulse)))
		draw_polyline(echo, Color(accent, pulse * 0.40), 1.2, true)
	var engraving := Color(accent.lerp(Color.WHITE, glow * 0.5), 0.50 + glow * 0.44)
	draw_polyline(outline, Color(accent.lerp(Color.WHITE, glow * 0.68), 0.62 + glow * 0.38), 1.25, true)
	var inner := PackedVector2Array()
	for corner in outline:
		inner.append(middle + (corner - middle) * Vector2(1.0 - 7.0 / bounds.size.x, 1.0 - 7.0 / bounds.size.y))
	draw_polyline(inner, Color(engraving, engraving.a * 0.5), 0.85, true)
	draw_corners(bounds, cut, engraving)

	var mark := 4.0 + glow * 2.0
	if compact and size.x > 225.0:
		for side in [-1.0, 1.0]:
			var terminal := middle + Vector2(side * (bounds.size.x * 0.5 - 1.0), 0)
			draw_jewel(terminal, mark + 4.0, mark * 0.74, engraving)
			if lit > 0.25:
				draw_star(terminal, mark * (1.30 + lit * 0.7), engraving)
	if not compact or primary:
		for terminal in [Vector2(middle.x, y), Vector2(middle.x, bottom)]:
			draw_jewel(terminal, mark, mark * 0.85, engraving)
			if lit > 0.25:
				draw_star(terminal, mark * (1.2 + lit * 0.55), engraving)
	if icon != null:
		var icon_size := 26.0 if size.x < 230.0 else 31.0
		var icon_x := 27.0 if size.x < 230.0 else 43.0
		var box := Rect2(Vector2(icon_x, size.y * 0.5) - Vector2.ONE * icon_size * 0.5, Vector2.ONE * icon_size)
		draw_texture_rect(icon, box, false, Color(1.0, 1.0, 1.0, 0.43 if button.disabled else 0.91 + glow * 0.09))


func draw_reward_art() -> void:
	var tint := accent.lerp(Color.WHITE, 0.12 + glow * 0.52)
	var bounds := Rect2(Vector2(-5, -6), size + Vector2(10, 12))
	draw_texture_rect(REWARD_ART, bounds, false, tint)
	var strength := minf(1.0, glow + pulse * 0.32)
	if strength <= 0.01:
		return
	var inset := 10.0
	var right := size.x - inset
	var bottom := size.y - inset
	var rim := PackedVector2Array([
		Vector2(22, inset), Vector2(size.x - 22, inset), Vector2(right, 22), Vector2(right, bottom - 12),
		Vector2(size.x - 22, bottom), Vector2(22, bottom), Vector2(inset, bottom - 12), Vector2(inset, 22), Vector2(22, inset),
	])
	draw_colored_polygon(rim, Color(accent, strength * 0.09))
	draw_polyline(rim, Color(accent, strength * 0.24), 15.0, true)
	draw_polyline(rim, Color(accent, strength * 0.62), 6.0, true)
	draw_polyline(rim, Color(tint.lerp(Color.WHITE, 0.68), strength * 0.96), 2.0, true)
	for y in [inset, bottom]:
		draw_star(Vector2(size.x * 0.5, y), 5.0 + strength * 7.0, Color(tint, strength))


func draw_corners(bounds: Rect2, cut: float, color: Color) -> void:
	for horizontal in [-1.0, 1.0]:
		for vertical in [-1.0, 1.0]:
			var tip := bounds.get_center() + bounds.size * 0.5 * Vector2(horizontal, vertical)
			var short_side := minf(cut + 13.0, bounds.size.y * 0.5)
			draw_polyline(PackedVector2Array([
				tip + Vector2(-horizontal * (cut + 13.0), 0),
				tip + Vector2(-horizontal * (cut + 6.0), -vertical * 4.0),
				tip + Vector2(-horizontal * (cut - 0.5), -vertical * 4.0),
				tip + Vector2(-horizontal * 4.0, -vertical * (cut - 0.5)),
				tip + Vector2(-horizontal * 4.0, -vertical * maxf(cut - 0.5, short_side - 6.0)),
				tip + Vector2(0, -vertical * short_side),
			]), color, 1.0, true)


func draw_divider() -> void:
	var middle := size * 0.5
	for side in [-1.0, 1.0]:
		for segment in range(12):
			var start := lerpf(12.0, middle.x, segment / 12.0)
			var end := lerpf(12.0, middle.x, (segment + 1.0) / 12.0)
			draw_line(middle + Vector2(side * start, 0), middle + Vector2(side * end, 0),
				Color(accent, lerpf(0.74, 0.02, segment / 11.0)), 1.3, true)
		draw_polyline(PackedVector2Array([middle + Vector2(side * 29.0, 0), middle + Vector2(side * 15.0, 5.0),
			middle + Vector2(side * 6.0, 0)]), Color(accent, 0.64), 1.2, true)
	draw_jewel(middle, 6.0, 9.5, Color(accent.lerp(Color.WHITE, 0.52), 0.92))


func draw_jewel(at: Vector2, radius_x: float, radius_y: float, color: Color) -> void:
	var shape := PackedVector2Array([
		at + Vector2(0, -radius_y), at + Vector2(radius_x, 0),
		at + Vector2(0, radius_y), at - Vector2(radius_x, 0),
	])
	draw_colored_polygon(shape, Color(color, color.a * 0.42))
	shape.append(shape[0])
	draw_polyline(shape, color, 1.0, true)


func draw_star(at: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(8):
		var direction := Vector2.from_angle(index * PI / 4.0)
		points.append(at + direction * radius * (1.0 if index % 2 == 0 else 0.20))
	draw_colored_polygon(points, Color(color.lerp(Color.WHITE, 0.59), color.a))
