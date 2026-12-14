extends RefCounted

const BASE_CRIT_CHANCE := 0.05
const BASE_CRIT_DAMAGE := 1.50
const MAX_CRIT_CHANCE := 0.55
const MAX_CRIT_DAMAGE := 3.20
const MAX_DODGE_CHANCE := 0.67
const RELIC_DODGE := 0.08

static func resolve_hit(enemy: Node2D, damage: float, bonus_chance: float) -> Vector2:
	var game := enemy.get_tree().get_first_node_in_group("game_manager")
	if is_instance_valid(game):
		return game.roll_player_hit(damage, bonus_chance, enemy)
	return Vector2(damage, 0.0)
