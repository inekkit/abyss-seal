extends Range

# Цвет и ритм делений зависят от цели. Для счётчиков одно деление равно одной цели.
const TRIAL_COLORS := [Color("#BC85FF"), Color("#46DCFF"), Color("#57E8BE"), Color("#FF944F")]
const INK := Color("#0D081B")
const METAL := Color("#D9B67E")
const LIGHT := Color("#FFF2BE")

var boss := false
var compact := false
var health := false
var experience := false
var shown_xp := 0.0
var completing_level := false
var tint: Color = TRIAL_COLORS[0]:
	set(color):
		tint = color
		queue_redraw()
var divisions := 0
var trail := 0.0
var clock := 0.0
var last_frame := -1
var last_pixel := -1


# При смене уровня сначала заполняем старую шкалу, затем показываем остаток опыта.
func finish_level() -> void:
	completing_level = true


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	step = 0.0
	value_changed.connect(_refresh)
	visibility_changed.connect(_sync_visibility)
	set_process(false)


# Для постоянных шкал оставляем только гранёную заливку и маленькие камни по краям.
func configure_player(color: Color) -> void:
	compact = true
	trail = ratio
	tint = color
	custom_minimum_size.y = 8


func configure_trial(kind: int, limit: float) -> void:
	tint = TRIAL_COLORS[kind]
	divisions = int(limit) if kind in [1, 2] else 0
	max_value = limit
	value = 0.0
	_reset()


func configure_boss(eclipse: bool, maximum: float, current: float) -> void:
	boss = true
	tint = Color("#B17BFF") if eclipse else Color("#FF584A")
	divisions = 10
	max_value = maximum
	value = current
	_reset()


func _reset() -> void:
	clock = 0.0
	last_frame = -1
	last_pixel = -1
	trail = ratio
	_sync_visibility()
	queue_redraw()


func _sync_visibility() -> void:
	set_process(is_visible_in_tree())


func _refresh(_amount: float) -> void:
	trail = maxf(trail, ratio)
	var pixel := roundi(ratio * size.x)
	if pixel != last_pixel:
		last_pixel = pixel
		queue_redraw()


func _process(delta: float) -> void:
	clock += delta
	if experience:
		var target := 1.0 if completing_level else ratio
		if shown_xp != target:
			shown_xp = move_toward(shown_xp, target, delta * maxf(1.2, absf(target - shown_xp) * 11.0))
			queue_redraw()
		elif completing_level:
			completing_level = false
			shown_xp = 0.0
			queue_redraw()
	# Светлая полоса на мгновение показывает, сколько здоровья снял удар.
	if (boss or health) and trail > ratio:
		trail = move_toward(trail, ratio, delta * maxf(0.16, (trail - ratio) * 4.0))
		queue_redraw()
	var frame := int(clock * 15.0)
	if frame != last_frame and ratio > 0.0:
		last_frame = frame
		queue_redraw()


func _strip(x: int, y: int, w: int, h: int, color: Color) -> void:
	if w > 0:
		draw_rect(Rect2i(x, y, w, h), color)


func _gem(x: int, y: int, radius: int, color: Color) -> void:
	for dy in range(-radius, radius + 1, 2):
		var half := radius - absi(dy)
		_strip(x - half - 2, y + dy, half * 2 + 6, 2, INK)
		_strip(x - half, y + dy, half * 2 + 2, 2, color.lightened(0.38) if dy < 0 else color.darkened(0.22))
	_strip(x, y - 2, 2, 4, Color.WHITE)


func _finial(x: int, y: int, side: int, color: Color) -> void:
	# Парные крылья у шкалы босса, гранёные кристаллы у испытаний.
	if boss:
		for i in 6:
			var px := x + side * (6 + i * 2)
			_strip(px, y - 4 - i * 2, 2, 12 - i, INK)
			_strip(px, y - 4 - i * 2, 2, 3, LIGHT if i > 3 else METAL)
			_strip(px, y - 1 - i * 2, 2, 6 - i, color.darkened(0.25))
			_strip(px, y + 6 + i, 2, 2, METAL.darkened(0.22))
	_gem(x, y, 10 if boss else 8, METAL if boss else color.lightened(0.36))
	_gem(x, y, 6 if boss else 4, color)


func _draw() -> void:
	var inset := 10 if compact else (26 if boss else 14)
	var length := int(size.x) - inset * 2
	if length < 10:
		return
	var mid := floori(size.y * 0.5)
	var half := floori(size.y * 0.5) if compact else (6 if boss else 4)
	var color := tint
	if boss and ratio <= 0.5:
		color = color.lerp(Color("#FF284C"), 0.35 + sin(clock * 5.0) * 0.12)
	if health and ratio > 0.0 and ratio < 0.25:
		var pulse := 0.5 + 0.5 * sin(clock * 6.0)
		color = Color("#FF3454").lerp(Color("#FFAA89"), pulse)
		_strip(inset, mid - half - 2, length, 2, Color("#FF4359", 0.25 + pulse * 0.6))
		_strip(inset, mid + half, length, 2, Color("#FF4359", 0.25 + pulse * 0.6))
	var filled := clampi(roundi((shown_xp if experience else ratio) * length), 0, length)
	var lag := roundi(trail * length) if boss or health else 0
	# Горизонтальные слои дают пиксельные скосы без сглаживания.
	for row in range(-half, half, 2):
		var cut := maxi(0, absi(row + 1) - 1)
		var start := inset + cut
		var span := length - cut * 2
		var empty := Color("#403653") if row == -half else Color("#211930")
		_strip(start, mid + row, span, 2, empty)
		_strip(start, mid + row, clampi(lag - cut, 0, span), 2, LIGHT)
		var shade := color
		if row == -half:
			shade = color.lightened(0.52)
		elif row == half - 2:
			shade = color.darkened(0.46)
		elif row >= 0:
			shade = color.darkened(0.18)
		_strip(start, mid + row, clampi(filled - cut, 0, span), 2, shade)
	if filled > 3:
		var glint := int(fmod(clock * 115.0, length * (3.0 if compact else 1.6)))
		if glint + 9 < filled:
			_strip(inset + glint, mid - half if compact else mid - 2, 8, 2, Color(Color.WHITE, 0.38 if compact else 0.52))
		_strip(inset + filled - 2, mid - 2, 2, 4, Color.WHITE)
		if not compact and not boss and divisions == 0 and filled < length - 6:
			var tip := inset + filled - 1
			_strip(tip - 1, mid - 6, 2, 12, color.lightened(0.65))
			_strip(tip - 3, mid - 1, 6, 2, Color.WHITE)
	if compact:
		_gem(4, mid - 1, 2, color)
		_gem(inset + length + 4, mid - 1, 2, color if filled == length else color.darkened(0.60))
		return
	for i in range(1, divisions):
		var tick := inset + roundi(float(length) * i / divisions)
		_strip(tick - 1, mid - half, 2, half * 2, INK)
		if not boss:
			_strip(tick - 2, mid - half, 4, 2, INK)
			_strip(tick - 2, mid + half - 2, 4, 2, INK)
		if boss and i == 5:
			_gem(tick, mid - 1, 4, LIGHT if ratio > 0.5 else color)
		elif boss:
			_strip(tick - 1, mid - half, 2, 2, METAL)
	_finial(inset - 3, mid - 1, -1, color)
	_finial(inset + length + 1, mid - 1, 1, color)
