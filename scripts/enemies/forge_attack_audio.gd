extends RefCounted

const CUES := {
	&"warning": preload("res://audio/sfx/forge/warning.wav"),
	&"overheat": preload("res://audio/sfx/forge/overheat.wav"),
	&"hammer": preload("res://audio/sfx/forge/hammer.wav"),
	&"wave": preload("res://audio/sfx/forge/wave.wav"),
	&"crack": preload("res://audio/sfx/forge/crack.wav"),
	&"jet": preload("res://audio/sfx/forge/jet.wav"),
	&"eruption": preload("res://audio/sfx/forge/eruption.wav"),
	&"launch": preload("res://audio/sfx/forge/launch.wav"),
	&"meteor": preload("res://audio/sfx/forge/meteor.wav"),
	&"cooldown": preload("res://audio/sfx/forge/cooldown.wav"),
}


static func play(host: Node2D, name: StringName, at: Vector2) -> void:
	var tree := host.get_tree()
	if tree.get_node_count_in_group(&"forge_sounds") >= 4:
		return
	var source := AudioStreamPlayer2D.new()
	source.stream = CUES[name]
	source.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
	source.volume_db = -9.0 if name in [&"overheat", &"warning", &"cooldown", &"launch"] else -6.0
	source.max_distance = 1250.0
	source.attenuation = 0.82
	source.top_level = true
	source.position = at
	source.add_to_group(&"forge_sounds")
	host.add_child(source)
	source.finished.connect(source.queue_free)
	source.play()
