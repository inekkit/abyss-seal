extends Control

const VIOLET := Color("#CA9AEF")
const TITLE_FONT = preload("res://resources/seal_title_font.tres")

const INK := Color("#090918")
const GOLD := Color("#FFD78A")

var accent := VIOLET
var button: Button
var input_settings: Node
var primary := false
var compact := false
var divider := false
var was_disabled := false
var was_selected := false
var hud := false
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
		empty.set_content_margin(side, 14.0 if target.icon and side in [SIDE_LEFT, SIDE_RIGHT] else 8.0)
	for state in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		target.add_theme_stylebox_override(state, empty)
	target.add_theme_color_override("font_color", Color("#EDE1F6"))
	target.add_theme_color_override("font_hover_color", Color.WHITE)
	target.add_theme_color_override("font_focus_color", Color("#EDE1F6"))
	target.add_theme_color_override("font_pressed_color", Color.WHITE)
	target.add_theme_color_override("font_disabled_color", Color("#9686A8"))
	var frame := new()
	frame.texture_filter = TEXTURE_FILTER_NEAREST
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
	track.border_width_bottom = 2
	bar.add_theme_stylebox_override("background", track)

	var fill := StyleBoxFlat.new()
	fill.bg_color = tint.darkened(0.12)
	fill.border_width_top = 1
	fill.border_color = tint.lightened(0.52)
	bar.add_theme_stylebox_override("fill", fill)


static func ornament(parent: Control) -> void:
	var line := new()
	line.divider = true
	line.custom_minimum_size.y = 21.0
	line.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(line)
	line.resized.connect(line.queue_redraw)


static func dialog(target: PanelContainer, tint: Color = VIOLET) -> void:
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("#161328", 0.98)
	surface.border_color = Color(tint, 0.14)
	surface.set_border_width_all(1)
	surface.content_margin_left = 22.0
	surface.content_margin_right = 22.0
	surface.content_margin_top = 18.0
	surface.content_margin_bottom = 18.0
	target.add_theme_stylebox_override("panel", surface)
	border(target, tint)


static func border(target: Control, tint: Color = VIOLET, minimal := false) -> void:
	var frame := new()
	frame.accent = tint
	frame.hud = minimal
	if target is PanelContainer:
		frame.panel_style = target.get_theme_stylebox("panel")
	frame.attach(target)


func _ready() -> void:
	# Контейнер может создать декоративную рамку до входа в дерево сцены.
	set_process(button != null)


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
	var selected := button.toggle_mode and button.button_pressed
	if button.disabled != was_disabled or selected != was_selected:
		was_selected = selected
		was_disabled = button.disabled
		queue_redraw()
	var next := move_toward(glow, 1.0, delta * 14.0) if engaged else 0.0
	var next_pulse := move_toward(pulse, 0.0, delta * 2.7) if engaged else 0.0
	var next_press := move_toward(press_amount, float(engaged and button.is_pressed() and not button.toggle_mode), delta * 12.0)
	if expand_selected:
		var active := button.button_pressed
		var goal := 1.045 if active else 1.0
		button.pivot_offset = button.size * 0.5
		button.scale = Vector2.ONE * move_toward(button.scale.x, goal, delta * 0.46)
		button.z_index = 2 if active else 0
	if use_card_art:
		card_lift = move_toward(card_lift, float(engaged), delta * 7.0)
		button.pivot_offset = button.size * Vector2(0.5, 0.60)
		button.scale = Vector2.ONE * (1.0 + 0.065 * card_lift)
		button.z_index = 3 if engaged else 0
		button.modulate = Color.WHITE.lerp(Color("#D9D2E4"), 1.0 - card_lift)
	if next != glow or next_pulse != pulse or next_press != press_amount:
		glow = next
		pulse = next_pulse
		press_amount = next_press
		queue_redraw()


