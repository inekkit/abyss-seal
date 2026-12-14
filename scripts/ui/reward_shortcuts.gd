extends ColorRect

signal picked(index: int)


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or not event.pressed or event.echo:
		return
	var index := [KEY_1, KEY_2, KEY_3].find(event.physical_keycode)
	if index < 0:
		index = [KEY_KP_1, KEY_KP_2, KEY_KP_3].find(event.physical_keycode)
	if index >= 0:
		get_viewport().set_input_as_handled()
		picked.emit(index)
