extends Node2D

const Effects = preload("res://scripts/spells/jinwoo_effect.gd")
const Venom = preload("res://scripts/spells/jinwoo_venom.gd")
const Shadow = preload("res://scripts/spells/jinwoo_shadow.gd")
const VENOM_MARK := "JinwooVenom"
const BLADE_REACH := 113.0
const MAX_BLADE_REACH := 155.0
const COMMAND_REACH := 228.0
const MAX_COMMAND_REACH := 264.0
const SHADOW_DURATION := 10.0
const BASE_SHADOW_LIMIT := 3
const UPGRADED_SHADOW_LIMIT := 4

var caster: Node2D
var arena: Node2D
var venom_scale := 1.0
var slash_arc_scale := 1.0
var shadow_limit := BASE_SHADOW_LIMIT


func slash(heading: Vector2, reach: float, damage: float) -> void:
	var origin := caster.global_position
	var cone := cos(Effects.HALF_ANGLE * slash_arc_scale)
	spawn_effect(origin, reach, Effects.Kind.SLASH, heading.angle())
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_queued_for_deletion():
			continue
		var offset := enemy.global_position - origin
		var hitbox := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
		var margin := 10.0
		if hitbox != null and hitbox.shape is CircleShape2D:
			margin = hitbox.shape.radius * absf(hitbox.global_scale.x)
		if offset.length() > reach + margin or (not offset.is_zero_approx() and heading.dot(offset.normalized()) < cone):
			continue
		enemy.call("take_damage", damage)
		if not enemy.is_queued_for_deletion() and enemy.is_in_group("enemies"):
			envenom(enemy, damage * 0.10 * venom_scale)


func envenom(enemy: Node2D, damage: float) -> void:
	var mark := enemy.get_node_or_null(VENOM_MARK) as Venom
	if mark != null and mark.is_queued_for_deletion():
		enemy.remove_child(mark)
		mark = null
	if mark == null:
		mark = Venom.new()
		mark.name = VENOM_MARK
		enemy.add_child(mark)
	mark.apply(damage)


func shadow_candidates(radius: float) -> Array[Node2D]:
	var origin := caster.global_position
	var candidates: Array[Node2D] = []
	for enemy: Node2D in get_tree().get_nodes_in_group("regular_enemies"):
		if enemy.is_in_group("enemies") and not enemy.is_queued_for_deletion() and origin.distance_squared_to(enemy.global_position) <= radius * radius:
			candidates.append(enemy)
	return candidates


func raise_shadows(radius: float, damage: float) -> int:
	var origin := caster.global_position
	var candidates := shadow_candidates(radius)
	candidates.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		var a_marked := a.has_node(VENOM_MARK)
		var b_marked := b.has_node(VENOM_MARK)
		if a_marked != b_marked:
			return a_marked
		return origin.distance_squared_to(a.global_position) < origin.distance_squared_to(b.global_position)
	)
	var recruited := 0
	for enemy in candidates:
		var point := enemy.global_position
		var source := enemy.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if not enemy.recruit_to_shadow():
			continue
		spawn_effect(point, 39.0, Effects.Kind.RISE)
		var shadow := Shadow.new()
		if source != null:
			shadow.copy_appearance(source)
		shadow.caster = caster
		shadow.arena = arena
		shadow.position = to_local(point)
		shadow.damage = damage
		shadow.remaining = SHADOW_DURATION
		add_child(shadow)
		recruited += 1
		if recruited >= shadow_limit:
			break
	if recruited > 0:
		spawn_effect(origin, radius, Effects.Kind.GATE)
	return recruited


func spawn_effect(origin: Vector2, reach: float, kind: int, angle: float = 0.0) -> void:
	var visual := Effects.new()
	visual.kind = kind
	visual.position = to_local(origin)
	visual.reach = reach
	visual.arc_scale = slash_arc_scale
	visual.rotation = angle
	add_child(visual)