# Декоративные рамки рисуются ступенями по два пикселя.
func _draw() -> void:
	if size.x < 14 or size.y < 12:
		return
	if divider:
		var mid := (size * 0.5).floor()
		for sign_x in [-1, 1]:
			var length := floorf(mid.x * 0.86)
			draw_rect(Rect2(mid.x + sign_x * 14, mid.y - 1, sign_x * length, 2).abs(), Color("#695680"))
			for i in range(3):
				var at := mid + Vector2(sign_x * (16 + 7 * i), 0)
				draw_rect(Rect2(at - Vector2(2, 3-i), Vector2(4, 6-2*i)), accent.darkened(i * 0.19))
		gem(mid, GOLD, 4)
		return

	var box := Rect2(Vector2.ZERO, size.round())
	if button == null:
		if panel_style:
			box = box.grow_individual(panel_style.get_margin(SIDE_LEFT), panel_style.get_margin(SIDE_TOP),
				panel_style.get_margin(SIDE_RIGHT), panel_style.get_margin(SIDE_BOTTOM))
		draw_trim(box, accent)
		return

	var selected := button.toggle_mode and button.button_pressed
	var tint := accent if not primary or use_card_art else GOLD
	if button.disabled:
		tint = Color("#79718D")
	var intensity := maxf(glow, 0.76 if selected else 0.0)
	var edge := tint.darkened(0.31).lerp(tint.lightened(0.24), intensity)
	if use_card_art:
		edge = edge.lerp(Color.WHITE, glow * 0.68)
	var base := Color("#19182F").lerp(tint, 0.10 if primary else 0.035)
	base = base.lerp(tint.darkened(0.54), intensity * (0.53 if use_card_art else 0.78))
	base = base.darkened(press_amount * 0.32).lightened(pulse * 0.13)
	var shift := roundf(press_amount * 2)
	box = box.grow(-1)
	plate(Rect2(box.position + Vector2(0, 2), box.size), INK)
	box.position.y += shift
	if use_card_art and intensity > 0.0:
		plate(box.grow(6), Color(tint, 0.25 * intensity))
	if intensity > 0.0:
		plate(box.grow(3), Color(tint, 0.33 * intensity))
	plate(box, INK)
	plate(box.grow(-2), edge)
	plate(box.grow(-4), tint.darkened(0.74))
	plate(box.grow(-6), base)
	var inner := box.grow(-6)
	var card := expand_selected or use_card_art
	var top := inner.position
	var wide := inner.size.x
	draw_rect(Rect2(top + Vector2(4, 0), Vector2(wide - 8, 2)), Color(tint, 0.32 + intensity * 0.24))
	draw_rect(Rect2(top + Vector2(2, 2), Vector2(wide - 4, floorf(inner.size.y * (0.18 if card else 0.39)))), Color(tint, 0.064))
	draw_rect(Rect2(top.x + 4, inner.end.y - 3, wide - 8, 3), Color(INK, 0.44))
	if card:
		for i in range(4):
			draw_rect(Rect2(top.x + 4, top.y + 3 + i * 8, wide - 8, 8), Color(tint, (4 - i) * 0.037))
		for y in [box.position.y + 4, box.end.y - 4]:
			gem(Vector2(floorf(size.x / 2), y), edge, 4 if selected or primary else 3)
	elif compact and size.x > 76:
		var cy := floorf(box.get_center().y)
		for x in [box.position.x + 4, box.end.x - 4]:
			gem(Vector2(x, cy), edge, 3 if intensity > 0.25 else 2)
		if intensity > 0.15 and size.x > 220 and button.icon_alignment != HORIZONTAL_ALIGNMENT_RIGHT:
			for i in range(3):
				draw_rect(Rect2(box.end.x - 17 - i*2, cy - 1 - i*2, 2, 2+i*4), Color(GOLD, intensity))

	if icon:
		var side := 24 if size.x < 230 else 28
		var center := Vector2(25 if size.x < 230 else 35, floorf(box.get_center().y))
		draw_texture_rect(icon, Rect2(center - Vector2.ONE * side * 0.5, Vector2.ONE * side), false,
			Color(1, 1, 1, 0.43 if button.disabled else 1.0))


func plate(r: Rect2, color: Color) -> void:
	if r.size.y < 10 or r.size.x < 12:
		draw_rect(r, color)
		return
	draw_rect(Rect2(r.position.x + 4, r.position.y, r.size.x - 8, r.size.y), color)
	for x in [r.position.x, r.end.x - 4]:
		draw_rect(Rect2(x, r.position.y + 4, 4, r.size.y - 8), color)
		var inset := 2 if x == r.position.x else 0
		draw_rect(Rect2(x + inset, r.position.y + 2, 2, 2), color)
		draw_rect(Rect2(x + inset, r.end.y - 4, 2, 2), color)


func gem(center: Vector2, color: Color, radius: int) -> void:
	for row in range(-radius, radius):
		var half := (radius - maxi(row, -row - 1)) * 2
		draw_rect(Rect2(center.x - half - 2, center.y + row*2, half*2 + 4, 2), INK)
		draw_rect(Rect2(center.x - half, center.y + row*2, half*2, 2), color if row < 0 else color.darkened(0.34))
	draw_rect(Rect2(center.x - 2, center.y - 2, 2, 2), color.lightened(0.7))


func draw_trim(r: Rect2, color: Color) -> void:
	r = Rect2(r.position.round(), r.size.round()).grow(-1)
	if hud:
		for x in [r.position.x, r.end.x - 8]:
			for y in [r.position.y, r.end.y - 2]:
				draw_rect(Rect2(x, y, 8, 2), color)
		return
	draw_rect(r, INK, false, 2)
	draw_rect(r.grow(-2), color.darkened(0.40), false, 2)
	draw_rect(r.grow(-5), Color(color, 0.22), false, 2)
	var large := r.size.y > 210 and r.size.x > 310
	var span := 24 if large else 12
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			var corner := Vector2(r.position.x if sx > 0 else r.end.x, r.position.y if sy > 0 else r.end.y)
			draw_rect(Rect2(corner, Vector2(sx * span, sy * 4)).abs(), color)
			draw_rect(Rect2(corner, Vector2(sx * 4, sy * span)).abs(), color)
			if large:
				draw_rect(Rect2(corner + Vector2(6*sx, 6*sy), Vector2(sx*10, sy*2)).abs(), color.darkened(0.16))
				draw_rect(Rect2(corner + Vector2(6*sx, 6*sy), Vector2(sx*2, sy*10)).abs(), color.darkened(0.16))
				gem(corner + Vector2(6*sx, 6*sy), GOLD, 3)
			else:
				draw_rect(Rect2(corner, Vector2(2*sx, 2*sy)).abs(), color.lightened(0.6))
