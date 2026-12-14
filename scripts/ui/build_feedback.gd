extends RefCounted

const BuildArt = preload("res://scripts/ui/build_art.gd")
const Discoveries = preload("res://scripts/run_discoveries.gd")
const Evolutions = preload("res://scripts/run_evolutions.gd")
const SFX := {
	"vow": preload("res://audio/sfx/builds/vow.wav"),
	"evolution": preload("res://audio/sfx/builds/evolution.wav"),
	"synergy": preload("res://audio/sfx/builds/synergy.wav"),
	"curse": preload("res://audio/sfx/builds/curse.wav"),
	"legacy": preload("res://audio/sfx/builds/legacy.wav"),
	"altar": preload("res://audio/sfx/builds/altar.wav"),
	"cursed-cache": preload("res://audio/sfx/builds/cursed-cache.wav"),
	"deal": preload("res://audio/sfx/builds/deal.wav"),
	"impact": preload("res://audio/sfx/builds/impact.wav"),
	"elite": preload("res://audio/sfx/builds/elite.wav"),
}


static func play(host: Node, key: String) -> void:
	if not SFX.has(key) or host.get_tree().get_node_count_in_group("build_sounds") >= 3:
		return
	var source := AudioStreamPlayer.new()
	source.stream = SFX[key]
	source.bus = &"SFX"
	source.volume_db = -7.0
	source.add_to_group("build_sounds")
	source.process_mode = Node.PROCESS_MODE_ALWAYS
	host.add_child(source)
	source.finished.connect(source.queue_free)
	source.play()


static func reveal(host: Node2D, caster: Node2D, id: String) -> void:
	var slot := 14
	var sound := ""
	if Evolutions.DATA.has(id):
		sound = "vow" if Evolutions.DATA[id][2] < 12 else "evolution"
	elif Discoveries.SYNERGIES.has(id):
		sound = "synergy"
		slot = 10
	elif Discoveries.CURSES.has(id):
		sound = "curse"
		slot = 8
	elif Discoveries.LEGACIES.has(id):
		sound = "legacy"
		slot = 9 if Discoveries.LEGACIES[id][3] == 0 else 8
	elif Discoveries.DEALS.has(id):
		sound = "deal"
	if not sound.is_empty():
		play(host, sound)
		flash(host, caster.global_position - Vector2(0, 25), slot, 148.0, 0.67)


static func meteor(host: Node2D, at: Vector2) -> void:
	if host.get_tree().get_node_count_in_group("build_flashes") >= 5:
		return
	var trail := Sprite2D.new()
	trail.texture = BuildArt.effect(0)
	trail.position = host.to_local(at + Vector2(48, -125))
	trail.scale = Vector2.ONE * 108.0 / trail.texture.get_size()
	trail.modulate.a = 0.94 if GameSettings.values["screen_flashes"] else 0.55
	trail.z_index = 4
	trail.add_to_group("build_flashes")
	host.add_child(trail)
	var fall := trail.create_tween()
	fall.tween_property(trail, "position", host.to_local(at + Vector2(16, -24)), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_callback(func() -> void:
		trail.queue_free()
		flash(host, at, 11, 118.0, 0.23)
	)


static func flash(host: Node2D, at: Vector2, slot: int, size: float, duration: float) -> void:
	if host.get_tree().get_node_count_in_group("build_flashes") >= 5:
		return
	var effect := Sprite2D.new()
	effect.texture = BuildArt.effect(slot)
	var nominal := Vector2.ONE * size / effect.texture.get_size()
	effect.position = host.to_local(at)
	effect.scale = nominal * 0.70
	effect.modulate.a = 0.78 if GameSettings.values["screen_flashes"] else 0.38
	effect.z_index = 4
	effect.add_to_group("build_flashes")
	host.add_child(effect)
	var animation := effect.create_tween().set_parallel()
	animation.tween_property(effect, "scale", nominal * 1.30, duration)
	animation.tween_property(effect, "modulate:a", 0.0, duration)
	animation.chain().tween_callback(effect.queue_free)

