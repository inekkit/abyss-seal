extends "res://scripts/enemies/enemy.gd"

const ATTACKS := [&"attack", &"attack_2", &"attack_3"]

@export var attack_impact_frames := PackedInt32Array()

var attack_index := 0


func play_animation(animation: StringName) -> bool:
	if animation == &"attack":
		for step in range(ATTACKS.size()):
			var candidate: StringName = ATTACKS[attack_index]
			attack_index = (attack_index + 1) % ATTACKS.size()
			if super.play_animation(candidate):
				return true
		return false

	var recovering := not attack_impact_frames.is_empty() and sprite.animation in ATTACKS
	if (sprite.animation == &"hurt" or recovering) and sprite.is_playing() and animation in [&"idle", &"walk"]:
		return true
	if animation == &"walk":
		return super.play_animation(&"walk") or super.play_animation(&"run")
	return super.play_animation(animation)


func attack_windup() -> float:
	var frames := sprite.sprite_frames
	var attack := sprite.animation
	if attack not in ATTACKS or frames.get_frame_count(attack) == 0:
		return super.attack_windup()
	var index := ATTACKS.find(attack)
	var frame := attack_impact_frames[index] if index < attack_impact_frames.size() else frames.get_frame_count(attack)
	return float(frame) / maxf(1.0, frames.get_animation_speed(attack))


func take_damage(amount: float, bonus_crit := 0.0) -> void:
	super.take_damage(amount, bonus_crit)
	if not defeated and windup_left <= 0.0:
		play_animation(&"hurt")
