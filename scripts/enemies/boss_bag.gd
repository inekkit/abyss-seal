extends RefCounted

var rng := RandomNumberGenerator.new()
var previous := -1
var remaining: Array[int] = []


func _init() -> void:
	rng.randomize()


func take(available: Array[int]) -> int:
	if available.is_empty():
		return -1
	if remaining.is_empty():
		remaining.assign(available)
		for index in range(remaining.size() - 1, 0, -1):
			var other := rng.randi_range(0, index)
			var entry := remaining[index]
			remaining[index] = remaining[other]
			remaining[other] = entry
		if remaining.size() > 1 and remaining.back() == previous:
			var other := rng.randi_range(0, remaining.size() - 2)
			remaining[remaining.size() - 1] = remaining[other]
			remaining[other] = previous
	previous = remaining.pop_back()
	return previous
