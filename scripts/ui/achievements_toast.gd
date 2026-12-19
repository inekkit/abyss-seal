extends CanvasLayer

const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const SealFrame = preload("res://scripts/ui/seal_frame.gd")

var ledger: Node
var queue: Array[String] = []
var panel: PanelContainer
var badge_icon: TextureRect
var badge_name: Label
var animation: Tween


func _ready() -> void:
	layer = 8
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel = PanelContainer.new()
	panel.name = "AchievementToast"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_left = -325
	panel.offset_right = -16
	panel.offset_top = -110
	panel.offset_bottom = -16

	var body := HBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_theme_constant_override("separation", 11)
	panel.add_child(body)

	badge_icon = TextureRect.new()
	badge_icon.custom_minimum_size = Vector2(56, 56)
	badge_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(badge_icon)

	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(stack)
	var caption := Label.new()
	caption.text = "Достижение получено"
	caption.add_theme_color_override("font_color", Color("#EEC181"))
	caption.add_theme_font_size_override("font_size", 13)
	stack.add_child(caption)
	badge_name = Label.new()
	badge_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	badge_name.add_theme_font_size_override("font_size", 17)
	stack.add_child(badge_name)
	SealFrame.border(panel, Color("#E8AE76"))
	panel.hide()


func enqueue(id: String) -> void:
	queue.push_back(id)
	if not panel.visible:
		show_next()


func clear() -> void:
	queue.clear()
	if animation != null:
		animation.kill()
	panel.hide()


func show_next() -> void:
	if queue.is_empty():
		panel.hide()
		return
	var id: String = queue.pop_front()
	SealIcons.set_detail(badge_icon, ledger.icon_for(id))
	badge_name.text = ledger.badge_for(id)["name"]
	panel.modulate.a = 0.0
	panel.show()
	animation = create_tween()
	animation.tween_property(panel, "modulate:a", 1.0, 0.20)
	animation.tween_interval(3.2)
	animation.tween_property(panel, "modulate:a", 0.0, 0.24)
	animation.tween_callback(show_next)
