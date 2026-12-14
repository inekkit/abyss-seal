extends Node2D

const INTERVAL := 0.65
const DURATION := 2.6
const MAX_STACKS := 2

var stacks := 0
var remaining := 0.0
var until_tick := INTERVAL
var tick_damage := 0.0
var age := 0.0


func apply(amount: float) -> void:
	stacks = mini(stacks + 1, MAX_STACKS)
	remaining = DURATION
	tick_damage = maxf(tick_damage, amount)


func _ready() -> void:
	z_index = 3


func _process(delta: float) -> void:
	var enemy := get_parent()
	if enemy.is_queued_for_deletion() or not enemy.is_in_group("enemies"):
		queue_free()
		return
	var elapsed := minf(delta, remaining)
	age += elapsed
	remaining -= elapsed
	until_tick -= elapsed
	while until_tick <= 0.00001:
		until_tick += INTERVAL
		enemy.call("take_damage", tick_damage * stacks)
		if enemy.is_queued_for_deletion() or not enemy.is_in_group("enemies"):
			queue_free()
			return
	if remaining <= 0.0:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var fade := minf(remaining * 2.0, 1.0)
	for index in range(stacks):
		var phase := fposmod(age * 1.65 + float(index) / MAX_STACKS, 1.0)
		var point := Vector2(cos(phase * TAU + index) * 12.0, -16.0 - phase * 23.0)
		draw_circle(point, 5.0, Color("#66EEA3", 0.17 * fade), true, -1.0, true)
		draw_circle(point, 2.0, Color("#B3FFBE", (1.0 - phase * 0.45) * fade), true, -1.0, true)
