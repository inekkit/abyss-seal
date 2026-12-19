extends Node2D

const SpellTrajectory = preload("res://scripts/spells/spell_trajectory.gd")
const HeroRewards = preload("res://scripts/hero_rewards.gd")
const CombatStats = preload("res://scripts/combat_stats.gd")
const ReviveWings = preload("res://scripts/spells/revive_wings.gd")
const ClassicUltimateCutIn = preload("res://scripts/spells/classic_ultimate_cut_in.gd")
const GojoDomainCutIn = preload("res://scripts/spells/gojo_domain_cut_in.gd")
const ExperimentalUltimateCutIn = preload("res://scripts/spells/experimental_ultimate_cut_in.gd")

const Characters = preload("res://scripts/player/characters.gd")
const SealFrame = preload("res://scripts/ui/seal_frame.gd")
const SealIcons = preload("res://scripts/ui/seal_icons.gd")
const CharacterAbility = preload("res://scripts/player/character_ability.gd")
const RUNE_STEP := 4
const MAX_RUNES := 16

const ArenaLayout = preload("res://scripts/arena_layout.gd")
const BuildChest = preload("res://scripts/build_chest.gd")
const RunTraits = preload("res://scripts/run_traits.gd")
const TrialSigils = preload("res://scripts/ui/trial_sigils.gd")
const BossBag = preload("res://scripts/enemies/boss_bag.gd")
const FloatingCombatText = preload("res://scripts/ui/damage_marker.gd")
const ArenaEventRuntime = preload("res://scripts/arena_event_runtime.gd")
const ArenaEventDirector = preload("res://scripts/arena_event_director.gd")
const FireImpact = preload("res://scripts/spells/fire_impact.gd")
const LightningImpact = preload("res://scripts/spells/lightning_impact.gd")
const ArcanePulse = preload("res://scripts/spells/arcane_pulse.gd")
const MAX_BUILD_RANK := 3
const BUILD_SYNERGY_RANK := 2
const BUILD_SYNERGIES := [
	{"first": "power", "second": "tempo", "name": "Ускоренный залп", "effect": "Интервал основных атак −18%."},
	{"first": "power", "second": "vitality", "name": "Ответный удар", "effect": "При здоровье ниже 60% урон основных атак +22%."},
	{"first": "tempo", "second": "vitality", "name": "Живой поток", "effect": "Каждая сфера опыта лечит 1 HP."},
]
const BUILD_BRANCHES := {
	"power": {"name": "Мощь", "description": "+12% к урону основных атак при здоровье от 75%.", "mastery": "+36% к урону основных атак при любом здоровье.", "color": Color("#E5A38B")},
	"tempo": {"name": "Темп", "description": "+1 к опыту каждой сферы.", "mastery": "Ещё +1 к опыту каждой сферы и +25 к радиусу притяжения.", "color": Color("#8BD8FE")},
	"vitality": {"name": "Стойкость", "description": "+20 к максимуму здоровья и +20 к текущему здоровью.", "mastery": "+20 HP и −12% входящего урона.", "color": Color("#8FD8A8")},
}

const ArenaBoss = preload("res://scripts/enemies/arena_boss.gd")
const SlimeWall = preload("res://scripts/enemies/slime_wall.gd")
const FIRST_SLIME_WALL := 23.0
const BOSS_SCENES := [
	preload("res://scenes/enemies/boss.tscn"),
	preload("res://scenes/enemies/bosses/boss.tscn"),
]
const FIRST_QUEST_DELAY := 48.0
const BETWEEN_QUESTS_DELAY := 36.0
const BEFORE_BOSS_DELAY := 30.0
const QUESTS_PER_BOSS := 4
const AFTER_BOSS_DELAY := 45.0
const PORTAL_QUEST_LIMIT := 90.0
const MAGE_QUEST_LIMIT := 120.0

const Mastery = preload("res://scripts/mastery.gd")
const ExperienceOrb = preload("res://scripts/experience_orb.gd")
const RANGED_ENEMY_SCENE = preload("res://scenes/enemies/ranged_enemy.tscn")
const DEFEAT_SCENE = preload("res://scenes/main_menu/defeat_menu.tscn")

const Moonwell = preload("res://scripts/quests/moonwell.gd")
const EnemyCrowd = preload("res://scripts/enemies/enemy_crowd.gd")
const TutorialGuide = preload("res://scripts/ui/tutorial_guide.gd")
const MeteorStrike = preload("res://scripts/quests/meteor_strike.gd")
const PickupArt = preload("res://scripts/quests/pickup_art.gd")

const ENEMY_SCENE = preload("res://scenes/enemies/enemy.tscn")
const SLIME_SCENES: Array[PackedScene] = [
	preload("res://scenes/enemies/slime.tscn"),
	preload("res://scenes/enemies/slime_green.tscn"),
	preload("res://scenes/enemies/slime_red.tscn"),
]
const FIREBALL_SCENE = preload("res://scenes/spells/fireball.tscn")
const LonginusSpear = preload("res://scripts/spells/longinus_spear.gd")
const RamGale = preload("res://scripts/spells/ram_gale.gd")
const ZoltraakBeam = preload("res://scripts/spells/zoltraak_beam.gd")
const FlowerField = preload("res://scripts/spells/flower_field.gd")
const QuestMageGuide = preload("res://scripts/ui/quest_mage_guide.gd")
const CapriVisual = preload("res://scripts/spells/capri_effect.gd")
const CapriTrace = preload("res://scripts/spells/capri_trace.gd")
const CAPRI_RANGE := 298.0
const CAPRI_PULSE_RADIUS := 170.0
const ZOLTRAAK_RANGE := 400.0
const ZOLTRAAK_LIMIT := 3
const RAM_WIND_RANGE := 315.0
const RIFT_SCENE: PackedScene = preload("res://scenes/quests/rift/rift.tscn")

const WANDERING_MOB_SCENE_1: PackedScene = preload("res://scenes/quests/mobs/wandering_mob.tscn")
const WANDERING_MOB_SCENE_2: PackedScene = preload("res://scenes/quests/mobs/wandering_mob_2.tscn")
const WANDERING_MOB_SCENE_3: PackedScene = preload("res://scenes/quests/mobs/wandering_mob_3.tscn")

const QUEST_MOB_COUNT: int = 3

const ARENA_WIDTH: float = 3000.0
const ARENA_HEIGHT: float = 2000.0
const SCENERY_FLOOR_INSET := 40.0

const MAX_ENEMIES := 32
const BASE_SPAWN_INTERVAL := 0.92
const SPELL_RANGE := 360.0
const EVA_TARGET_RANGE := 344.0
const LONG_STRIKE_MAX_BONUS := 0.12
const TRIAL_DODGE_BONUS := 0.04
const TRIAL_DODGE_RANK_LIMIT := 3
const RANGE_FACTORS := {
	Characters.Kind.ARCANIST: 0.77, Characters.Kind.ICE: 0.80,
	Characters.Kind.THUNDER: 0.75, Characters.Kind.RUNES: 0.79,
	Characters.Kind.RAM: 0.80, Characters.Kind.GOJO: 0.77,
	Characters.Kind.FRIEREN: 0.75, Characters.Kind.MARIN: 0.79, Characters.Kind.CAPRI: 0.78,
}
var artifact_area_scale := 1.0
var artifact_damage_scale := 1.0
const BOSS_STRIDE_BONUS := 0.06
const MAX_BOSS_STRIDE_RANK := 3
const NAZUNA_BASE_REACH := 110.0
const MARIN_RANGE := 276.0
const MarinThreadwork = preload("res://scripts/spells/marin_threadwork.gd")
const JinwooCombat = preload("res://scripts/spells/jinwoo_combat.gd")
const REM_BASE_REACH := 120.0
const MAX_SWEEP_RANK := 4
const SWEEP_REACH_STEP := 12.0
const MIN_AUTOATTACK_COOLDOWN_SCALE := 0.52

const BASE_COOLDOWN: float = 1.2
const BASE_DAMAGE: float = 25.0
const BASE_SPEED: float = 450.0

const WAVE_DURATION: float = 30.0


const RIFT_SEAL_RADIUS: float = 126.0
const HealingPotion = preload("res://scripts/healing_potion.gd")
const RewardShortcuts = preload("res://scripts/ui/reward_shortcuts.gd")
const POTION_LIMIT := 1
const POTION_HEALTH_FRACTION := 0.75
const AimReticle = preload("res://scripts/ui/aim_reticle.gd")
const RIFT_SEAL_TIME: float = 4.5
const RIFT_MIN_DISTANCE_FROM_PLAYER: float = 300.0

const INITIAL_SPAWN_DELAY: float = 5.0
const SPAWN_SCREEN_MARGIN := 56.0

# Настройки задания с магическими камнями.
const MAGIC_STONE_COUNT: int = 8
const MAGIC_STONE_TIME: float = 48.0
const MAGIC_STONE_MIN_DISTANCE_FROM_PLAYER: float = 300.0

# Настройки задания «Переживи метеоритный шторм».
const STORM_DURATION: float = 45.0
const STORM_STRIKE_DAMAGE := 29.0
const STORM_STRIKE_RADIUS: float = 95.0
const STORM_STRIKES_PER_BURST: int = 3
const TARGETED_METEORS_PER_BURST := 1

# --------------------------------------------------
# НАГРАДЫ ЗА ИСПЫТАНИЯ
# --------------------------------------------------

# Количество огненных шаров за один автоматический залп.
const MAX_PROJECTILES: int = 5
const MAX_ULTIMATE_UPGRADES := 8

# Автоматическое лечение: одно срабатывание каждые 5 секунд.
const AUTO_HEAL_INTERVAL: float = 5.0
const AUTO_HEAL_STEP_PERCENT: float = 0.02
const AUTO_HEAL_MAX_PERCENT: float = 0.20

# Арканная вспышка поражает обычных врагов рядом с игроком.
const MASS_KILL_INTERVAL := 85.0
const ARCANE_FLASH_RADIUS := 350.0
const ARCANE_FLASH_BASE_DAMAGE := 28.0
const ARCANE_FLASH_HEALTH_FRACTION := 0.55

var player: Node2D
@onready var actor_layer: Node2D = $Actors
var enemy_crowd := EnemyCrowd.new()
var base_move_speed := 1.0
var base_attack_range := 1.0
var magnet_timer: Timer
var experience_magnet: PickupArt
var magnet_hint: Label
var active_flower_field: FlowerField
var shake_strength := 0.0
var shake_phase := 0.0
var mastery_ranks: Dictionary
var modal_layer: CanvasLayer
var hud_canvas: CanvasLayer
var gojo_cut_in: GojoDomainCutIn
var classic_cut_in: ClassicUltimateCutIn
var experimental_cut_in: ExperimentalUltimateCutIn
var capri_ultimate_target := Vector2.INF
var run_seconds := 0.0
var achievement_run := true
var tutorial_run := false
var essence_earned := 0
var essence_banked := false
var active_boss: ArenaBoss
var testing_boss := false
var test_status: Label
var bosses_defeated := 0
var completed_since_boss := 0
var successful_since_boss := 0
var failed_since_boss := 0
var trial_results: Array[bool] = []
var is_test_quest := false
var portal_spawn_relief := false
var mage_attack_index := 0
var crowd_scan_left := 0.0
var offscreen_since: Dictionary[int, float] = {}
var earned_chests := 0
var pending_boss_reward := false
var reward_committed := false
var reward_hint_label: Label
var objective_timer: Timer
var quest_deadline: Timer
var objective_status: Label
var objective_sigils: TrialSigils
var boss_bag := BossBag.new()
var displayed_quest_seconds := -1
var boss_panel: PanelContainer
var boss_health: ProgressBar
var boss_title: Label
var arena := ArenaLayout.new()
var build_chest: BuildChest
var build_status: Label
var build_synergy_status: Label
var chest_status: Label
var build_ranks := {"power": 0, "tempo": 0, "vitality": 0}
const BuildFeedback = preload("res://scripts/ui/build_feedback.gd")
const EvolvedZone = preload("res://scripts/spells/evolved_zone.gd")
const BUILD_ICON_ALPHA = preload("res://resources/build_icon_alpha.gdshader")
const ArenaProfile = preload("res://scripts/arena_profile.gd")
const EventArt = preload("res://scripts/ui/event_art.gd")
const BuildArt = preload("res://scripts/ui/build_art.gd")
const RunDiscoveries = preload("res://scripts/run_discoveries.gd")
const RunEvolutions = preload("res://scripts/run_evolutions.gd")
var run_traits := RunTraits.new()
var evolutions := RunEvolutions.new()
var discoveries := RunDiscoveries.new()
var pending_cursed_offer := false
var pending_vow_evolution := false
var abilities: CharacterAbility
var rune_count := 4
var gojo_next_red := false
var ram_wind_pierce := 3
var ability_status: Label
var ability_heading: Label
var ability_progress: ProgressBar
var ability_hint_left := 0.0

var spawn_timer: Timer
var initial_spawn_timer: Timer
var spell_timer: Timer
var wave_timer: Timer
var event_timer: Timer
var event_duration_timer: Timer
var notification_timer: Timer
var magic_stone_timer: Timer

var storm_timer: Timer
var storm_strike_timer: Timer
var auto_heal_timer: Timer
var mass_kill_timer: Timer

var player_level: int = 1
var ultimate_upgrades := 0
var current_experience: int = 0
var experience_to_next_level: int = 5

var damage_multiplier: float = 1.0
var cooldown_multiplier: float = 1.0
var projectile_speed_multiplier: float = 1.0
var attack_range_multiplier := 1.0
var nazuna_double_slash := false
var nazuna_splash_power := 1.10
var sweep_rank := 0
var attack_range_label: Label

# Награды за прохождение испытаний.
var projectile_count: int = 1
var auto_heal_percent: float = 0.0
var mass_kill_unlocked: bool = false
var arcane_flash_waiting := false

var current_wave: int = 1
var max_enemies: int = MAX_ENEMIES
var base_spawn_interval := BASE_SPAWN_INTERVAL
var boss_stride_rank := 0

var event_director := ArenaEventDirector.new()
var event_modifier_label: Label
var event_spell_multiplier := 1.0
var event_spawn_multiplier := 1.0
var event_experience_bonus := 0
var event_movement_bonus := 0.0
var event_seals: Array[PickupArt] = []
var event_seal_count := 0
var event_intensity := 0.0
var event_reward := 8
var moonwell: Moonwell
var next_champion_at := 105.0

var event_starlight := false

var level_label: Label
var pause_menu: ColorRect
var run_results_open := false
var revive_icon: TextureRect
var potion_hint: Label
var potion_count: Label
var potion_count_tween: Tween
var combat_hint: Label
var combat_hint_left := 0.0
var potion_inventory := 0
var manual_ready := true
var beam_width_multiplier := 1.0
var marin_threadwork: MarinThreadwork
var jinwoo_combat: JinwooCombat
var capri_trace_scale := 1.0
var capri_overload_scale := 1.0
var potions_used := 0
var crit_chance := CombatStats.BASE_CRIT_CHANCE
var crit_damage := CombatStats.BASE_CRIT_DAMAGE
var hero_trial_perk := false
var hero_boss_perk := false
var cinder_radius_scale := 1.0
var ice_duration_scale := 1.0
var rune_damage_scale := 1.0
var red_radius_scale := 1.0
var spear_followthrough := 1.0
var next_potion := 95.0
var ground_potions: Array[Node2D] = []
var run_damage := 0.0
var run_kills := 0
var run_trials := 0
var keeper_spheres := 0
var keeper_bargain := false
var precision_bargain := false
var boss_guard_rank := 0
var choice_category := ""
var selected_cards: Dictionary = {}
var quest_countdown: Label
var thunder_vow_area := 1.0
var rune_spiral_rank := 0
var rune_echo_rank := 0
var health_bar: ProgressBar
var health_bar_holder: Control
var health_impact_tween: Tween
var objective_stack: VBoxContainer
var health_values: Label
var health_fill: StyleBoxFlat
var health_color_tween: Tween
var health_target_color := Color.TRANSPARENT
var alert_stack: VBoxContainer
var wall_alert: Label
var arena_slime_wall: SlimeWall
var next_slime_wall := FIRST_SLIME_WALL
var experience_bar: ProgressBar
var event_label: Label
var event_row: HBoxContainer
var event_icon: TextureRect
var event_intro_left := 0.0
var event_hud_debounce := 0.0
var event_affix_text := ""
var event_runtime := ArenaEventRuntime.new()
var event_attack_interval_scale := 1.0
var reward_progress_label: Label
var reward_progress_bar: ProgressBar
var flash_overlay: ColorRect
var flash_tween: Tween

var notification_panel: PanelContainer
var quest_label: Label
var quest_description_label: Label
var quest_button: Button
var rift_progress_bar: ProgressBar

var choice_overlay: ColorRect
var pending_quest_reward := false
var card_container: VBoxContainer
var reward_grid: HFlowContainer

var current_quest_index: int = -1
var quest_active: bool = false

# Случайный порядок заданий в текущем круге.
var quest_order: Array[int] = [0, 1, 2, 3]

# Сколько заданий уже запущено в текущем круге.
var quest_order_index: int = 0

var quest_names: Array[String] = [
	"Закрыть магический портал",
	"Собрать кристаллы маны",
	"Помешай магам натворить зло",
	"Переживи метеоритный шторм"
]

var quest_descriptions: Array[String] = [
	"Найди магический портал и оставайся рядом, пока он закрывается.",
	"Собери восемь кристаллов маны за 48 секунд.",
	"Победи трёх магов, пока они не натворили зло.",
	"Уклоняйся от метеоритов и продержись 45 секунд."
]

var rift_object: Node2D
var rift_seal_progress: float = 0.0

# Переменные задания с камнями.
var magic_stones: Array[Area2D] = []
var magic_stones_collected: int = 0

# Переменные задания с мобами.
var quest_mobs_remaining: int = 0
var quest_mage_guide: QuestMageGuide

# Переменные задания со штормом.
var storm_strikes: Array[Node2D] = []


func _ready() -> void:
	add_to_group("game_manager")
	ArcaneAudio.set_run_context(true)
	tutorial_run = GameSettings.tutorial_active
	achievement_run = not tutorial_run
	randomize()
	create_random_quest_order()
	player = $Actors/Player
	enemy_crowd.player = player
	add_child(enemy_crowd)
	base_move_speed = player.move_speed
	abilities = player.ability
	base_attack_range = current_attack_range() if abilities.eva == null else EVA_TARGET_RANGE
	Mastery.ensure_loaded()
	mastery_ranks = Mastery.ranks.duplicate()
	crit_chance = Mastery.value("crit_chance", mastery_ranks["crit_chance"])
	crit_damage = Mastery.value("crit_damage", mastery_ranks["crit_damage"])
	player.dodge_chance = Mastery.value("dodge", mastery_ranks["dodge"])
	player.attack_dodged.connect(record_dodge)
	player.move_speed *= 1.0 + Mastery.bonus("movement", mastery_ranks["movement"])
	damage_multiplier *= 1.0 + Mastery.bonus("vigor", mastery_ranks["vigor"]) + Mastery.bonus("luck", mastery_ranks["luck"])
	cooldown_multiplier *= 1.0 - Mastery.bonus("cadence", mastery_ranks["cadence"])
	attack_range_multiplier *= 1.0 + Mastery.bonus("reach", mastery_ranks["reach"])
	abilities.cooldown_multiplier *= 1.0 - Mastery.bonus("attunement", mastery_ranks["attunement"])
	player.incoming_damage_multiplier *= 1.0 - Mastery.bonus("ward", mastery_ranks["ward"])
	abilities.rune_burst_requested.connect(cast_rune_ability)
	abilities.ability_committed.connect(on_vow_ability)
	abilities.fire_cataclysm_requested.connect(cast_fire_cataclysm)
	abilities.classic_power = ultimate_damage
	abilities.classic_ultimate_requested.connect(show_classic_ultimate)
	abilities.experimental_ultimate_requested.connect(show_experimental_ultimate)
	abilities.gojo_purple_requested.connect(cast_gojo_purple)
	abilities.ram_gale_requested.connect(cast_ram_gale)
	abilities.flower_field_requested.connect(cast_flower_field)
	if abilities.kind == Characters.Kind.MARIN:
		marin_threadwork = MarinThreadwork.new()
		add_child(marin_threadwork)
		abilities.marin_showcase_requested.connect(cast_marin_showcase)
	elif abilities.kind == Characters.Kind.JINWOO:
		jinwoo_combat = JinwooCombat.new()
		jinwoo_combat.caster = player
		jinwoo_combat.arena = arena
		add_child(jinwoo_combat)
		abilities.raise_shadows = try_raise_shadows
		abilities.can_prepare_ultimate = func() -> bool:
			return not jinwoo_combat.shadow_candidates(shadow_command_radius()).is_empty()
	elif abilities.kind == Characters.Kind.CAPRI:
		abilities.capri_overload = release_capri_overload
		abilities.can_prepare_ultimate = func() -> bool:
			capri_ultimate_target = find_capri_overload_target()
			return capri_ultimate_target != Vector2.INF
	if abilities.eva != null:
		match abilities.eva.variant:
			Characters.EvaVariant.UNIT_00:
				player.max_health *= 1.16
			Characters.EvaVariant.UNIT_02:
				player.move_speed *= 1.10
		abilities.eva.spear_released.connect(spawn_longinus)
		abilities.eva.mode_started.connect(on_vow_ability)
		abilities.eva.attack_rate_changed.connect(update_spell_interval)
		abilities.eva.start_recharge()
	player.max_health += Mastery.bonus("health", mastery_ranks["health"])
	player.health = player.max_health

	player.health_changed.connect(update_health_ui)
	player.damage_received.connect(on_player_damage_received)
	player.combat_feedback.connect(show_combat_feedback)
	player.player_died.connect(_on_player_died)
	player.revived.connect(show_revive_wings)
	player.death_animation_finished.connect(show_defeat, CONNECT_DEFERRED)

	arena.name = "ArenaLayout"
	add_child(arena)
	create_arena_scenery()
	arena.generate()
	create_interface()
	create_timers()
	if tutorial_run:
		start_tutorial_run()
	update_reward_progress_ui()


func start_tutorial_run() -> void:
	for timer in [initial_spawn_timer, spawn_timer, spell_timer, wave_timer, objective_timer, event_timer, magnet_timer]:
		timer.stop()
	var guide := TutorialGuide.new()
	guide.game = self
	add_child(guide)


# --------------------------------------------------
# ЗДОРОВЬЕ ПЕРСОНАЖА
# --------------------------------------------------

func end_run_from_pause() -> void:
	if not get_tree().paused or not pause_menu.visible or player.is_dead:
		return
	pause_menu.hide()
	clear_experience_magnet()
	show_run_results(true)


func show_defeat() -> void:
	show_run_results(false)


func show_run_results(ended_from_pause: bool) -> void:
	if run_results_open:
		return
	run_results_open = true
	ArcaneAudio.stop_run_effects()
	clear_vow_effects()
	end_random_event(false)
	cancel_gojo_cut_in()
	cancel_classic_ultimate()
	cancel_experimental_ultimate()
	update_objective_hud()
	Achievements.flush()
	var screen := DEFEAT_SCENE.instantiate()
	modal_layer.add_child(screen)
	screen.present(int(run_seconds), player_level, bosses_defeated, essence_earned, bank_run_essence() == OK, {
		"damage": run_damage, "taken": player.damage_taken, "healed": player.healing_received,
		"kills": run_kills, "trials": run_trials, "potions": potions_used, "cards": selected_cards,
		"boss_cards": selected_cards.get("Реликвия босса", 0),
		"chest_cards": selected_cards.get("Сундук с реликвиями", 0),
		"cause": player.death_source,
	}, ended_from_pause)


func roll_player_hit(damage: float, bonus_chance: float = 0.0, target: Node2D = null) -> Vector2:
	if run_traits.proc_depth > 0:
		return Vector2(damage, 0.0)
	if run_traits.owns("long_strike") and is_instance_valid(target):
		damage *= 1.0 + long_strike_bonus(player.global_position.distance_to(target.global_position))
	if evolutions.vow == "sniper" and is_instance_valid(target):
		damage *= 1.0 + 0.24 * clampf(player.global_position.distance_to(target.global_position) / current_attack_range(), 0.0, 1.0)
	if is_instance_valid(target) and not run_traits.active("expansion_impact") and ("unstable_core" in discoveries.curses or "space_rift" in discoveries.synergies) and run_traits.allow_combat_proc():
		if "unstable_core" in discoveries.curses:
			run_traits.arm("expansion_impact", 2.5)
			cast_vow_pulse.call_deferred(target.global_position, 85.0, damage * 0.60, 0.0, target.get_instance_id())
		elif "space_rift" in discoveries.synergies:
			run_traits.arm("expansion_impact", 2.5)
			on_evolved_spell_impact.call_deferred("void_rift", target.global_position, Vector2.ZERO, damage, 0)
	if player.is_dead or randf() >= minf(CombatStats.MAX_CRIT_CHANCE, crit_chance + bonus_chance):
		return Vector2(damage, 0.0)
	if achievement_run:
		Achievements.add_stat("critical_hits")
	if run_traits.owns("crushing_pulse") and not run_traits.active("crushing_pulse") and is_instance_valid(target):
		run_traits.arm("crushing_pulse", 1.7)
		cast_vow_pulse.call_deferred(target.global_position, 86.0, minf(damage * 0.36, BASE_DAMAGE * 1.8), 0.0, target.get_instance_id())
	if (evolutions.vow == "crusher" or "chain_reaction" in discoveries.synergies) and not run_traits.active("evolution_crit") and is_instance_valid(target) and run_traits.allow_combat_proc():
		run_traits.arm("evolution_crit", 2.0)
		cast_vow_pulse.call_deferred(target.global_position, 86.0, damage * 0.45, 0.0, target.get_instance_id())
	if is_instance_valid(target) and not run_traits.active("legacy_crit") and ("ash_ground" in discoveries.legacies or "eclipse_shard" in discoveries.legacies) and run_traits.allow_combat_proc():
		if "ash_ground" in discoveries.legacies:
			run_traits.arm("legacy_crit", 3.0)
			on_evolved_spell_impact.call_deferred("meteor_barrage", target.global_position, Vector2.ZERO, damage, 0)
		elif "eclipse_shard" in discoveries.legacies:
			run_traits.arm("legacy_crit", 3.0)
			cast_vow_pulse.call_deferred(target.global_position, 112.0, damage * 0.42, 55.0)
	return Vector2(damage * crit_damage, 1.0)


var dodge_marker_slot := 0


func record_dodge() -> void:
	var offset: Vector2 = [Vector2(-38, -87), Vector2(35, -112), Vector2(0, -97)][dodge_marker_slot]
	dodge_marker_slot = (dodge_marker_slot + 1) % 3
	FloatingCombatText.spawn_text(player, "УКЛОНЕНИЕ", Color("#83F7EB"), offset, 0.9, 18)
	if achievement_run:
		Achievements.add_stat("dodged_hits")
	if "phantom_dance" in discoveries.synergies:
		evolutions.empower_attack = true
		run_traits.arm("afterglow", 3.0)
	if evolutions.vow == "phantom_guard":
		evolutions.empower_attack = true
		if not run_traits.active("evolution_phantom"):
			run_traits.arm("evolution_phantom", 4.0)
			cast_vow_pulse.call_deferred(player.global_position, 96.0, BASE_DAMAGE * 0.8, 20.0)
	if run_traits.owns("evasive_guard"):
		run_traits.arm("evasive_guard", 4.0)


func record_enemy_hit(amount: float, lethal: bool) -> void:
	if player.is_dead:
		return
	run_damage += amount
	run_kills += int(lethal)
	if lethal:
		reduce_vow_ability_recharge()
		if evolutions.vow == "energy_lord" and abilities.cooldown_left > 0.0 and not run_traits.active("evolution_energy"):
			run_traits.arm("evolution_energy", 1.2)
			abilities.cooldown_left = maxf(0.0, abilities.cooldown_left - 0.7)
	if lethal and achievement_run:
		Achievements.record_max("run_kills", run_kills)


func show_combat_feedback(message: String) -> void:
	combat_hint.text = message
	combat_hint.show()
	combat_hint_left = 2.3


func update_potions(delta: float) -> void:
	if run_seconds >= next_potion:
		next_potion = run_seconds + event_director.rng.randf_range(100.0, 145.0)
		if ground_potions.is_empty():
			var potion := HealingPotion.new()
			potion.position = to_local(arena.free_point(Rect2(-650, -390, 1300, 780), player.global_position, 145.0, 28.0))
			add_child(potion)
			ground_potions.append(potion)
	for index in range(ground_potions.size() - 1, -1, -1):
		if potion_inventory >= POTION_LIMIT:
			break
		var potion := ground_potions[index]
		if potion.global_position.distance_squared_to(player.global_position) <= 33.0 * 33.0:
			potion.queue_free()
			ground_potions.remove_at(index)
			potion_inventory += 1
			refresh_potion_hud()
	if combat_hint_left > 0.0:
		combat_hint_left -= delta
		if combat_hint_left <= 0.0:
			combat_hint.hide()


func show_revive_wings() -> void:
	var effect := ReviveWings.new()
	effect.name = "ReviveWings"
	effect.caster = player
	hud_canvas.add_child(effect)
	hud_canvas.move_child(effect, 0)
	effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if achievement_run:
		Achievements.add_stat("revivals")


func create_revive_hud(row: HBoxContainer) -> void:
	revive_icon = TextureRect.new()
	revive_icon.name = "SecondChance"
	revive_icon.custom_minimum_size = Vector2(47, 39)
	revive_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	revive_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	revive_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	revive_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	revive_icon.texture = SealIcons.reward("second_chance")
	revive_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(revive_icon)
	var divider := VSeparator.new()
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(divider)
	player.revive_state_changed.connect(update_revive_hud)
	update_revive_hud()


func update_revive_hud() -> void:
	if player.revive_available:
		revive_icon.self_modulate = Color.WHITE
		revive_icon.accessibility_name = "Второй шанс готов"
	elif player.revive_spent:
		revive_icon.self_modulate = Color(0.59, 0.47, 0.70, 0.26)
		revive_icon.accessibility_name = "Второй шанс использован"
	else:
		revive_icon.self_modulate = Color(0.59, 0.47, 0.70, 0.18)
		revive_icon.accessibility_name = "Второй шанс не получен"


func create_potion_hud(row: HBoxContainer) -> void:
	var divider := VSeparator.new()
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(divider)
	var stock := VBoxContainer.new()
	stock.name = "PotionStock"
	stock.alignment = BoxContainer.ALIGNMENT_CENTER
	stock.add_theme_constant_override("separation", 0)
	stock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(stock)
	var contents := HBoxContainer.new()
	contents.alignment = BoxContainer.ALIGNMENT_CENTER
	contents.add_theme_constant_override("separation", 4)
	contents.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stock.add_child(contents)
	var icon := TextureRect.new()
	icon.texture = HealingPotion.SPRITE
	icon.material = HealingPotion.gleam_material(0.45)
	icon.custom_minimum_size = Vector2(28, 28)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contents.add_child(icon)
	potion_count = Label.new()
	potion_count.add_theme_font_override("font", SealFrame.TITLE_FONT)
	potion_count.add_theme_font_size_override("font_size", 16)
	potion_count.add_theme_color_override("font_color", Color("#FFE5E9"))
	potion_count.add_theme_color_override("font_outline_color", Color("#81324E"))
	potion_count.add_theme_constant_override("outline_size", 6)
	potion_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contents.add_child(potion_count)
	potion_hint = Label.new()
	potion_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	potion_hint.add_theme_font_size_override("font_size", 14)
	potion_hint.add_theme_color_override("font_color", Color("#E8A5B5"))
	potion_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stock.add_child(potion_hint)
	refresh_potion_hud()
	GameSettings.input_device_changed.connect(refresh_potion_hud)


func refresh_potion_hud() -> void:
	var amount := "%d/%d" % [potion_inventory, POTION_LIMIT]
	if potion_count.text != amount:
		if not potion_count.text.is_empty():
			if potion_count_tween != null:
				potion_count_tween.kill()
			potion_count.pivot_offset = potion_count.size * 0.5
			potion_count.scale = Vector2.ONE * 1.24
			potion_count_tween = create_tween()
			potion_count_tween.tween_property(potion_count, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		potion_count.text = amount
	potion_count.modulate.a = 1.0 if potion_inventory > 0 else 0.65
	potion_hint.text = GameSettings.potion_button_hint()


func use_potion() -> void:
	if potion_inventory == 0 or player.health >= player.max_health:
		return
	potion_inventory -= 1
	potions_used += 1
	if achievement_run:
		Achievements.add_stat("potions_drunk")
	player.restore_health(player.max_health * POTION_HEALTH_FRACTION)
	refresh_potion_hud()


func update_pause_stats() -> void:
	if not pause_menu.visible:
		return
	var count := 0
	for category in selected_cards:
		if category != "Первый обет":
			count += int(selected_cards[category])
	var form_speed := abilities.eva.movement_scale() if abilities.eva != null else 1.0
	var form_crit := LonginusSpear.BEAST_CRIT_CHANCE if abilities.eva != null and abilities.eva.is_beast() else 0.0
	var reach := current_attack_range() if abilities.eva == null else EVA_TARGET_RANGE * attack_range_multiplier
	var special_interval: float = abilities.get_cooldown() / abilities.cooldown_rate()
	if uses_berserk():
		special_interval = abilities.eva.BERSERK_RECOVERY
	pause_menu.call("show_stats", int(run_seconds), count, bosses_defeated, {
		"dps": "%.1f" % (run_damage / maxf(run_seconds, 0.001)) if run_seconds > 0.0 else "0",
		"damage_dealt": str(roundi(run_damage)),
		"build_summary": build_summary(true),
		"damage_taken": str(roundi(player.damage_taken)),
		"healing": str(roundi(player.healing_received)),
		"kills": str(run_kills),
		"trials": str(run_trials),
		"potions": str(potions_used),
		"level": str(player_level),
		"crit_damage": "%d%%" % roundi(crit_damage * 100.0),
		"crit_chance": "%d%%" % roundi(minf(crit_chance + form_crit, CombatStats.MAX_CRIT_CHANCE) * 100.0),
		"dodge": "%d%%" % roundi(player.dodge_chance * 100.0),
		"health": "%d / %d" % [ceili(player.health), roundi(player.max_health)],
		"speed": "%d%%" % roundi(100.0 * player.move_speed * player.event_move_multiplier * player.vow_move_multiplier * form_speed / base_move_speed),
		"attack_interval": "%d%%" % roundi(100.0 * base_spell_interval() / spell_timer.wait_time),
		"reach": "%d%%" % roundi(100.0 * reach / base_attack_range),
		"power": "%d%%" % roundi(spell_damage(automatic_damage_scale()) / BASE_DAMAGE * 100.0),
		"ultimate": "%.1f с" % special_interval,
		"armor": "%d%%" % roundi((1.0 - player.incoming_damage_multiplier * player.event_guard_multiplier * player.vow_guard_multiplier) * 100.0),
	})


func build_summary(detailed := false) -> String:
	var parts := PackedStringArray()
	if RunTraits.ORIGINS.has(run_traits.origin):
		parts.append(RunTraits.ORIGINS[run_traits.origin].name)
	for id: String in [evolutions.vow, evolutions.weapon]:
		if not id.is_empty():
			parts.append(RunEvolutions.DATA[id][0])
	for id in discoveries.curses:
		parts.append(RunDiscoveries.CURSES[id][0])
	for id in discoveries.legacies:
		parts.append(RunDiscoveries.LEGACIES[id][0])
	for id in discoveries.synergies:
		parts.append(RunDiscoveries.SYNERGIES[id][0])
	for id: String in run_traits.sigils:
		parts.append(RunTraits.SIGILS[id].name)
	if detailed:
		parts.insert(0, "Персонаж · %s" % abilities.profile.get("name", ""))
		for id in discoveries.deals:
			var deal: Array = RunDiscoveries.DEALS[id]
			parts.append("%s · %s" % [deal[0], deal[1]])
		var upgrade_names := {"damage": "Урон", "cooldown": "Темп основных атак", "range": "Дальность",
			"ultimate": "Особая способность", "crit_chance": "Шанс крита", "crit_damage": "Урон крита",
			"auto_heal": "Живительный поток", "multi_shot": "Раздвоение чар", "dodge": "Шаг сквозь тень"}
		for item in RunTraits.COMMON:
			upgrade_names[item[0]] = item[1]
		for id in run_traits.purchases:
			if upgrade_names.has(id):
				parts.append("%s · ×%d" % [upgrade_names[id], run_traits.rank(id)])
		if not event_runtime.plan.is_empty():
			var info: Array = ArenaEventDirector.EVENTS[event_runtime.plan.kind]
			parts.append("Временно · %s" % info[0])
	return "\n".join(parts) if not parts.is_empty() else "Обет ещё не выбран"


func bank_run_essence() -> Error:
	if tutorial_run or not achievement_run:
		essence_earned = 0
		return OK
	if essence_banked:
		return Mastery.deposit(0)
	essence_banked = true
	if essence_earned <= 0:
		return OK
	return Mastery.deposit(essence_earned)


func _exit_tree() -> void:
	ArcaneAudio.stop_run_effects()
	event_runtime.finish()
	if tutorial_run:
		GameSettings.tutorial_active = false
		return
	if essence_earned > 0:
		bank_run_essence()
	Achievements.flush()


func drop_experience_orb(at: Vector2, amount: int, grants_experience: bool = true) -> void:
	if player.get("is_dead") or amount <= 0:
		return
	var orb := ExperienceOrb.new()
	orb.position = to_local(at)
	orb.amount = amount + int(Mastery.bonus("experience", mastery_ranks["experience"])) + int(build_ranks["tempo"]) + event_experience_bonus + int(run_traits.origin == "harvester")
	orb.magnet_radius += 24.0 * run_traits.rank("magnet")
	orb.magnet_radius += Mastery.bonus("magnet", mastery_ranks["magnet"]) + (25.0 if build_ranks["tempo"] == MAX_BUILD_RANK else 0.0)
	if run_traits.origin == "harvester":
		orb.magnet_radius += 52.0
	if evolutions.vow == "knowledge_eater":
		orb.amount += 1
		orb.magnet_radius += 26.0
	orb.target = player
	if grants_experience:
		orb.collected.connect(_on_experience_collected)
	else:
		orb.add_to_group("arena_test_effects")
	add_child(orb)



func _on_experience_collected(amount: int) -> void:
	if "knowledge_hunger" in discoveries.curses:
		amount += maxi(1, floori(amount * 0.50))
	if player.get("is_dead"):
		return
	if not tutorial_run:
		essence_earned += 1 + event_runtime.collect_essence()
		if "blood_coin" in discoveries.curses:
			discoveries.collection_bonus += 0.25
			if discoveries.collection_bonus >= 1.0:
				discoveries.collection_bonus -= 1.0
				essence_earned += 1
	if achievement_run:
		Achievements.add_stat("orbs")
	if has_build_synergy("tempo", "vitality"):
		player.restore_health(1.0)
	if keeper_bargain:
		keeper_spheres = (keeper_spheres + 1) % 8
		if keeper_spheres == 0 and player.health < player.max_health * 0.50:
			player.restore_health(4.0)
	if run_traits.sigils.has("sapphire"):
		run_traits.collected_for_sapphire += 1
		if run_traits.collected_for_sapphire % 8 == 0:
			player.restore_health(6.0)
	ArcaneAudio.play_experience_pickup()
	add_experience(amount + collect_vow_orb())


func update_health_ui(current_health: float, maximum_health: float) -> void:
	if health_bar == null or maximum_health <= 0.0:
		return
	health_bar.max_value = maximum_health
	health_bar.value = current_health
	health_values.text = "%d / %d HP" % [ceili(maxf(current_health, 0.0)), ceili(maximum_health)]
	var ratio := clampf(current_health / maximum_health, 0.0, 1.0)
	var orange := Color("#F2A254")
	var color := orange.lerp(Color("#50D59E"), (ratio - 0.5) * 2.0) if ratio >= 0.5 else Color("#E74763").lerp(orange, ratio * 2.0)
	if color == health_target_color:
		return
	if health_color_tween != null:
		health_color_tween.kill()
	if health_target_color == Color.TRANSPARENT or current_health <= 0.0:
		health_fill.bg_color = color
		health_fill.border_color = color.lightened(0.42)
	else:
		health_color_tween = create_tween()
		health_color_tween.tween_property(health_fill, "bg_color", color, 0.23)
	health_target_color = color


func on_player_damage_received(amount: float) -> void:
	if health_impact_tween != null:
		health_impact_tween.kill()
	shift_health_bar(0.0)
	if "final_line" in discoveries.synergies and player.health > 0.0 and player.health <= player.max_health * 0.30 and not run_traits.active("unyielding_lock"):
		run_traits.arm("unyielding", 2.0)
		run_traits.arm("unyielding_lock", 16.0)
	if "forge_guard" in discoveries.legacies and player.health > 0.0 and not run_traits.active("forge_guard"):
		run_traits.arm("forge_guard", 5.0)
		cast_vow_pulse.call_deferred(player.global_position, 125.0, BASE_DAMAGE * 1.4, 38.0)
	if evolutions.vow == "bastion" and player.health > 0.0 and not run_traits.active("evolution_guard"):
		run_traits.arm("evolution_guard", 4.0)
		cast_vow_pulse.call_deferred(player.global_position, 146.0, BASE_DAMAGE, 46.0)
	if player.health > 0.0 and run_traits.owns("retaliation") and not run_traits.active("retaliation"):
		run_traits.arm("retaliation", 4.0)
		cast_vow_pulse.call_deferred(player.global_position, 128.0, spell_damage(0.65), 40.0)
	if player.health > 0.0 and player.health <= player.max_health * 0.33 and player.health + amount > player.max_health * 0.33 and (
			run_traits.owns("unyielding") and not run_traits.active("unyielding_lock")):
		run_traits.arm("unyielding", 3.0)
		run_traits.arm("unyielding_lock", 16.0)
		player.vow_guard_multiplier = 0.78
	var strength := GameSettings.hit_effect_strength()
	if strength <= 0.0:
		return
	var amplitude := lerpf(3.0, 6.0, clampf(amount / (player.max_health * 0.30), 0.0, 1.0)) * strength
	health_impact_tween = create_tween()
	health_impact_tween.tween_method(func(phase: float) -> void:
		shift_health_bar(sin(phase * TAU * 2.0) * pow(1.0 - phase, 1.5) * amplitude), 0.0, 1.0, 0.21)
	health_impact_tween.tween_callback(shift_health_bar.bind(0.0))


func shift_health_bar(amount: float) -> void:
	health_bar.offset_left = amount
	health_bar.offset_right = amount


func _on_player_died() -> void:
	clear_vow_effects()
	end_random_event(false)
	cancel_gojo_cut_in()
	cancel_classic_ultimate()
	cancel_experimental_ultimate()
	clear_experience_magnet()
	(player.get_node("Camera2D") as Camera2D).offset = Vector2.ZERO
	objective_timer.stop()
	quest_deadline.stop()
	event_label.text = "Персонаж погиб!"
	event_modifier_label.hide()
	wall_alert.hide()
	quest_countdown.hide()
	quest_mage_guide.track([])

	if spawn_timer != null:
		spawn_timer.stop()
	if initial_spawn_timer != null:
		initial_spawn_timer.stop()
	if spell_timer != null:
		spell_timer.stop()
	if wave_timer != null:
		wave_timer.stop()
	if event_timer != null:
		event_timer.stop()
	if event_duration_timer != null:
		event_duration_timer.stop()
	if magic_stone_timer != null:
		magic_stone_timer.stop()
	if storm_timer != null:
		storm_timer.stop()
	if storm_strike_timer != null:
		storm_strike_timer.stop()
	if auto_heal_timer != null:
		auto_heal_timer.stop()
	if mass_kill_timer != null:
		mass_kill_timer.stop()

	clear_storm_strikes()
	choice_overlay.hide()
	update_objective_hud()
	update_ability_hud(0.0)
	get_tree().paused = true


# --------------------------------------------------
# ТАЙМЕРЫ
# --------------------------------------------------

func create_timers() -> void:
	magnet_timer = Timer.new()
	magnet_timer.one_shot = true
	magnet_timer.timeout.connect(spawn_experience_magnet)
	add_child(magnet_timer)
	magnet_timer.start(randf_range(92.0, 135.0))

	spawn_timer = Timer.new()
	refresh_spawn_interval()
	spawn_timer.timeout.connect(spawn_enemy)
	add_child(spawn_timer)

	initial_spawn_timer = Timer.new()
	initial_spawn_timer.one_shot = true
	initial_spawn_timer.wait_time = INITIAL_SPAWN_DELAY
	initial_spawn_timer.timeout.connect(_on_initial_spawn_delay_finished)
	add_child(initial_spawn_timer)
	initial_spawn_timer.start()

	spell_timer = Timer.new()
	update_spell_interval()
	spell_timer.timeout.connect(on_spell_timer)
	add_child(spell_timer)
	spell_timer.start()

	wave_timer = Timer.new()
	wave_timer.one_shot = true
	wave_timer.timeout.connect(start_next_wave)
	add_child(wave_timer)

	event_timer = Timer.new()
	event_timer.one_shot = true
	event_timer.timeout.connect(start_random_event)
	add_child(event_timer)

	event_duration_timer = Timer.new()
	event_duration_timer.one_shot = true
	event_duration_timer.timeout.connect(end_random_event.bind(true))
	add_child(event_duration_timer)

	notification_timer = Timer.new()
	notification_timer.one_shot = true
	notification_timer.wait_time = 4.0
	notification_timer.timeout.connect(hide_quest_notification)
	add_child(notification_timer)

	magic_stone_timer = Timer.new()
	magic_stone_timer.one_shot = true
	magic_stone_timer.timeout.connect(_on_magic_stone_time_finished)
	add_child(magic_stone_timer)

	# Таймер общей продолжительности шторма.
	storm_timer = Timer.new()
	storm_timer.one_shot = true
	storm_timer.timeout.connect(_on_storm_timer_finished)
	add_child(storm_timer)

	# Таймер появления очередных опасных зон.
	storm_strike_timer = Timer.new()
	storm_strike_timer.one_shot = true
	storm_strike_timer.timeout.connect(spawn_storm_strike)
	add_child(storm_strike_timer)

	# Автоматическое лечение работает только после выбора соответствующей награды.
	auto_heal_timer = Timer.new()
	auto_heal_timer.one_shot = false
	auto_heal_timer.wait_time = AUTO_HEAL_INTERVAL
	auto_heal_timer.timeout.connect(_on_auto_heal_timer_timeout)
	add_child(auto_heal_timer)

	# Уникальная способность массового уничтожения.
	mass_kill_timer = Timer.new()
	mass_kill_timer.one_shot = true
	mass_kill_timer.wait_time = MASS_KILL_INTERVAL
	mass_kill_timer.timeout.connect(_on_mass_kill_timer_timeout)
	add_child(mass_kill_timer)

	objective_timer = Timer.new()
	objective_timer.one_shot = true
	objective_timer.timeout.connect(advance_objective)
	add_child(objective_timer)
	objective_timer.start(FIRST_QUEST_DELAY)

	quest_deadline = Timer.new()
	quest_deadline.one_shot = true
	quest_deadline.timeout.connect(fail_current_quest)
	add_child(quest_deadline)

	wave_timer.start(WAVE_DURATION)
	schedule_next_event()


func _on_initial_spawn_delay_finished() -> void:
	for index in range(2):
		spawn_enemy()
	spawn_timer.start()


# --------------------------------------------------
# ВРАГИ
# --------------------------------------------------

func spawn_enemy() -> void:
	if not is_instance_valid(player):
		return

	if player.get("is_dead") == true:
		return

	if is_instance_valid(active_boss) or (quest_active and is_test_quest):
		return
	var limit := max_enemies
	var room := limit - get_tree().get_node_count_in_group("enemies")
	if room <= 0:
		return

	var archer_cap := maxi(2, ceili(limit * 0.18))
	var archers := get_tree().get_node_count_in_group("spectral_archers")
	var lanes: Array[Vector2] = []
	for slot in range(mini(room, spawn_batch_size())):
		var anchor := lanes[slot % 2] if slot >= 2 else Vector2.INF
		var spawn_position := get_enemy_spawn_position(anchor, lanes)
		if spawn_position == Vector2.INF:
			break
		lanes.append(spawn_position)
		if run_seconds >= next_champion_at and get_tree().get_node_count_in_group("champions") == 0:
			spawn_champion(spawn_position)
			continue
		var ranged := slot > 0 and current_wave >= 2 and archers < archer_cap and randf() < 0.33
		var enemy := spawn_regular_enemy(spawn_position, ranged)
		enemy.flank_bias = -1.0 if (slot + current_wave) % 2 == 0 else 1.0
		archers += int(ranged)


func spawn_batch_size() -> int:
	return mini(4, 2 + floori((current_wave - 1) / 4.0))


func enemy_progression() -> Vector2:
	return Vector2(
		(current_wave - 1) * 2.8 + (player_level - 1) * 3.4,
		(current_wave - 1) * 0.70 + 28.0 * (1.0 - exp(-(player_level - 1) / 33.0))
	)


func regular_enemy_speed() -> float:
	return minf(159.0, 94.0 + (current_wave - 1) * 3.4 + (player_level - 1) * 0.54)


func spawn_regular_enemy(spawn_position: Vector2, ranged: bool = false, practice: bool = false) -> Node2D:
	if arena.altar_radius > 0.0 and spawn_position.distance_squared_to(arena.altar_center) <= (arena.altar_radius + 31.0) ** 2:
		var heading: Vector2 = arena.altar_center.direction_to(spawn_position)
		for turn in [0.0, 0.5, -0.5, 1.0, -1.0, PI]:
			var at: Vector2 = arena.altar_center + heading.rotated(turn) * (arena.altar_radius + 46.0)
			if arena.enemy_clear(at, 25.0):
				spawn_position = at
				break
	var scene := ENEMY_SCENE
	if ranged:
		scene = RANGED_ENEMY_SCENE
	elif randf() < 0.40:
		scene = SLIME_SCENES.pick_random()
	var enemy = scene.instantiate()
	var progression := enemy_progression()
	enemy.max_health = (36.0 + progression.x) * (1.20 if "knowledge_hunger" in discoveries.curses and not practice else 1.0)
	enemy.move_speed = 94.0 if practice else regular_enemy_speed()
	enemy.contact_damage = 11.0 + progression.y
	if practice:
		enemy.experience_reward = 0
	if ranged:
		enemy.max_health *= 0.82
		enemy.move_speed *= 0.91
		enemy.contact_damage *= 1.22
	elif scene != ENEMY_SCENE:
		enemy.max_health *= 0.90
		enemy.move_speed *= 0.88
		enemy.contact_damage *= 0.90
	enemy.position = to_local(spawn_position)
	enemy.target = player
	enemy.arena = arena
	enemy.crowd = enemy_crowd
	enemy.set_meta(&"damage_name", "Призрачный стрелок" if ranged else ("Пепельный страж" if scene == ENEMY_SCENE else "Сумеречный слайм"))
	enemy.add_to_group("regular_enemies")
	actor_layer.add_child(enemy)
	event_runtime.on_enemy(enemy)
	return enemy


func get_enemy_spawn_position(anchor: Vector2 = Vector2.INF, occupied: Array[Vector2] = [], forward := Vector2.ZERO) -> Vector2:
	var camera := player.get_node_or_null("Camera2D") as Camera2D

	if camera == null:
		return Vector2.INF

	var viewport_size := get_viewport().get_visible_rect().size
	var zoom := camera.zoom

	if zoom.x <= 0.0 or zoom.y <= 0.0:
		return Vector2.INF

	var half_visible_size := Vector2(
		viewport_size.x / zoom.x * 0.5,
		viewport_size.y / zoom.y * 0.5
	)

	var camera_center := camera.get_screen_center_position()
	for attempt in range(100):
		var candidate := Vector2(
			randf_range(-1330.0, 1330.0),
			randf_range(-860.0, 860.0)
		)

		if anchor != Vector2.INF and attempt < 45:
			candidate = anchor + Vector2.from_angle(randf() * TAU) * randf_range(50.0, 155.0)
		if occupied.any(func(other: Vector2) -> bool: return candidate.distance_squared_to(other) < 44.0 * 44.0):
			continue
		var distance_from_camera := candidate - camera_center
		if not forward.is_zero_approx() and attempt < 74 and forward.dot(distance_from_camera.normalized()) < 0.38:
			continue
		if forward.is_zero_approx() and anchor == Vector2.INF and occupied.size() == 1 and attempt < 75:
			var previous_side := camera_center.direction_to(occupied[0])
			if previous_side.dot(distance_from_camera.normalized()) > 0.58:
				continue

		var outside_visible_area := (
			absf(distance_from_camera.x) > half_visible_size.x + SPAWN_SCREEN_MARGIN
			or absf(distance_from_camera.y) > half_visible_size.y + SPAWN_SCREEN_MARGIN
		)

		if outside_visible_area and candidate.distance_to(player.global_position) < 1250.0 and arena.is_clear(candidate):
			return candidate

	return Vector2.INF


# --------------------------------------------------
# АВТОАТАКА
# --------------------------------------------------

func redistribute_enemies(delta: float) -> void:
	crowd_scan_left -= delta
	if crowd_scan_left > 0.0:
		return
	crowd_scan_left = 0.8
	if is_instance_valid(active_boss) or (quest_active and is_test_quest) or player.is_dead:
		offscreen_since.clear()
		return
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera == null or camera.zoom.x <= 0.0 or camera.zoom.y <= 0.0:
		return
	var center := camera.get_screen_center_position()
	var size := get_viewport().get_visible_rect().size / camera.zoom
	var distant := Rect2(center - size * 0.5, size).grow(245.0)
	var current: Dictionary[int, float] = {}
	var occupied: Array[Vector2] = []
	var candidates: Array[Node2D] = []
	for enemy: Node2D in get_tree().get_nodes_in_group("regular_enemies"):
		if enemy.is_queued_for_deletion() or enemy.defeated or enemy.is_in_group("champions") or enemy.get_meta(&"frozen", false):
			continue
		occupied.append(enemy.global_position)
		if distant.has_point(enemy.global_position):
			continue
		var id := enemy.get_instance_id()
		current[id] = offscreen_since.get(id, run_seconds)
		if run_seconds - current[id] >= 5.5:
			candidates.append(enemy)
	offscreen_since = current
	var forward: Vector2 = player.velocity.normalized() if player.velocity.length() > 28.0 else Vector2.ZERO
	var moved := 0
	for enemy in candidates:
		if moved >= 2:
			break
		var point := get_enemy_spawn_position(Vector2.INF, occupied, forward)
		if point == Vector2.INF:
			break
		if is_instance_valid(rift_object) and point.distance_to(rift_object.global_position) <= RIFT_SEAL_RADIUS + 126.0:
			occupied.append(point)
			continue
		if point.distance_squared_to(enemy.global_position) < 240.0 * 240.0:
			continue
		enemy.reposition_offscreen(point)
		occupied.append(point)
		offscreen_since.erase(enemy.get_instance_id())
		moved += 1
	if moved > 0:
		enemy_crowd.update_layout()


func on_spell_timer() -> void:
	manual_ready = true
	if GameSettings.current_aim_mode() != GameSettings.AimMode.MOUSE_CLICK or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		cast_character_spell()


func cast_character_spell() -> void:
	if player.is_dead or run_results_open:
		return
	run_traits.cast_scale = automatic_damage_scale()
	var cast := perform_character_spell()
	run_traits.cast_scale = 1.0
	if not cast:
		return
	run_traits.timers.erase("evasive_guard")
	run_traits.attack_count += 1
	evolutions.empower_attack = false
	if evolutions.vow == "archmage":
		evolutions.tempo = mini(5, evolutions.tempo + 1)
		run_traits.arm("evolution_tempo", 4.0)
	if evolutions.vow in ["archmage", "berserker"]:
		update_spell_interval()
	if run_traits.owns("rhythm"):
		run_traits.arm("rhythm", 3.2)
		if run_traits.rhythm < 4:
			run_traits.rhythm += 1
			update_spell_interval()
	var echo := 0.0
	if run_traits.owns("double_impulse") and run_traits.attack_count % 6 == 0:
		echo = 0.38
	elif run_traits.owns("magic_echo") and not run_traits.active("magic_echo") and run_traits.rng.randf() < 0.14:
		run_traits.arm("magic_echo", 2.0)
		echo = 0.33
	if "cursed_echo" in discoveries.curses:
		echo = maxf(echo, 0.38)
	if "magic_gatling" in discoveries.synergies and run_traits.attack_count % 7 == 0:
		echo = maxf(echo, 0.35)
	if "eclipse_edge" in discoveries.legacies and run_traits.attack_count % 6 == 0:
		echo = maxf(echo, 0.44)
	if echo == 0.0 and evolutions.vow == "void_echo" and run_traits.rng.randf() < 0.18:
		echo = 0.40
	if evolutions.weapon == "rune_storm":
		repeat_vow_attack(0.62 + echo * 0.23)
		repeat_vow_attack(0.33, 0.22)
	elif echo > 0.0:
		repeat_vow_attack(echo)


func repeat_vow_attack(power: float, extra_delay: float = 0.0) -> void:
	var delay := 0.30 + extra_delay
	if abilities.eva != null:
		delay = maxf(delay, abilities.eva.throw_left + 0.03)
	elif abilities.kind == Characters.Kind.REM:
		delay = maxf(delay, abilities.rem_spin_left + 0.025)
	await get_tree().create_timer(delay, false, true).timeout
	if player.is_dead or run_results_open:
		return
	run_traits.cast_scale = power * automatic_damage_scale()
	run_traits.repeating_cast = true
	perform_character_spell(true)
	run_traits.repeating_cast = false
	run_traits.cast_scale = 1.0


func automatic_damage_scale() -> float:
	var scale := 1.0
	if evolutions.vow == "berserker":
		scale *= 1.0 + 0.40 * clampf((1.0 - player.health / player.max_health) / 0.85, 0.0, 1.0)
	if evolutions.empower_attack:
		scale *= 1.24
	if run_traits.active("evolution_resonance"):
		scale *= 1.24
	elif run_traits.active("overflow"):
		scale *= 1.20
	if "final_line" in discoveries.synergies and player.health < player.max_health * 0.30:
		scale *= 1.16
	if run_traits.active("evolution_orbs"):
		scale *= 1.20
	if run_traits.active("resonance"):
		scale *= 1.16
	if run_traits.active("orb_charge"):
		scale *= 1.14
	if run_traits.active("evasive_guard"):
		scale *= 1.25
	return scale


func perform_character_spell(repeating := false) -> bool:
	if player.is_dead or run_results_open:
		return false
	var aim_mode := GameSettings.current_aim_mode()
	var mouse_aim := aim_mode != GameSettings.AimMode.AUTO
	if not repeating:
		if aim_mode == GameSettings.AimMode.MOUSE_CLICK and not manual_ready:
			return false
		manual_ready = false
	var cursor := get_global_mouse_position()
	var aimed_point := cursor
	var mouse_target: Node2D
	if mouse_aim and not has_sweep_attack() and abilities.kind not in [Characters.Kind.RUNES, Characters.Kind.THUNDER]:
		mouse_target = SpellTrajectory.body_under_cursor(cursor, get_tree().get_nodes_in_group("enemies"))
		var offset := SpellTrajectory.DEFAULT_CENTER
		if mouse_target != null:
			offset = SpellTrajectory.body_center(mouse_target) - mouse_target.global_position
		aimed_point -= offset
	var aim := player.global_position.direction_to(aimed_point) if mouse_aim else Vector2.ZERO
	if mouse_aim and aim.is_zero_approx():
		aim = Vector2.LEFT if player.animated_sprite.flip_h else Vector2.RIGHT

	var reach := EVA_TARGET_RANGE * attack_range_multiplier if abilities.eva != null else current_attack_range()
	var priority := next_trial_mage(reach) if not mouse_aim and not repeating else null
	if abilities.kind == Characters.Kind.RUNES:
		var facing := player.global_position.direction_to(priority.global_position) if priority != null else aim
		play_staff_cast(facing, autoattack_playback_speed())
		if repeating:
			var offset := PI / rune_count
			if evolutions.weapon == "rune_storm":
				offset += run_traits.attack_count * 0.17 + run_traits.cast_scale * 0.49
			cast_rune_volley(0.90 if evolutions.weapon == "rune_storm" else 0.67, facing.angle() + offset, null, rune_spiral_rank, mini(rune_count, 12))
		else:
			cast_rune_autoattack(facing.angle(), priority)
		return true

	if abilities.kind == Characters.Kind.THUNDER:
		if not mouse_aim and find_nearest_enemy(reach) == null:
			return false
		play_staff_cast(aim, autoattack_playback_speed())
		cast_lightning_strikes(get_tree().get_nodes_in_group("enemies"), cursor if mouse_aim else Vector2.INF, priority)
		return true

	if abilities.kind == Characters.Kind.REM:
		return cast_rem_spin(player.global_position.direction_to(priority.global_position) if priority != null else aim)

	if abilities.eva != null:
		if abilities.eva.throw_left > 0.0:
			return false
		if mouse_aim:
			abilities.eva.request_throw(player.global_position + aim * 100.0, autoattack_playback_speed(), mouse_target, false, run_traits.cast_scale)
			return true
		var nearest := priority if priority != null else find_nearest_enemy(reach)
		if nearest == null:
			return false
		abilities.eva.request_throw(nearest.global_position, autoattack_playback_speed(), nearest, true, run_traits.cast_scale)
		return true

	var target := priority if priority != null else find_nearest_enemy(reach, aim, jinwoo_combat != null)
	if target == null and not mouse_aim:
		return false

	if abilities.kind == Characters.Kind.NAZUNA:
		if player.dash_left > 0.0 or (player.is_playing_special_animation and player.animated_sprite.animation == &"bat_swarm"):
			return false
		cast_nazuna_slash(target, aim)
		return true
	var spell_target := mouse_target if mouse_aim else target
	if abilities.kind == Characters.Kind.GOJO:
		cast_gojo_volley(spell_target, aim, priority != null)
		return true

	var direction := aim if mouse_aim else player.global_position.direction_to(target.global_position)
	if abilities.kind == Characters.Kind.MARIN:
		if player.animated_sprite.animation == &"showcase" and player.animated_sprite.is_playing():
			return false
		cast_marin_needles(direction, spell_target, not mouse_aim, priority != null)
		return true
	if jinwoo_combat != null:
		if player.animated_sprite.animation == &"raise" and player.animated_sprite.is_playing():
			return false
		cast_jinwoo_blade(direction, priority)
		return true
	if abilities.kind in [Characters.Kind.RAM, Characters.Kind.FRIEREN, Characters.Kind.CAPRI]:
		if player.animated_sprite.animation == &"overload" and player.animated_sprite.is_playing():
			return false
		cast_staff_spell(direction, spell_target, not mouse_aim, priority != null)
		return true
	var power := 1.0
	if abilities.kind in [Characters.Kind.ARCANIST, Characters.Kind.ICE]:
		play_staff_cast(direction, autoattack_playback_speed())
		power = 0.92 if abilities.kind == Characters.Kind.ICE else 1.0
	var total_projectiles := clampi(projectile_count, 1, MAX_PROJECTILES)
	for index in range(total_projectiles):
		var offset := float(index) - float(total_projectiles - 1) * 0.5
		spawn_spell(direction.rotated(deg_to_rad(8.0) * offset), power, -1, Characters.GojoSpell.BLUE, 1.0, spell_target, priority != null and index == total_projectiles / 2)
	return true


func next_trial_mage(reach: float) -> Node2D:
	if not quest_active or current_quest_index != 2:
		return null
	mage_attack_index = (mage_attack_index + 1) % 3
	if mage_attack_index != 0:
		return null
	var nearest: Node2D
	var best := reach * reach
	for mage: Node2D in get_tree().get_nodes_in_group("quest_mobs"):
		var distance := mage.global_position.distance_squared_to(player.global_position)
		if not mage.is_queued_for_deletion() and distance <= best:
			best = distance
			nearest = mage
	return nearest


func cast_jinwoo_blade(direction: Vector2, priority: Node2D = null) -> void:
	if player.animated_sprite.animation == &"raise" and player.animated_sprite.is_playing():
		return
	if direction.is_zero_approx():
		direction = Vector2.LEFT if player.animated_sprite.flip_h else Vector2.RIGHT
	if absf(direction.x) > 0.01:
		player.animated_sprite.flip_h = direction.x < 0.0
	var damage := spell_damage(0.90)
	var playback := autoattack_playback_speed()
	player.play_special_animation("attack", playback)
	await get_tree().create_timer(0.15 / playback, false, true).timeout
	if not player.is_dead and player.animated_sprite.animation == &"attack":
		if is_instance_valid(priority) and not priority.is_queued_for_deletion():
			direction = player.global_position.direction_to(priority.global_position)
		jinwoo_combat.slash(direction, current_attack_range(), damage)


func shadow_command_radius() -> float:
	return minf(JinwooCombat.MAX_COMMAND_REACH, JinwooCombat.COMMAND_REACH * (1.0 + (attack_range_multiplier - 1.0) * 0.40))


func try_raise_shadows() -> float:
	var raised := jinwoo_combat.raise_shadows(shadow_command_radius(), ultimate_damage(0.72))
	if raised == 0:
		return 0.0
	player.play_special_animation("raise")
	return JinwooCombat.SHADOW_DURATION


func cast_marin_needles(direction: Vector2, target: Node2D = null, track_target := true, guided := false) -> void:
	if player.animated_sprite.animation == &"showcase" and player.animated_sprite.is_playing():
		return
	if direction.is_zero_approx():
		direction = Vector2.LEFT if player.animated_sprite.flip_h else Vector2.RIGHT
	var damage := spell_damage(0.86)
	var playback := autoattack_playback_speed()
	play_staff_cast(direction, playback)
	await get_tree().create_timer(0.16 / playback, false, true).timeout
	if player.is_dead or player.animated_sprite.animation != &"cast":
		return
	var count := clampi(projectile_count, 1, MAX_PROJECTILES)
	var layers := 2 if abilities.effect_left > 0.0 else 1
	var trajectory := SpellTrajectory.new(player, target)
	if track_target and is_instance_valid(target) and not target.is_queued_for_deletion():
		var heading := player.global_position.direction_to(target.global_position)
		if not heading.is_zero_approx():
			direction = heading
	for index in range(count):
		var offset := float(index) - float(count - 1) * 0.5
		var heading := direction.rotated(deg_to_rad(11.0) * offset)
		marin_threadwork.shoot(player.global_position + heading * 13.0, heading, current_attack_range(), projectile_speed_multiplier, damage, layers, trajectory, target if guided and index == count / 2 and is_instance_valid(target) else null)


func cast_marin_showcase() -> void:
	player.play_special_animation("showcase")
	marin_threadwork.showcase(player.global_position, 1.0 + (attack_range_multiplier - 1.0) * 0.5, ultimate_damage(2.05))


func spawn_longinus(direction: Vector2, target: Node2D = null, cast_scale := 1.0) -> void:
	if player.get("is_dead"):
		return
	var count := clampi(projectile_count, 1, MAX_PROJECTILES)
	for index in range(count):
		var spear := LonginusSpear.new()
		var fan := (float(index) - float(count - 1) * 0.5) * deg_to_rad(7.0)
		spear.direction = direction.rotated(fan)
		spear.trajectory = SpellTrajectory.new(player, target)
		spear.damage = spell_damage(LonginusSpear.BASE_DAMAGE / BASE_DAMAGE * abilities.eva.attack_power() * cast_scale)
		spear.speed *= projectile_speed_multiplier
		spear.width_scale = minf(attack_range_multiplier, 1.65) * artifact_area_scale
		spear.beast = abilities.eva.is_beast()
		spear.minimum_pierce = 0.62 if hero_trial_perk else 0.50
		spear.followthrough = spear_followthrough
		spear.trail_power = 0.17 if hero_boss_perk else 0.13
		spear.position = to_local(player.global_position)
		add_child(spear)


func play_staff_cast(direction: Vector2, playback_speed: float = 1.0) -> void:
	if absf(direction.x) > 0.01:
		player.animated_sprite.flip_h = direction.x < 0.0
	player.play_special_animation("cast", playback_speed)


func cast_staff_spell(direction: Vector2, target: Node2D = null, track_target := true, guided := false) -> void:
	if player.animated_sprite.animation == &"overload" and player.animated_sprite.is_playing():
		return
	if direction.is_zero_approx():
		direction = Vector2.LEFT if player.animated_sprite.flip_h else Vector2.RIGHT
	var cast_scale := run_traits.cast_scale
	var playback_speed := autoattack_playback_speed()
	var extra_cast := run_traits.repeating_cast
	play_staff_cast(direction, playback_speed)
	await get_tree().create_timer(2.0 / (13.0 * playback_speed), false, true).timeout
	if player.is_dead or player.animated_sprite.animation != &"cast":
		return
	if track_target and is_instance_valid(target) and not target.is_queued_for_deletion():
		var heading := player.global_position.direction_to(target.global_position)
		if not heading.is_zero_approx():
			direction = heading
	if abilities.kind == Characters.Kind.FRIEREN:
		cast_zoltraak(direction, target, guided, cast_scale)
		return
	var count := clampi(projectile_count, 1, MAX_PROJECTILES)
	for index in range(count):
		var spread := (float(index) - float(count - 1) * 0.5) * deg_to_rad(8.0)
		spawn_spell(direction.rotated(spread), cast_scale, -1, Characters.GojoSpell.BLUE, 1.0, target, guided and index == count / 2, 0.0, extra_cast)


func find_capri_overload_target() -> Vector2:
	var origin := player.global_position
	var reach := current_attack_range(true)
	var center := origin
	if GameSettings.current_aim_mode() == GameSettings.AimMode.AUTO:
		var nearest := find_nearest_enemy(reach)
		if nearest == null:
			return Vector2.INF
		center = nearest.global_position
		var closest_trace := reach * reach
		for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
			var distance := origin.distance_squared_to(enemy.global_position)
			if not enemy.is_queued_for_deletion() and distance <= closest_trace and CapriTrace.get_mark(enemy) != null:
				closest_trace = distance
				center = enemy.global_position
	else:
		center += (get_global_mouse_position() - origin).limit_length(reach)
		center += (get_global_mouse_position() - origin).limit_length(reach)
	return center


func release_capri_overload() -> bool:
	var target := capri_ultimate_target
	capri_ultimate_target = Vector2.INF
	return cast_capri_overload(target)


func cast_capri_overload(center: Vector2 = Vector2.INF) -> bool:
	if center == Vector2.INF:
		center = find_capri_overload_target()
	if center == Vector2.INF:
		return false
	var direction := player.global_position.direction_to(center)
	if absf(direction.x) > 0.01:
		player.animated_sprite.flip_h = direction.x < 0.0
	player.play_special_animation("overload")
	var radius := CAPRI_PULSE_RADIUS * capri_overload_scale * sqrt(attack_range_multiplier)
	var pulse := CapriVisual.new()
	pulse.radius = radius
	pulse.position = to_local(center)
	add_child(pulse)
	var targets: Array[Node2D] = []
	var detonations := PackedVector2Array()
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_queued_for_deletion():
			continue
		targets.append(enemy)
		var trace := CapriTrace.get_mark(enemy)
		if center.distance_squared_to(enemy.global_position) <= radius * radius and trace != null:
			detonations.append(enemy.global_position)
			trace.queue_free()
	for point in detonations:
		var burst := CapriVisual.new()
		burst.burst = true
		burst.radius = 54.0
		burst.position = to_local(point)
		add_child(burst)
	for enemy in targets:
		var power := 1.0 if center.distance_squared_to(enemy.global_position) <= radius * radius else 0.0
		var hits := 0
		for point in detonations:
			if point.distance_squared_to(enemy.global_position) <= 61.0 * 61.0:
				hits += 1
		power += minf(0.96, hits * 0.48)
		if power > 0.0 and not enemy.is_queued_for_deletion():
			enemy.call("take_damage", ultimate_damage(1.88 * power))
	return true


func cast_ram_gale() -> void:
	var direction := Vector2.LEFT if player.animated_sprite.flip_h else Vector2.RIGHT
	play_staff_cast(direction)
	var gale := RamGale.new()
	gale.caster = player
	gale.damage = ultimate_damage(1.05)
	gale.reach *= attack_range_multiplier
	add_child(gale)
	player.player_died.connect(gale.queue_free, CONNECT_ONE_SHOT)


func cast_zoltraak(direction: Vector2, target: Node2D = null, guided := false, cast_scale := 1.0) -> void:
	var origin := player.global_position
	const MUZZLE_REACH := 16.0
	var reach := current_attack_range() - MUZZLE_REACH
	var trajectory := SpellTrajectory.new(player, target)
	var enemies := get_tree().get_nodes_in_group("enemies")
	var targets: Dictionary[Node2D, bool] = {}
	var count := clampi(projectile_count, 1, MAX_PROJECTILES)
	for index in range(count):
		var spread := (float(index) - float(count - 1) * 0.5) * deg_to_rad(7.0)
		var ray := direction.rotated(spread)
		var muzzle := origin + ray * MUZZLE_REACH
		var end := muzzle + ray * reach
		var contacts: Array[Node2D] = []
		for enemy: Node2D in enemies:
			if enemy.is_queued_for_deletion():
				continue
			var hitbox := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
			var center := hitbox.global_position if hitbox != null else enemy.global_position
			var nearest := Geometry2D.get_closest_point_to_segment(center, muzzle, end)
			var hit_radius := 11.0 * beam_width_multiplier * artifact_area_scale + abilities.enemy_contact_radius(hitbox)
			if center.distance_squared_to(nearest) <= hit_radius * hit_radius:
				contacts.append(enemy)
		contacts.sort_custom(func(a: Node2D, b: Node2D) -> bool:
			return (a.global_position - muzzle).dot(ray) < (b.global_position - muzzle).dot(ray)
		)
		if guided and index == count / 2 and is_instance_valid(target) and not target.is_queued_for_deletion() and origin.distance_to(target.global_position) <= current_attack_range():
			contacts.erase(target)
			contacts.push_front(target)
		var beam := ZoltraakBeam.new()
		beam.position = to_local(muzzle + trajectory.offset_at(MUZZLE_REACH))
		beam.rotation = ray.angle()
		beam.length = reach
		beam.muzzle_distance = MUZZLE_REACH
		beam.trajectory = trajectory
		beam.width_scale = beam_width_multiplier * artifact_area_scale
		for hit_index in range(mini(contacts.size(), zoltraak_limit())):
			var contact := contacts[hit_index]
			targets[contact] = true
			beam.strikes.append(clampf((contact.global_position - muzzle).dot(ray), 0.0, reach))
		if beam.strikes.size() == zoltraak_limit():
			beam.length = minf(beam.length, float(Array(beam.strikes).max()) + 19.0)
		add_child(beam)
	for enemy in targets:
		enemy.call("take_damage", spell_damage(1.16 * cast_scale))


func zoltraak_limit() -> int:
	return ZOLTRAAK_LIMIT + int(hero_trial_perk)


func cast_flower_field() -> void:
	var direction := Vector2.LEFT if player.animated_sprite.flip_h else Vector2.RIGHT
	play_staff_cast(direction)
	if is_instance_valid(active_flower_field):
		active_flower_field.queue_free()
	var field := FlowerField.new()
	active_flower_field = field
	field.caster = player
	field.heal_per_second = (FlowerField.HEAL_PER_SECOND + (2.0 if hero_boss_perk else 0.0)) * abilities.ultimate_power_scale
	field.position = to_local(player.global_position)
	add_child(field)
	player.player_died.connect(field.queue_free, CONNECT_ONE_SHOT)
	abilities.effect_left = FlowerField.DURATION


func cast_gojo_volley(target: Node2D, aim: Vector2 = Vector2.ZERO, guided := false) -> void:
	var direction := gojo_cast_direction(target, aim)
	var variant := Characters.GojoSpell.RED if gojo_next_red else Characters.GojoSpell.BLUE
	gojo_next_red = not gojo_next_red
	var count := clampi(projectile_count, 1, MAX_PROJECTILES)
	for index in range(count):
		var spread := (float(index) - float(count - 1) * 0.5) * deg_to_rad(8.0)
		spawn_spell(direction.rotated(spread), 1.12 if variant == Characters.GojoSpell.RED else 0.94, Characters.Kind.GOJO, variant, 1.0, target, guided and index == count / 2)


func show_classic_ultimate() -> void:
	if is_instance_valid(classic_cut_in) or player.is_dead or run_results_open:
		return
	if not GameSettings.values["ultimate_cut_ins"]:
		abilities.release_classic_ultimate()
		return
	classic_cut_in = ClassicUltimateCutIn.new()
	classic_cut_in.name = "ClassicUltimateCutIn"
	classic_cut_in.kind = abilities.kind
	classic_cut_in.flashes_enabled = GameSettings.values["screen_flashes"]
	classic_cut_in.finished.connect(abilities.release_classic_ultimate, CONNECT_ONE_SHOT)
	hud_canvas.add_child(classic_cut_in)
	hud_canvas.move_child(classic_cut_in, 0)
	classic_cut_in.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func cancel_classic_ultimate() -> void:
	if is_instance_valid(classic_cut_in):
		classic_cut_in.hide()
		classic_cut_in.set_process(false)
		classic_cut_in.queue_free()


func show_experimental_ultimate() -> void:
	if is_instance_valid(experimental_cut_in) or player.is_dead or run_results_open:
		return
	if not GameSettings.values["ultimate_cut_ins"]:
		abilities.release_experimental_ultimate()
		return
	experimental_cut_in = ExperimentalUltimateCutIn.new()
	experimental_cut_in.name = "ExperimentalUltimateCutIn"
	experimental_cut_in.kind = abilities.kind
	experimental_cut_in.flashes_enabled = GameSettings.values["screen_flashes"]
	experimental_cut_in.finished.connect(abilities.release_experimental_ultimate, CONNECT_ONE_SHOT)
	hud_canvas.add_child(experimental_cut_in)
	hud_canvas.move_child(experimental_cut_in, 0)
	experimental_cut_in.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func cancel_experimental_ultimate() -> void:
	if is_instance_valid(experimental_cut_in):
		experimental_cut_in.hide()
		experimental_cut_in.set_process(false)
		experimental_cut_in.queue_free()


func cast_gojo_purple() -> void:
	if is_instance_valid(gojo_cut_in) or player.is_dead or run_results_open:
		return
	if not GameSettings.values["ultimate_cut_ins"]:
		release_gojo_purple()
		return
	gojo_cut_in = GojoDomainCutIn.new()
	gojo_cut_in.name = "GojoDomainCutIn"
	gojo_cut_in.flashes_enabled = GameSettings.values["screen_flashes"]
	gojo_cut_in.finished.connect(release_gojo_purple, CONNECT_ONE_SHOT)
	hud_canvas.add_child(gojo_cut_in)
	hud_canvas.move_child(gojo_cut_in, 0)
	gojo_cut_in.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func release_gojo_purple() -> void:
	if player.is_dead or run_results_open:
		return
	on_vow_ability()
	var target := find_nearest_enemy(current_attack_range(true) * 1.55)
	var direction := gojo_cast_direction(target)
	var projectile = spawn_spell(direction, 4.25 * abilities.ultimate_power_scale, Characters.Kind.GOJO, Characters.GojoSpell.PURPLE, 1.55, target, false, 0.0, false, true)
	projectile.purple_detonated.connect(on_boss_impact.bind(7.0))
	on_boss_impact(player.global_position, 4.0)


func cancel_gojo_cut_in() -> void:
	if is_instance_valid(gojo_cut_in):
		gojo_cut_in.hide()
		gojo_cut_in.set_process(false)
		gojo_cut_in.queue_free()


func gojo_cast_direction(target: Node2D, aim: Vector2 = Vector2.ZERO) -> Vector2:
	var direction := Vector2.LEFT if player.animated_sprite.flip_h else Vector2.RIGHT
	if not aim.is_zero_approx():
		direction = aim
	elif target != null:
		var to_target := player.global_position.direction_to(target.global_position)
		if not to_target.is_zero_approx():
			direction = to_target
	if absf(direction.x) > 0.01:
		player.animated_sprite.flip_h = direction.x < 0.0
	player.play_special_animation("cast")
	return direction


func cast_nazuna_slash(target: Node2D, aim: Vector2 = Vector2.ZERO) -> void:
	if player.dash_left > 0.0 or (player.is_playing_special_animation and player.animated_sprite.animation == &"bat_swarm"):
		return

	var reach := current_attack_range()
	var origin := player.global_position
	var distance := origin.distance_to(target.global_position) if target != null else INF
	var direction := aim if not aim.is_zero_approx() else origin.direction_to(target.global_position)
	if direction.is_zero_approx():
		direction = Vector2.LEFT if player.animated_sprite.flip_h else Vector2.RIGHT
	if absf(direction.x) > 0.01:
		player.animated_sprite.flip_h = direction.x < 0.0
	var biting := distance <= 55.0
	player.play_special_animation("attack_bite" if biting else "attack_slash")
	abilities.show_nazuna_slash(direction, reach, nazuna_double_slash)
	if biting:
		if run_traits.cast_scale >= 0.8:
			player.restore_health(5.0 if hero_trial_perk else 3.0)

	var cone_edge := cos(CharacterAbility.NAZUNA_SLASH_HALF_ANGLE)
	for enemy: Node2D in get_tree().get_nodes_in_group("enemies"):
		if enemy.is_queued_for_deletion():
			continue
		var offset := enemy.global_position - origin
		if offset.length_squared() > reach * reach:
			continue
		var alignment := direction.dot(offset.normalized())
		var hit_front := offset.is_zero_approx() or alignment >= cone_edge
		var hit_rear := nazuna_double_slash and alignment <= -cone_edge
		if hit_front or hit_rear:
			var power := nazuna_splash_power
			if enemy == target:
				power = 1.5 if biting else 1.33
			enemy.call("take_damage", spell_damage(power))


func cast_rem_spin(aim: Vector2 = Vector2.ZERO) -> bool:
	var reach := current_attack_range()
	var direction := aim
	if aim.is_zero_approx():
		var target_center := abilities.find_rem_target_center(reach)
		if target_center == Vector2.INF:
			return false
		direction = player.global_position.direction_to(target_center)
	if direction.is_zero_approx():
		direction = Vector2.LEFT if player.animated_sprite.flip_h else Vector2.RIGHT
	abilities.start_rem_spin(direction, reach, spell_damage(1.14), autoattack_playback_speed())
	return true


func has_sweep_attack() -> bool:
	return abilities.kind in [Characters.Kind.NAZUNA, Characters.Kind.REM, Characters.Kind.JINWOO]


func long_strike_bonus(distance: float) -> float:
	return LONG_STRIKE_MAX_BONUS * clampf(distance / maxf(1.0, effective_target_range()), 0.0, 1.0)


func effective_target_range() -> float:
	return EVA_TARGET_RANGE * attack_range_multiplier if abilities.eva != null else current_attack_range()


func long_strike_description() -> String:
	var weapon: String = ["Огненные шары", "Ледяные снаряды", "Молнии", "Руны", "Вампирские взмахи",
		"Удары булавой", "Синие и красные сферы", "Копья Лонгиния", "Ветряные лезвия",
		"Лучи Зольтраака", "Иглы", "Удары клинком", "Цифровые импульсы"][abilities.kind]
	return "%s наносят тем больше урона, чем дальше цель в момент попадания. Бонус плавно растёт до +%d%%." % [
		weapon, roundi(LONG_STRIKE_MAX_BONUS * 100.0),
	]


func current_attack_range(use_base_range := false, include_artifact := true) -> float:
	var base_reach := SPELL_RANGE
	match abilities.kind:
		Characters.Kind.NAZUNA:
			base_reach = NAZUNA_BASE_REACH + sweep_rank * SWEEP_REACH_STEP
		Characters.Kind.REM:
			base_reach = REM_BASE_REACH + sweep_rank * SWEEP_REACH_STEP
		Characters.Kind.RAM:
			base_reach = RAM_WIND_RANGE
		Characters.Kind.FRIEREN:
			base_reach = ZOLTRAAK_RANGE
		Characters.Kind.MARIN:
			base_reach = MARIN_RANGE
		Characters.Kind.JINWOO:
			return minf((JinwooCombat.BLADE_REACH + sweep_rank * SWEEP_REACH_STEP) * attack_range_multiplier * (artifact_area_scale if include_artifact else 1.0), JinwooCombat.MAX_BLADE_REACH)
		Characters.Kind.CAPRI:
			base_reach = CAPRI_RANGE
	var artifact_reach := artifact_area_scale if include_artifact and abilities.kind in [Characters.Kind.ICE, Characters.Kind.RUNES, Characters.Kind.RAM, Characters.Kind.MARIN, Characters.Kind.CAPRI, Characters.Kind.NAZUNA, Characters.Kind.REM] else 1.0
	return base_reach * attack_range_multiplier * (1.0 if use_base_range else float(RANGE_FACTORS.get(abilities.kind, 1.0)) * artifact_reach)


func cast_rune_autoattack(angle: float, priority: Node2D, extra_power := 1.0) -> void:
	var count := rune_count
	var spiral := rune_spiral_rank
	var delayed_scale := run_traits.cast_scale
	cast_rune_volley(0.67 * extra_power, angle, priority, spiral, count)
	for index in range(rune_echo_rank):
		await get_tree().create_timer(0.15, false, true).timeout
		if player.is_dead or run_results_open:
			return
		var offset := TAU * (index + 1.0) / (count * 3.0)
		var power := 0.45 if index == 0 else 0.30
		cast_rune_volley(0.67 * power * extra_power * delayed_scale, angle + offset, null, spiral, count)


func cast_rune_volley(power: float = 0.62, angle: float = 0.0, priority: Node2D = null, spiral_rank := 0, shot_count := 0, ability_cast := false) -> void:
	var count := rune_count if shot_count == 0 else shot_count
	var curve: float = [0.0, 0.52, 0.86][clampi(spiral_rank, 0, 2)]
	for index in range(count):
		var heading := Vector2.from_angle(angle + TAU * index / count)
		var guided := is_instance_valid(priority) and index == 0
		spawn_spell(heading, power * rune_damage_scale, -1, Characters.GojoSpell.BLUE, 1.0, priority if guided else null, guided, curve, false, ability_cast)


func cast_fire_cataclysm() -> void:
	for shot in range(5):
		if player.is_dead or run_results_open:
			return
		var foe := find_nearest_enemy(current_attack_range(true) * 1.25)
		var aim := player.global_position.direction_to(foe.global_position) if foe != null else Vector2.RIGHT.rotated(shot * TAU / 5.0)
		var ball = spawn_spell(aim, 1.85 * abilities.ultimate_power_scale, Characters.Kind.ARCANIST, Characters.GojoSpell.BLUE, 1.25, foe, false, 0.0, false, true)
		ball.cinder_radius *= 1.60
		ball.cinder_power = maxf(ball.cinder_power, 0.43)
		await get_tree().create_timer(0.14, false).timeout


func cast_rune_ability() -> void:
	cast_rune_volley(1.25 * abilities.ultimate_power_scale, 0.0, null, 0, 0, true)


func cast_lightning_strikes(enemies: Array[Node], cursor: Vector2 = Vector2.INF, priority: Node2D = null) -> void:
	var manual := cursor != Vector2.INF
	var center := player.global_position
	var impact_point := center + (cursor - center).limit_length(current_attack_range()) if manual else center
	var targets: Array[Node2D] = []
	for enemy: Node2D in enemies:
		if not enemy.is_queued_for_deletion() and player.global_position.distance_to(enemy.global_position) <= current_attack_range():
			targets.append(enemy)
	targets.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return impact_point.distance_squared_to(a.global_position) < impact_point.distance_squared_to(b.global_position)
	)

	if priority != null and targets.has(priority):
		targets.erase(priority)
		targets.push_front(priority)
	var splash_radius := 88.0 * projectile_speed_multiplier * thunder_vow_area * artifact_area_scale
	var hit_power := {}
	var strike_count := mini(projectile_count, targets.size() + int(manual))
	for index in range(strike_count):
		var target: Node2D = null if manual and index == 0 else targets[index - int(manual)]
		var at := impact_point if target == null else target.global_position
		var impact := LightningImpact.new()
		impact.position = to_local(at)
		if target != null:
			impact.bolt_end = SpellTrajectory.body_center(target) - at
		impact.radius = splash_radius
		add_child(impact)
		for enemy: Node2D in enemies:
			if not enemy.is_queued_for_deletion() and enemy.global_position.distance_to(at) <= splash_radius:
				var power := 1.0 if enemy == target or enemy.global_position.distance_squared_to(at) <= 24.0 * 24.0 else (0.65 if hero_trial_perk else 0.50)
				hit_power[enemy] = maxf(hit_power.get(enemy, 0.0), power)

	if strike_count > 0 and not run_traits.repeating_cast and evolutions.weapon in ["thunder_cascade", "sky_wrath"]:
		var first := impact_point if manual else targets[0].global_position
		if evolutions.weapon == "sky_wrath" and not run_traits.active("sky_wrath"):
			run_traits.arm("sky_wrath", 2.5)
			var blast := LightningImpact.new()
			blast.position = to_local(first)
			blast.radius = splash_radius * 1.45
			BuildFeedback.flash(self, first + Vector2(0, -64), 5, 158.0, 0.34)
			add_child(blast)
			for enemy: Node2D in enemies:
				if not enemy.is_queued_for_deletion() and first.distance_squared_to(enemy.global_position) <= blast.radius ** 2:
					hit_power[enemy] = hit_power.get(enemy, 0.0) + 0.85
		elif evolutions.weapon == "thunder_cascade":
			var visited: Array[Node2D] = []
			if not manual:
				visited.append(targets[0])
			for jump in range(3):
				var link: Node2D = null
				var distance := 145.0 ** 2
				for enemy: Node2D in enemies:
					var gap := first.distance_squared_to(enemy.global_position)
					if gap < distance and enemy not in visited and not enemy.is_queued_for_deletion():
						link = enemy
						distance = gap
				if link == null:
					break
				visited.append(link)
				var arc := Line2D.new()
				arc.width = 3.0
				arc.default_color = Color("#B9E8FF")
				arc.z_index = 4
				arc.points = PackedVector2Array([to_local(first), to_local((first + link.global_position) * 0.5 + Vector2(10, -24)), to_local(SpellTrajectory.body_center(link))])
				add_child(arc)
				var fade := create_tween()
				fade.tween_property(arc, "modulate:a", 0.0, 0.24)
				fade.tween_callback(arc.queue_free)
				hit_power[link] = hit_power.get(link, 0.0) + 0.58 * pow(0.75, jump)
				first = link.global_position
	for enemy: Node2D in hit_power:
		enemy.call("take_damage", spell_damage(hit_power[enemy]))


func ultimate_damage(power: float) -> float:
	return spell_damage(power * abilities.ultimate_power_scale, false)


func spell_damage(power: float, uses_artifact := true) -> float:
	var chest_bonus := 1.0
	if player.health >= player.max_health * 0.75 or build_ranks["power"] == MAX_BUILD_RANK:
		chest_bonus += 0.12 * float(build_ranks["power"])
	if player.health < player.max_health * 0.60 and has_build_synergy("power", "vitality"):
		chest_bonus *= 1.22
	if player.health < player.max_health * 0.5 and run_traits.sigils.has("dusk"):
		chest_bonus *= 1.20
	if run_traits.owns("last_stand") and player.health < player.max_health * 0.35:
		chest_bonus *= 1.18
	return BASE_DAMAGE * damage_multiplier * power * event_spell_multiplier * chest_bonus * run_traits.cast_scale * (artifact_damage_scale if uses_artifact else 1.0)


func on_evolved_spell_impact(id: String, at: Vector2, direction: Vector2, damage: float, _primary: int) -> void:
	if player.is_dead or run_results_open:
		return
	if not run_traits.allow_combat_proc():
		return
	match id:
		"meteor_barrage", "phoenix_flame", "permafrost", "void_rift":
			if get_tree().get_node_count_in_group("evolved_spell_zones") >= 6:
				return
			if id == "meteor_barrage":
				BuildFeedback.meteor(self, at)
			var zone := EvolvedZone.new()
			zone.position = to_local(at)
			zone.radius = 60.0 * cinder_radius_scale if id == "meteor_barrage" else (42.0 if id == "permafrost" else 30.0)
			zone.ice = id == "permafrost"
			zone.art_slot = 2 if zone.ice else (8 if id == "void_rift" else 1)
			if not run_traits.active("evolved_impact_sound"):
				run_traits.arm("evolved_impact_sound", 0.35)
				BuildFeedback.play(self, "impact")
			zone.damage = damage * (0.26 if id == "meteor_barrage" else 0.15)
			zone.ground_pulse = cast_evolution_ground_pulse
			zone.delay = 0.28 if id == "meteor_barrage" else 0.0
			add_child(zone)
		"shard_apocalypse":
			if get_tree().get_node_count_in_group("evolved_shards") > 9:
				return
			for angle in [-0.65, 0.0, 0.65]:
				var fragment = spawn_spell(direction.rotated(angle), 0.26, Characters.Kind.ICE, Characters.GojoSpell.BLUE, 0.39)
				fragment.global_position = at + fragment.direction * 19.0
				fragment.damage = damage * 0.26
				fragment.ignore_body_id = _primary
				fragment.art_evolution_override = 3
				fragment.add_to_group("evolved_shards")


func spawn_spell(direction: Vector2, power: float, spell_kind: int = -1, variant: int = Characters.GojoSpell.BLUE, range_scale: float = 1.0, target: Node2D = null, guided := false, rune_curve := 0.0, extra_cast := false, ability_cast := false) -> Node2D:
	var projectile = FIREBALL_SCENE.instantiate()
	projectile.rune_curve = rune_curve
	projectile.direction = direction
	projectile.kind = abilities.kind if spell_kind < 0 else spell_kind
	projectile.gojo_spell = variant
	projectile.flashes_enabled = GameSettings.values["screen_flashes"]
	if spell_kind < 0 and not ability_cast:
		projectile.evolution = evolutions.weapon
		if not extra_cast and not run_traits.repeating_cast:
			projectile.evolution_impact = on_evolved_spell_impact
	if projectile.kind == abilities.kind:
		projectile.cinder_radius = 40.0 * cinder_radius_scale * (1.0 if ability_cast else artifact_area_scale)
		projectile.cinder_power = 0.30 if hero_trial_perk else 0.14
		projectile.chill_time = 2.0 * ice_duration_scale
		projectile.chill_speed = 0.55
		if hero_trial_perk:
			if projectile.kind == Characters.Kind.ICE:
				projectile.chill_speed = 0.43
			elif projectile.kind == Characters.Kind.GOJO:
				projectile.chill_speed = 0.44
		projectile.red_radius_scale = red_radius_scale * artifact_area_scale
		projectile.purple_radius_scale = 1.40 if hero_boss_perk else 1.15
		projectile.trace_bonus = 0.30 if hero_trial_perk else 0.22
		projectile.wind_retention_bonus = 0.07 if hero_trial_perk else 0.0
	projectile.damage = spell_damage(power, not ability_cast)
	projectile.speed = BASE_SPEED * projectile_speed_multiplier
	if projectile.kind == Characters.Kind.CAPRI:
		projectile.speed *= 1.12
		projectile.capri_trace_duration = 5.0 * capri_trace_scale
	elif projectile.kind == Characters.Kind.GOJO:
		projectile.speed *= 1.12
	elif projectile.kind == Characters.Kind.RAM:
		projectile.speed *= 1.25
		projectile.wind_hits_left = ram_wind_pierce
	var reach := current_attack_range() if spell_kind < 0 or spell_kind == abilities.kind else SPELL_RANGE * attack_range_multiplier
	if ability_cast:
		reach = current_attack_range(true)
	var flight_range := reach * range_scale - 18.0
	projectile.lifetime = maxf(0.05, flight_range / projectile.speed)
	projectile.position = to_local(player.global_position + direction * 18.0)
	var valid_target := target if is_instance_valid(target) and not target.is_queued_for_deletion() else null
	projectile.trajectory = SpellTrajectory.new(player, valid_target)
	if guided and valid_target != null:
		projectile.guided_target_id = valid_target.get_instance_id()
		projectile.lifetime += 0.08
	add_child(projectile)
	return projectile


func find_nearest_enemy(max_distance: float = SPELL_RANGE, aim: Vector2 = Vector2.ZERO, use_hitbox: bool = false) -> Node2D:
	var nearest_enemy: Node2D = null
	var nearest_distance := max_distance

	var enemies := get_tree().get_nodes_in_group("enemies")

	for enemy in enemies:
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue

		var offset: Vector2 = enemy.global_position - player.global_position
		if not aim.is_zero_approx() and not offset.is_zero_approx() and aim.dot(offset.normalized()) < cos(CharacterAbility.NAZUNA_SLASH_HALF_ANGLE):
			continue
		var distance := offset.length()
		if use_hitbox:
			var hitbox := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
			distance = maxf(0.0, distance - abilities.enemy_contact_radius(hitbox))
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy

	return nearest_enemy


# --------------------------------------------------
# ОПЫТ И УРОВНИ
# --------------------------------------------------

func add_experience(amount: int) -> void:
	current_experience += amount

	update_experience_ui()
	check_level_up()


func check_level_up() -> void:
	if choice_overlay.visible or current_experience < experience_to_next_level:
		return

	current_experience -= experience_to_next_level
	player_level += 1
	if achievement_run:
		Achievements.record_max("level", player_level)

	experience_to_next_level = 5 * player_level

	update_experience_ui()
	if player_level == 2 and run_traits.origin.is_empty():
		show_origin_choices()
	else:
		show_upgrade_cards()


func update_experience_ui() -> void:
	level_label.text = "Уровень: " + str(player_level)

	experience_bar.max_value = experience_to_next_level
	experience_bar.value = current_experience


# --------------------------------------------------
# КАРТОЧКИ УЛУЧШЕНИЙ
# --------------------------------------------------

func show_origin_choices() -> void:
	open_choice("Первый обет", "Выбери стиль боя до конца забега.")
	for id in run_traits.draft(RunTraits.ORIGINS.keys(), 3):
		var origin: Dictionary = RunTraits.ORIGINS[id]
		add_choice_card({"id": id, "name": origin.name, "description": "%s\n\n%s" % [origin.effect, origin.direction], "icon_key": origin.icon}, choose_origin.bind(id), origin.color)
	reward_grid.get_child(0).grab_focus()


func choose_origin(id: String) -> void:
	if not RunTraits.ORIGINS.has(id) or not run_traits.origin.is_empty():
		return
	run_traits.origin = id
	match id:
		"glass":
			damage_multiplier *= 1.22
			var ratio: float = player.health / player.max_health
			player.max_health -= 12.0
			player.health = maxf(1.0, player.max_health * ratio)
			update_health_ui(player.health, player.max_health)
		"swift":
			cooldown_multiplier *= 0.85
			damage_multiplier *= 0.92
		"mystic":
			abilities.shorten_cooldown(0.80)
			player.incoming_damage_multiplier *= 1.06
		"warden":
			player.incoming_damage_multiplier *= 0.85
			player.move_speed *= 0.94
		"hunter":
			attack_range_multiplier *= 1.22
			cooldown_multiplier *= 1.05
		"harvester":
			damage_multiplier *= 0.92
	update_spell_interval()
	update_attack_range_hud()
	update_build_hud()
	finish_upgrade_choice()


func show_upgrade_cards() -> void:
	open_choice("Повышение уровня", "Уровень %d · Выбери одно улучшение" % player_level)

	var sweeping := has_sweep_attack()
	var weapon: String = {
		Characters.Kind.ARCANIST: "огненных шаров",
		Characters.Kind.ICE: "ледяных осколков",
		Characters.Kind.THUNDER: "ударов молнии",
		Characters.Kind.RUNES: "боевых рун",
		Characters.Kind.NAZUNA: "вампирских взмахов",
		Characters.Kind.REM: "ударов булавы",
		Characters.Kind.GOJO: "синих и красных сфер",
		Characters.Kind.EVA: "копья Лонгиния",
		Characters.Kind.RAM: "ветряных лезвий",
		Characters.Kind.FRIEREN: "Зольтраака",
		Characters.Kind.MARIN: "магических игл",
		Characters.Kind.JINWOO: "взмахов клинка",
		Characters.Kind.CAPRI: "цифровых импульсов",
	}.get(abilities.kind, "атак")
	var speed_description := "Интервал между основными атаками −%d%%"
	if abilities.eva != null:
		speed_description += ". Ева быстрее замахивается копьём."
	elif abilities.kind == Characters.Kind.REM:
		speed_description += ". Рем быстрее вращает булаву."
	var upgrades := [
		{"id": "damage", "name": "Сила %s" % weapon, "description": "Урон %s +%%d%%%%" % weapon},
		{"id": "cooldown", "name": "Скорость применения", "description": speed_description},
		{
			"id": "range",
			"name": "Широкое копьё" if abilities.eva != null else ("Длинный взмах" if sweeping else "Дальнобойные чары"),
			"description": "Ширина копья и радиус поиска цели +%d%%" if abilities.eva != null else ("Дальность взмаха +%d%%" if sweeping else "Дальность основных атак +%d%%"),
		},
	]
	if abilities.kind == Characters.Kind.REM:
		upgrades.append({"id": "flail_size", "name": "Тяжёлое звено", "description": "Размер булавы и её область контакта +%d%%"})
	elif abilities.kind == Characters.Kind.NAZUNA:
		upgrades.append({"id": "splash_power", "name": "Алый след", "description": "Урон взмаха по второстепенным целям +%d%%"})
	elif abilities.kind == Characters.Kind.FRIEREN:
		upgrades.append({"id": "beam_width", "name": "Широкий Зольтраак", "description": "Ширина луча Зольтраака +%d%%"})
	elif abilities.kind == Characters.Kind.MARIN:
		upgrades.append({"id": "marin_burst", "name": "Свободный крой", "description": "Радиус разрыва стежков +%d%%"})
	elif jinwoo_combat != null:
		upgrades.append({"id": "jinwoo_venom", "name": "Ядовитый клык", "description": "Урон яда за тик +%d%%"})
	elif abilities.kind == Characters.Kind.CAPRI:
		upgrades.append({"id": "capri_trace", "name": "Длинная трасса", "description": "Метка Капри держится на %d%% дольше."})
	else:
		var specialty: Array = HeroRewards.LEVEL[abilities.kind]
		if signature_bonus_limit(specialty[0]) > 0:
			upgrades.append({"id": specialty[0], "name": specialty[1], "description": specialty[2]})
	if jinwoo_combat != null and current_attack_range(false, false) >= JinwooCombat.MAX_BLADE_REACH:
		upgrades = upgrades.filter(func(upgrade: Dictionary) -> bool: return upgrade["id"] != "range")
	if crit_chance < CombatStats.MAX_CRIT_CHANCE - 0.0001:
		upgrades.append({"id": "crit_chance", "name": "Точное попадание", "description": "Шанс критического удара: %d%% → %d%%."})
	if crit_damage < CombatStats.MAX_CRIT_DAMAGE - 0.0001:
		upgrades.append({"id": "crit_damage", "name": "Разящий удар", "description": "Урон крита: %d%% → %d%% от обычного."})
	if cooldown_multiplier <= MIN_AUTOATTACK_COOLDOWN_SCALE:
		upgrades = upgrades.filter(func(upgrade: Dictionary) -> bool: return upgrade["id"] != "cooldown")
	if ultimate_upgrades < MAX_ULTIMATE_UPGRADES and can_upgrade_ultimate():
		var bonus_description := "Перезарядка особой способности −%d%%"
		if uses_berserk():
			bonus_description = "Длительность берсерка +%d%% (макс. 8 с)"
		upgrades.append({
			"id": "ultimate",
			"name": str(abilities.profile.get("ability", "Особая способность")),
			"description": bonus_description,
		})
	var signature_ids := ["flail_size", "splash_power", "beam_width", "marin_burst", "jinwoo_venom", "capri_trace"]
	if HeroRewards.LEVEL.has(abilities.kind):
		signature_ids.append(HeroRewards.LEVEL[abilities.kind][0])
	for entry in upgrades:
		entry["signature"] = entry.id in signature_ids
	for option in RunTraits.COMMON:
		if player_level < int(option[4]) or run_traits.rank(option[0]) >= int(option[5]):
			continue
		if option[0] == "projectile_speed" and (not uses_projectile_speed() or projectile_speed_multiplier > 1.80 / 1.08):
			continue
		upgrades.append({"id": option[0], "name": option[1], "description": option[2], "icon_key": option[3], "fixed": true})
	upgrades.append_array(run_traits.available_perks(player_level, run_trials))
	for card: Dictionary in upgrades:
		if card.id == "long_strike":
			card.description = long_strike_description()
		elif card.id == "experience":
			var rank := run_traits.rank("experience")
			card.description = "Доп. опыт с каждой пятой сферы: +%d → +%d ед." % [rank, rank + 1]
	var special := {}
	if not player.revive_spent and not player.revive_available and player_level >= 6 and randf() < 0.025:
		special = {"id": "second_chance", "name": "Второй шанс", "description": "Один раз за забег переживи смертельный удар. Восстановит 40% HP и даст 1,6 сек. защиты."}
	elif run_traits.rank("recovery") < 4 and player.health / player.max_health <= 0.40 and randf() < 0.38:
		special = {"id": "recovery", "name": "Запас жизни", "description": "Максимум здоровья +12 HP. Сразу восстанавливает 30 HP."}
	elif player_level >= 8 and randf() < 0.18:
		var bargains: Array[Dictionary] = []
		if not keeper_bargain:
			bargains.append({"id": "keeper_bargain", "name": "Осколки жизни", "description": "Ниже 50% HP каждая восьмая сфера лечит 4 HP. Урон атак −5%.", "icon_fallback": 5})
		if not precision_bargain:
			var penalty := "дальность основных атак" if abilities.eva == null else "ширина копья и радиус поиска цели"
			bargains.append({"id": "precision_bargain", "name": "Тесный круг", "description": "Урон атак +14%%, %s −10%%." % penalty, "icon_fallback": 0})
		if not bargains.is_empty():
			special = bargains.pick_random()
	var spell_offers := evolutions.spell_offers(abilities.kind, run_traits.purchases)
	var normal_slots := 3 - spell_offers.size() - int(not special.is_empty())
	var candidates: Array[Dictionary] = []
	for upgrade: Dictionary in upgrades:
		var rarity := roll_upgrade_rarity(randi_range(1, 100))
		var fixed: bool = upgrade.get("fixed", false)
		var bonus := 0 if fixed else level_bonus(upgrade.id, rarity["bonus"])
		if not fixed and bonus <= 0:
			continue
		var card := upgrade.duplicate()
		card["description"] = upgrade.description if fixed else describe_level_upgrade(upgrade, bonus)
		card["rarity"] = ("Редкое" if card.get("perk", false) else "Обычное") if fixed else rarity["name"]
		card["accent"] = (RunTraits.ORIGINS[run_traits.origin].color if card.get("perk", false) else Color("#B899E6")) if fixed else rarity["color"]
		card["bonus"] = bonus
		candidates.append(card)
	var drafted := 0
	for card: Dictionary in run_traits.draft_upgrades(candidates, normal_slots, player_level):
		drafted += 1
		add_choice_card(card, choose_upgrade.bind(card.id, card.bonus), card.accent)
	for id in spell_offers:
		add_choice_card(RunEvolutions.card(id, "Эволюция чар"), choose_upgrade.bind(id, 0), Color("#9BD4FF"))
	if drafted == 0 and special.is_empty() and spell_offers.is_empty():
		special = {"id": "recovery_only", "name": "Передышка", "description": "Восстанавливает 24 HP.", "icon_key": "regeneration"}
	if not special.is_empty():
		var legendary: bool = special["id"] == "second_chance"
		if not special.has("rarity"):
			special["rarity"] = "Легендарное" if legendary else "Редкое"
		add_choice_card(special, choose_upgrade.bind(special["id"], 0), Color("#FFC876") if legendary else Color("#79CFFF"))
	reward_grid.get_child(0).grab_focus()


func uses_projectile_speed() -> bool:
	return abilities.kind in [Characters.Kind.ARCANIST, Characters.Kind.ICE, Characters.Kind.RUNES,
		Characters.Kind.GOJO, Characters.Kind.EVA, Characters.Kind.RAM, Characters.Kind.MARIN, Characters.Kind.CAPRI]


func signature_bonus_limit(id: String) -> int:
	var bounds: Array = {
		"cinder_radius": [cinder_radius_scale, 2.0],
		"ice_hold": [ice_duration_scale, 1.90],
		"thunder_radius": [projectile_speed_multiplier, 1.80],
		"wind_speed": [projectile_speed_multiplier, 1.80],
		"rune_power": [rune_damage_scale, 1.65],
		"red_reach": [red_radius_scale, 1.90],
		"pierce_power": [spear_followthrough, 1.45],
	}.get(id, [])
	if bounds.is_empty():
		return 100
	return maxi(0, floori((float(bounds[1]) / float(bounds[0]) - 1.0) * 100.0 + 0.00001))


func level_bonus(id: String, rolled: int) -> int:
	var current := 1.0
	var maximum := 2.0
	match id:
		"crit_chance":
			return mini(ceili(rolled * 0.19), floori((CombatStats.MAX_CRIT_CHANCE - crit_chance) * 100.0 + 0.0001))
		"crit_damage":
			return mini(roundi(rolled * 0.78), floori((CombatStats.MAX_CRIT_DAMAGE - crit_damage) * 100.0 + 0.0001))
		"cooldown":
			return mini(roundi(rolled * 0.57), floori((1.0 - MIN_AUTOATTACK_COOLDOWN_SCALE / cooldown_multiplier) * 100.0 + 0.0001))
		"ultimate":
			if uses_berserk():
				return mini(roundi(rolled * 0.60), floori((abilities.eva.MAX_BERSERK_DURATION / abilities.eva.berserk_duration - 1.0) * 100.0 + 0.0001))
			return mini(roundi(rolled * 0.65), floori((1.0 - abilities.minimum_cooldown() / abilities.get_cooldown()) * 100.0 + 0.0001))
		"damage":
			current = damage_multiplier
			maximum = 4.25
		"range":
			current = attack_range_multiplier
			maximum = 2.10
			if jinwoo_combat != null:
				maximum = minf(maximum, current * JinwooCombat.MAX_BLADE_REACH / current_attack_range(false, false))
		"beam_width":
			current = beam_width_multiplier
		"marin_burst":
			current = marin_threadwork.burst_scale
		"jinwoo_venom":
			current = jinwoo_combat.venom_scale
		"capri_trace":
			current = capri_trace_scale
		"splash_power":
			current = nazuna_splash_power
		"flail_size":
			current = abilities.rem_flail_radius / CharacterAbility.REM_FLAIL_RADIUS
			maximum = minf(2.0, current_attack_range(false, false) * 0.45 / CharacterAbility.REM_FLAIL_RADIUS)
		_:
			return mini(roundi(rolled * 0.84), signature_bonus_limit(id))
	var diminishing := 1.0 - 0.72 * smoothstep(1.35, maximum, current)
	return mini(roundi(rolled * diminishing), floori((maximum / current - 1.0) * 100.0 + 0.0001))


func describe_level_upgrade(upgrade: Dictionary, bonus: int) -> String:
	var pattern: String = upgrade["description"]
	match upgrade["id"]:
		"crit_chance":
			return pattern % [roundi(crit_chance * 100.0), roundi(crit_chance * 100.0) + bonus]
		"crit_damage":
			return pattern % [roundi(crit_damage * 100.0), roundi(crit_damage * 100.0) + bonus]
	return pattern % bonus


func roll_upgrade_rarity(roll: int) -> Dictionary:
	var thresholds := Mastery.rarity_thresholds(int(mastery_ranks.get("luck", 0)))
	if roll <= thresholds.x:
		return {"name": "Обычное", "bonus": randi_range(6, 8), "color": Color("#BA98D4")}
	if roll <= thresholds.y:
		return {"name": "Редкое", "bonus": randi_range(9, 12), "color": Color("#79CFFF")}
	if roll <= thresholds.z:
		return {"name": "Эпическое", "bonus": randi_range(13, 17), "color": Color("#D08AF4")}
	return {"name": "Легендарное", "bonus": randi_range(18, 24), "color": Color("#FFC876")}


func open_choice(title: String, description: String) -> void:
	reward_committed = false
	choice_category = title
	for child in card_container.get_children():
		card_container.remove_child(child)
		child.queue_free()

	var heading := Label.new()
	heading.text = title.to_upper()
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("#F0E7FF"))
	heading.add_theme_font_override("font", SealFrame.TITLE_FONT)
	heading.add_theme_font_size_override("font_size", 34)
	card_container.add_child(heading)
	SealFrame.ornament(card_container)

	var subtitle := Label.new()
	subtitle.text = description
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_color_override("font_color", Color("#B9B8D1"))
	card_container.add_child(subtitle)

	reward_grid = HFlowContainer.new()
	reward_grid.alignment = FlowContainer.ALIGNMENT_CENTER
	reward_grid.add_theme_constant_override("h_separation", 24)
	reward_grid.add_theme_constant_override("v_separation", 26)
	card_container.add_child(reward_grid)
	reward_hint_label = Label.new()
	reward_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reward_hint_label.add_theme_font_size_override("font_size", 14)
	reward_hint_label.add_theme_color_override("font_color", Color("#E2CBF5"))
	card_container.add_child(reward_hint_label)
	fit_reward_grid()

	get_tree().paused = true
	choice_overlay.show()


func fit_reward_grid() -> void:
	if not is_instance_valid(reward_grid):
		return
	var available := get_viewport_rect().size.x
	var space := maxf(145.0, available - 96.0)
	var gap := 24.0
	update_reward_hint()
	var columns := clampi(floori((space + gap) / (214.0 + gap)), 1, 3)
	columns = mini(columns, maxi(1, reward_grid.get_child_count()))
	var width := clampf(floorf((space - gap * (columns - 1)) / columns), 145.0, 245.0)
	reward_grid.custom_minimum_size.x = width * columns + (columns - 1) * gap
	for button in reward_grid.get_children():
		button.custom_minimum_size.x = width


func update_reward_hint() -> void:
	if is_instance_valid(reward_hint_label) and is_instance_valid(reward_grid):
		reward_hint_label.text = GameSettings.reward_hint(clampi(reward_grid.get_child_count(), 1, 3))
		for card in reward_grid.get_children():
			var key := card.get_node_or_null("CardShortcut") as Label
			if key != null:
				key.visible = GameSettings.active_pad < 0


func add_choice_card(choice: Dictionary, action: Callable, accent: Color) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(245, 280)
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.accessibility_name = choice["name"]
	button.accessibility_description = choice["description"]
	button.set_meta(&"audio_cue", &"")
	button.pressed.connect(func() -> void:
		if reward_committed or not choice_overlay.visible:
			return
		reward_committed = true
		ArcaneAudio.play_ui(&"ui_confirm", 3)
		selected_cards[choice_category] = int(selected_cards.get(choice_category, 0)) + 1
		action.call()
	)
	reward_grid.add_child(button)
	var shortcut := Label.new()
	shortcut.name = "CardShortcut"
	shortcut.text = str(button.get_index() + 1)
	shortcut.position = Vector2(15, 11)
	shortcut.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shortcut.add_theme_color_override("font_color", accent)
	button.add_child(shortcut)
	SealFrame.dress_reward(button, accent, choice.get("rarity", "") == "Легендарное")

	var text_column := VBoxContainer.new()
	text_column.alignment = BoxContainer.ALIGNMENT_BEGIN
	text_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_column.add_theme_constant_override("separation", 5)
	button.add_child(text_column)
	text_column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 19)
	text_column.offset_top = 29
	text_column.offset_bottom = -24

	var icon := TextureRect.new()
	icon.name = "ChoiceIcon"
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = EventArt.icon(19) if choice.id == "trial_dodge" else BuildArt.icon(choice.id)
	if icon.texture == null:
		icon.texture = SealIcons.reward(choice.get("icon_key", choice.get("id", "")), choice.get("icon_fallback", 12))
	else:
		var art_material := ShaderMaterial.new()
		art_material.shader = BUILD_ICON_ALPHA
		icon.material = art_material
	icon.custom_minimum_size = Vector2(66, 66)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_column.add_child(icon)

	var name_label := Label.new()
	name_label.text = choice["name"]
	name_label.custom_minimum_size.y = 52
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_override("font", SealFrame.TITLE_FONT)
	name_label.add_theme_font_size_override("font_size", 20)
	name_label.add_theme_color_override("font_color", Color("#F0E7FF"))
	text_column.add_child(name_label)

	SealFrame.ornament(text_column)
	if choice.has("rarity"):
		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var badge_style := StyleBoxFlat.new()
		badge_style.bg_color = Color(accent.darkened(0.55), 0.46)
		badge_style.set_border_width_all(1)
		badge_style.border_color = Color(accent, 0.48)
		badge_style.content_margin_left = 12
		badge_style.content_margin_right = 12
		badge.add_theme_stylebox_override("panel", badge_style)
		text_column.add_child(badge)
		var rarity := Label.new()
		rarity.text = choice["rarity"]
		rarity.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rarity.add_theme_font_size_override("font_size", 14)
		rarity.add_theme_color_override("font_color", accent.lightened(0.26))
		badge.add_child(rarity)

	if run_traits.belongs(choice.id) and RunTraits.ORIGINS.has(run_traits.origin):
		var affinity := Label.new()
		affinity.name = "OriginSynergy"
		affinity.text = "Синергия обета"
		affinity.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		affinity.add_theme_font_size_override("font_size", 14)
		var vow_color: Color = RunTraits.ORIGINS[run_traits.origin].color
		affinity.add_theme_color_override("font_color", vow_color)
		text_column.add_child(affinity)

	var detail := Label.new()
	detail.text = choice["description"]
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 15)
	detail.add_theme_color_override("font_color", Color("#D4C7E2"))
	text_column.add_child(detail)

	var fit_content := func() -> void:
		button.custom_minimum_size.y = maxf(280.0, text_column.get_combined_minimum_size().y + 60.0)
	text_column.minimum_size_changed.connect(fit_content)
	fit_content.call()
	fit_reward_grid()


func pick_card(index: int) -> void:
	if not choice_overlay.visible or not is_instance_valid(reward_grid) or index < 0 or index >= reward_grid.get_child_count():
		return
	var button := reward_grid.get_child(index) as Button
	if not button.disabled:
		button.pressed.emit()


func close_choice() -> void:
	choice_overlay.hide()
	get_tree().paused = false


func choose_upgrade(upgrade_id: String, percent: int) -> void:
	if RunEvolutions.DATA.has(upgrade_id):
		if upgrade_id not in evolutions.spell_offers(abilities.kind, run_traits.purchases):
			return
		evolutions.weapon = upgrade_id
		record_build_discovery(upgrade_id)
		update_build_hud()
		show_combat_feedback(RunEvolutions.DATA[upgrade_id][0])
		finish_upgrade_choice()
		return
	if run_traits.is_perk(upgrade_id) and not run_traits.available_perks(player_level, run_trials).any(
			func(option: Dictionary) -> bool: return option.id == upgrade_id):
		return
	run_traits.learn(upgrade_id)
	var bonus := percent / 100.0
	match upgrade_id:
		"crit_chance":
			crit_chance = minf(crit_chance + bonus, CombatStats.MAX_CRIT_CHANCE)
		"crit_damage":
			crit_damage = minf(crit_damage + bonus, CombatStats.MAX_CRIT_DAMAGE)
		"damage":
			damage_multiplier *= 1.0 + bonus

		"cooldown":
			cooldown_multiplier = maxf(MIN_AUTOATTACK_COOLDOWN_SCALE, cooldown_multiplier * (1.0 - bonus))
			update_spell_interval()

		"ultimate":
			if ultimate_upgrades < MAX_ULTIMATE_UPGRADES:
				ultimate_upgrades += 1
				upgrade_ultimate(bonus)
		"cinder_radius":
			cinder_radius_scale *= 1.0 + bonus
		"ice_hold":
			ice_duration_scale *= 1.0 + bonus
		"rune_power":
			rune_damage_scale *= 1.0 + bonus
		"red_reach":
			red_radius_scale *= 1.0 + bonus
		"pierce_power":
			spear_followthrough *= 1.0 + bonus
		"thunder_radius", "wind_speed":
			projectile_speed_multiplier *= 1.0 + bonus

		"range":
			attack_range_multiplier *= 1.0 + bonus
			update_attack_range_hud()
		"beam_width":
			beam_width_multiplier *= 1.0 + bonus
		"marin_burst":
			if marin_threadwork != null:
				marin_threadwork.burst_scale *= 1.0 + bonus
		"jinwoo_venom":
			if jinwoo_combat != null:
				jinwoo_combat.venom_scale *= 1.0 + bonus
		"capri_trace":
			capri_trace_scale *= 1.0 + bonus
		"recovery":
			player.max_health += 12.0
			player.restore_health(30.0)
		"recovery_only":
			player.restore_health(24.0)
		"second_chance":
			player.revive_available = true
			show_combat_feedback("Второй шанс · готов к срабатыванию")
		"keeper_bargain":
			keeper_bargain = true
			damage_multiplier *= 0.95
		"precision_bargain":
			precision_bargain = true
			damage_multiplier *= 1.14
			attack_range_multiplier *= 0.90
			update_attack_range_hud()
		"flail_size":
			abilities.rem_flail_radius = minf(abilities.rem_flail_radius * (1.0 + bonus), current_attack_range(false, false) * 0.45)
		"splash_power":
			nazuna_splash_power *= 1.0 + bonus
		"vitality":
			player.max_health += 8.0
			update_health_ui(player.health, player.max_health)
		"vow_guard":
			player.incoming_damage_multiplier *= 0.97
		"magnet":
			for orb in get_tree().get_nodes_in_group("experience_orbs"):
				orb.magnet_radius += 24.0
		"projectile_speed":
			projectile_speed_multiplier = minf(1.80, projectile_speed_multiplier * 1.08)
		"lethal_focus":
			damage_multiplier *= 1.14
			var limit: float = player.max_health * 0.93
			player.health *= 0.93
			player.max_health = limit
			update_health_ui(player.health, limit)
		"arcane_expansion":
			apply_vow_area_upgrade()

	update_build_hud()
	finish_upgrade_choice()


func uses_berserk() -> bool:
	return abilities.eva != null and abilities.eva.variant == Characters.EvaVariant.UNIT_01


func can_upgrade_ultimate() -> bool:
	if uses_berserk():
		return abilities.eva.berserk_duration < abilities.eva.MAX_BERSERK_DURATION
	return abilities.get_cooldown() > abilities.minimum_cooldown()


func upgrade_ultimate(bonus: float) -> void:
	if uses_berserk():
		abilities.eva.extend_berserk(1.0 + bonus)
	else:
		abilities.shorten_cooldown(1.0 - bonus)
	update_ability_hud(0.0)


# --------------------------------------------------
# НАГРАДЫ ЗА ИСПЫТАНИЯ
# --------------------------------------------------

func show_quest_reward_cards() -> bool:
	var available_rewards: Array[Dictionary] = []
	if run_traits.rank("trial_dodge") < TRIAL_DODGE_RANK_LIMIT and player.dodge_chance < CombatStats.MAX_DODGE_CHANCE - 0.0001:
		available_rewards.append({"id": "trial_dodge", "name": "След миража", "description":
			"Шанс уклонения от входящего урона: %d%% → %d%%." % [
				roundi(player.dodge_chance * 100.0),
				roundi(minf(player.dodge_chance + TRIAL_DODGE_BONUS, CombatStats.MAX_DODGE_CHANCE) * 100.0),
			]})

	if abilities.kind == Characters.Kind.RUNES:
		for option in HeroRewards.RUNE_TRIALS:
			var rank := rune_spiral_rank if option[0] == "rune_spiral" else rune_echo_rank
			if rank < 2:
				available_rewards.append({
					"id": option[0], "name": option[1], "icon_key": option[2],
					"description": "%s (%d/2)" % [option[3][rank], rank + 1],
				})
		if rune_count < MAX_RUNES:
			available_rewards.append({
				"id": "rune_ring",
				"name": "Рунный венец",
				"description": "+%d руны в каждом залпе (%d → %d, максимум: %d)." % [
					RUNE_STEP, rune_count, rune_count + RUNE_STEP, MAX_RUNES,
				],
			})
	elif has_sweep_attack():
		var reach := current_attack_range(false, false)
		if sweep_rank < MAX_SWEEP_RANK and (jinwoo_combat == null or reach < JinwooCombat.MAX_BLADE_REACH):
			var next_reach := reach + SWEEP_REACH_STEP * attack_range_multiplier
			if jinwoo_combat != null:
				next_reach = minf(next_reach, JinwooCombat.MAX_BLADE_REACH)
			available_rewards.append({
				"id": "sweep_range",
				"name": "Клык охотника" if jinwoo_combat != null else "Широкий взмах",
				"description": "Дальность: %d → %d ед. (%d/%d)." % [
					roundi(reach), roundi(next_reach), sweep_rank + 1, MAX_SWEEP_RANK,
				],
			})
	elif projectile_count < MAX_PROJECTILES:
		var unit := "ударов молнии" if abilities.kind == Characters.Kind.THUNDER else "снарядов"
		unit = {
			Characters.Kind.ARCANIST: "огненных шаров",
			Characters.Kind.ICE: "ледяных осколков",
			Characters.Kind.EVA: "копий Лонгиния",
			Characters.Kind.GOJO: "сфер",
			Characters.Kind.RAM: "ветряных лезвий",
			Characters.Kind.FRIEREN: "лучей Зольтраака",
			Characters.Kind.MARIN: "игл в веере",
			Characters.Kind.CAPRI: "цифровых импульсов",
		}.get(abilities.kind, unit)
		available_rewards.append({
			"id": "multi_shot",
			"name": "Запас игл" if abilities.kind == Characters.Kind.MARIN else "Раздвоение чар",
			"description": "Количество %s +1 (сейчас: %d, максимум: %d)" % [unit, projectile_count, MAX_PROJECTILES]
		})

	if auto_heal_percent + 0.0001 < AUTO_HEAL_MAX_PERCENT:
		var next_heal_percent := (auto_heal_percent + AUTO_HEAL_STEP_PERCENT) * 100.0
		available_rewards.append({
			"id": "auto_heal",
			"name": "Живительный поток",
			"description": "Автоматически восстанавливает " + str(int(round(next_heal_percent))) + "% здоровья каждые " + str(int(AUTO_HEAL_INTERVAL)) + " сек."
		})

	if not mass_kill_unlocked:
		available_rewards.append({
			"id": "mass_kill",
			"name": "Арканная вспышка",
			"description": "Раз в %d сек. наносит %d + %d%% от макс. HP обычным врагам в радиусе %d. Ждёт цели." % [int(MASS_KILL_INTERVAL), int(ARCANE_FLASH_BASE_DAMAGE), roundi(ARCANE_FLASH_HEALTH_FRACTION * 100.0), int(ARCANE_FLASH_RADIUS)]
		})

	if available_rewards.is_empty() and hero_trial_perk:
		notification_panel.show()
		quest_label.text = "Все награды за испытания достигнуты"
		quest_description_label.text = "Испытание засчитано."
		notification_timer.start(4.0)
		return false
	if choice_overlay.visible:
		pending_quest_reward = true
		return true

	open_choice("Награда за испытание", "Выбери одну награду. Некоторые можно усилить в следующих испытаниях.")
	available_rewards.assign(run_traits.draft_upgrades(available_rewards, 3, player_level))
	if not hero_trial_perk:
		available_rewards.push_front(HeroRewards.card("hero_trial", HeroRewards.TRIAL[abilities.kind], HeroRewards.trial_icon(abilities.kind)))
	for reward in available_rewards.slice(0, 3):
		add_choice_card(reward, choose_quest_reward.bind(reward["id"]), Color("#B797E4"))
	reward_grid.get_child(0).grab_focus()
	return true


func choose_quest_reward(reward_id: String) -> void:
	if reward_id == "trial_dodge" and (run_traits.rank(reward_id) >= TRIAL_DODGE_RANK_LIMIT or player.dodge_chance >= CombatStats.MAX_DODGE_CHANCE):
		return
	run_traits.learn(reward_id)
	match reward_id:
		"trial_dodge":
			player.dodge_chance = minf(CombatStats.MAX_DODGE_CHANCE, player.dodge_chance + TRIAL_DODGE_BONUS)
			run_traits.learn("dodge")
		"hero_trial":
			hero_trial_perk = true
			match abilities.kind:
				Characters.Kind.RUNES:
					attack_range_multiplier *= 1.15
				Characters.Kind.REM:
					abilities.rem_flail_radius *= 1.20
				Characters.Kind.MARIN:
					marin_threadwork.burst_scale *= 1.24
				Characters.Kind.JINWOO:
					jinwoo_combat.venom_scale *= 1.20
			update_attack_range_hud()
		"rune_spiral":
			if abilities.kind == Characters.Kind.RUNES:
				rune_spiral_rank = mini(rune_spiral_rank + 1, 2)
		"rune_echo":
			if abilities.kind == Characters.Kind.RUNES:
				rune_echo_rank = mini(rune_echo_rank + 1, 2)
		"rune_ring":
			if abilities.kind == Characters.Kind.RUNES:
				rune_count = mini(rune_count + RUNE_STEP, MAX_RUNES)

		"sweep_range":
			if has_sweep_attack():
				sweep_rank = mini(sweep_rank + 1, MAX_SWEEP_RANK)
				update_attack_range_hud()

		"multi_shot":
			projectile_count = mini(projectile_count + 1, MAX_PROJECTILES)
			print("Награда: количество снарядов = ", projectile_count)

		"auto_heal":
			auto_heal_percent = minf(
				snappedf(auto_heal_percent + AUTO_HEAL_STEP_PERCENT, AUTO_HEAL_STEP_PERCENT),
				AUTO_HEAL_MAX_PERCENT
			)

			if auto_heal_percent > 0.0 and auto_heal_timer != null:
				if auto_heal_timer.is_stopped():
					auto_heal_timer.start()

			print("Награда: автоматическое лечение = ", auto_heal_percent * 100.0, "%")

		"mass_kill":
			if mass_kill_unlocked:
				return

			mass_kill_unlocked = true

			if mass_kill_timer != null:
				mass_kill_timer.start(MASS_KILL_INTERVAL)

			print("Награда: Арканная вспышка разблокирована.")

	update_reward_progress_ui()
	close_reward_cards()


func close_reward_cards() -> void:

	notification_timer.stop()
	notification_panel.visible = true
	quest_label.text = "Награда получена!"
	quest_description_label.text = ""
	notification_timer.start(4.0)
	finish_upgrade_choice()


func _on_auto_heal_timer_timeout() -> void:
	if auto_heal_percent <= 0.0:
		return

	if not is_instance_valid(player):
		return

	if player.get("is_dead") == true:
		return

	var current_health := float(player.get("health"))
	var maximum_health := float(player.get("max_health"))

	if maximum_health <= 0.0 or current_health >= maximum_health:
		return

	player.restore_health(maximum_health * auto_heal_percent)


func _on_mass_kill_timer_timeout() -> void:
	if not mass_kill_unlocked or player.get("is_dead"):
		return
	arcane_flash_waiting = not cast_arcane_flash()
	mass_kill_timer.start(0.35 if arcane_flash_waiting else MASS_KILL_INTERVAL)
	update_reward_progress_ui()


func cast_arcane_flash() -> bool:
	var targets := get_tree().get_nodes_in_group("regular_enemies")
	targets = targets.filter(func(enemy: Node2D) -> bool:
		return not enemy.is_queued_for_deletion() and enemy.is_in_group("enemies") \
			and enemy.global_position.distance_squared_to(player.global_position) <= ARCANE_FLASH_RADIUS * ARCANE_FLASH_RADIUS
	)
	if targets.is_empty():
		return false
	for enemy in targets:
		enemy.take_damage(ARCANE_FLASH_BASE_DAMAGE + float(enemy.get("max_health")) * ARCANE_FLASH_HEALTH_FRACTION)

	var pulse := ArcanePulse.new()
	pulse.position = to_local(player.global_position)
	pulse.radius = ARCANE_FLASH_RADIUS
	add_child(pulse)
	flash_screen()
	return true


func flash_screen() -> void:
	if not GameSettings.values["screen_flashes"] or not is_instance_valid(flash_overlay):
		return

	flash_overlay.visible = true
	flash_overlay.modulate.a = 0.0

	if flash_tween != null:
		flash_tween.kill()
	flash_tween = create_tween()
	flash_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	flash_tween.tween_property(flash_overlay, "modulate:a", 0.18, 0.08)
	flash_tween.tween_property(flash_overlay, "modulate:a", 0.0, 0.30)
	flash_tween.tween_callback(func() -> void:
		if is_instance_valid(flash_overlay):
			flash_overlay.visible = false
	)


func update_reward_progress_ui() -> void:
	if reward_progress_label == null or reward_progress_bar == null:
		return

	if mass_kill_unlocked and mass_kill_timer != null:
		var elapsed := MASS_KILL_INTERVAL if arcane_flash_waiting else MASS_KILL_INTERVAL - mass_kill_timer.time_left
		reward_progress_bar.max_value = MASS_KILL_INTERVAL
		reward_progress_bar.value = clampf(elapsed, 0.0, MASS_KILL_INTERVAL)
		reward_progress_label.text = "Вспышка готова · ждёт цель" if arcane_flash_waiting else "Арканная вспышка · %d с" % ceili(mass_kill_timer.time_left)
		reward_progress_bar.visible = true
		reward_progress_label.visible = true
		return

	if auto_heal_percent > 0.0 and not mass_kill_unlocked:
		reward_progress_bar.visible = false
		reward_progress_label.text = "Живительный поток: " + str(int(round(auto_heal_percent * 100.0))) + "% каждые " + str(int(AUTO_HEAL_INTERVAL)) + " сек."
		reward_progress_label.visible = true
		return

	reward_progress_bar.visible = false
	reward_progress_label.visible = false


# --------------------------------------------------
# ВОЛНЫ
# --------------------------------------------------

func start_next_wave() -> void:
	current_wave += 1

	max_enemies = mini(MAX_ENEMIES + (current_wave - 1) * 3, 70)
	base_spawn_interval = maxf(BASE_SPAWN_INTERVAL - (current_wave - 1) * 0.045, 0.47)

	refresh_spawn_interval()

	wave_timer.start(WAVE_DURATION)

	print("Началась волна ", current_wave)



# --------------------------------------------------
# СЛУЧАЙНЫЕ СОБЫТИЯ
# --------------------------------------------------

func schedule_next_event() -> void:
	event_timer.start(event_director.next_delay(current_wave, player_level))


func event_context() -> Dictionary:
	var enemies := get_tree().get_nodes_in_group("regular_enemies")
	var nearby := 0
	for enemy: Node2D in enemies:
		if not enemy.defeated and player.global_position.distance_squared_to(enemy.global_position) <= 340.0 ** 2:
			nearby += 1
	return {"time": run_seconds, "wave": current_wave, "level": player_level, "health": player.health / player.max_health,
		"max_health": player.max_health, "enemies": get_tree().get_node_count_in_group("enemies"), "nearby": nearby,
		"mastery": mastery_ranks, "build": build_ranks, "origin": run_traits.origin, "cursed_relics": discoveries.curses.size(),
		"character": Characters.Kind.keys()[abilities.kind].to_lower(), "boss": is_instance_valid(active_boss),
		"trial": quest_active, "wall": get_tree().get_node_count_in_group("slime_walls") > 0,
		"champion": get_tree().get_node_count_in_group("champions") > 0, "active": not event_runtime.plan.is_empty()}


func start_random_event() -> void:
	if player.is_dead or run_results_open or tutorial_run:
		return
	var context := event_context()
	var plan := event_director.next_event(current_wave, context.health, player_level, mastery_ranks, build_ranks, run_traits.origin, context)
	if plan.is_empty():
		event_timer.start(event_director.rng.randf_range(8.0, 14.0))
		return
	begin_generated_event(plan, false)


func begin_generated_event(plan: Dictionary, practice: bool) -> bool:
	event_timer.stop()
	event_intensity = float(plan.intensity)
	event_reward = int(plan.reward)
	apply_event_modifier(int(plan.affix), float(plan.affix_strength))
	event_affix_text = event_modifier_label.text if plan.affix >= 0 else ""
	if not event_runtime.begin(self, plan, practice):
		end_random_event()
		return false
	var row: Array = ArenaEventDirector.EVENTS[plan.kind]
	if row[2] in ["altar_event", "cursed_cache"]:
		BuildFeedback.play(self, "altar" if row[2] == "altar_event" else "cursed-cache")
	elif not practice:
		RunDiscoveries.discover("event_%d" % plan.kind, achievement_run and not tutorial_run)
	event_icon.texture = EventArt.icon(int(plan.kind))
	event_row.modulate.a = 0.0
	var appear := event_row.create_tween()
	appear.tween_property(event_row, "modulate:a", 1.0, 0.28)
	event_label.add_theme_color_override("font_color", Color(ArenaEventDirector.CATEGORY_COLORS[row[3]]))
	event_intro_left = 2.5
	event_hud_debounce = 0.0
	event_row.show()
	event_icon.show()
	event_modifier_label.show()
	event_duration_timer.start(float(plan.duration))
	refresh_spawn_interval()
	update_spell_interval()
	render_generated_event(ceili(event_duration_timer.time_left))
	return true


func render_generated_event(seconds: int) -> void:
	var plan := event_runtime.plan
	var row: Array = ArenaEventDirector.EVENTS[plan.kind]
	var header := "%s · %d с" % [row[0], seconds]
	if event_intro_left > 0.0:
		header = "Событие · " + header
	if event_label.text != header:
		event_label.text = header
	if plan.kind == ArenaEventDirector.Kind.SEALS:
		return
	var details := event_runtime.details(self)
	if event_intro_left > 0.0:
		details = str(row[1]) + "\n" + details
	if not event_affix_text.is_empty():
		details += "\n" + event_affix_text
	if event_modifier_label.text != details:
		event_modifier_label.text = details


func start_test_event(kind: int, fixed_seed: bool, seed_value: int) -> bool:
	var context := event_context()
	if context.boss or context.trial or context.wall:
		return false
	if context.active:
		if not event_runtime.debug:
			return false
		end_random_event(false)
	var test_director := ArenaEventDirector.new()
	if fixed_seed:
		test_director.set_seed(seed_value)
	var plan := test_director.plan_for(kind, context)
	if not begin_generated_event(plan, true):
		test_status.text = "Не нашлось свободного места на арене."
		return false
	test_status.text = "%s · %.1f с\n%s\nСид позиции: %d" % [
		ArenaEventDirector.EVENTS[kind][0], plan.duration, event_runtime.summary, plan.position_seed]
	return true


func apply_event_modifier(affix: int, strength: float) -> void:
	event_modifier_label.text = ""
	var percent := roundi(strength * 100.0)
	match affix:
		ArenaEventDirector.Affix.POWER:
			event_spell_multiplier = 1.0 + strength
			event_modifier_label.text = "Резонанс · Урон основных атак +%d%%" % percent
		ArenaEventDirector.Affix.CURRENT:
			event_movement_bonus = strength
			event_modifier_label.text = "Попутный поток · Скорость +%d%%" % percent
		ArenaEventDirector.Affix.HARVEST:
			event_experience_bonus = 2 if strength >= 0.20 else 1
			event_modifier_label.text = "Охота за искрами · Опыт со сферы +%d" % event_experience_bonus
		ArenaEventDirector.Affix.PRESSURE:
			event_spawn_multiplier = 1.0 - strength
			event_experience_bonus = 2
			event_modifier_label.text = "Осада · Чаще враги · XP +2"
		ArenaEventDirector.Affix.FOCUS:
			abilities.event_cooldown_rate = 1.0 + strength
			event_modifier_label.text = "Созвучие · Скорость отката способности +%d%%" % percent
		ArenaEventDirector.Affix.SHELTER:
			player.event_guard_multiplier = 1.0 - strength
			event_modifier_label.text = "Завеса · Урон по тебе −%d%%" % percent
	player.event_move_multiplier = (1.22 if event_starlight else 1.0) * (1.0 + event_movement_bonus)
	refresh_spawn_interval()
	event_modifier_label.show()


func refresh_spawn_interval() -> void:
	var portal_scale := 1.45 if portal_spawn_relief else 1.0
	spawn_timer.wait_time = maxf(base_spawn_interval * event_spawn_multiplier * spawn_batch_size() * 0.91 * portal_scale, 0.3)


func start_seal_event(count: int, points: Array[Vector2] = []) -> void:
	event_seals.clear()
	event_seal_count = count
	var previous := player.global_position
	for i in range(count):
		var point: Vector2
		if i < points.size():
			point = points[i]
		else:
			point = arena.free_point(Rect2(-680, -420, 1360, 840), previous, 165.0, 53.0)
			for attempt in range(6):
				if event_seals.all(func(seal: PickupArt) -> bool: return seal.global_position.distance_to(point) >= 105.0):
					break
				point = arena.free_point(Rect2(-680, -420, 1360, 840), previous, 165.0, 53.0)
		var seal := PickupArt.new()
		seal.icon = 2
		seal.accent = Color("#FBD98E")
		seal.position = to_local(point)
		add_child(seal)
		event_seals.append(seal)
		previous = point


func update_event_seals(_remaining: int) -> void:
	var nearest: PickupArt
	var closest := INF
	for index in range(event_seals.size() - 1, -1, -1):
		var seal := event_seals[index]
		var distance := player.global_position.distance_to(seal.global_position)
		if distance <= 45.0:
			seal.queue_free()
			event_seals.remove_at(index)
		elif distance < closest:
			closest = distance
			nearest = seal
	if event_seals.is_empty():
		if not event_runtime.debug:
			drop_experience_orb(player.global_position + Vector2(30, 0), event_reward + event_seal_count * 4)
		end_random_event()
		show_combat_feedback("Созвездие собрано")
	elif nearest != null:
		var details := "%s Печати: %d/%d · Награда: сфера опыта" % [
			direction_hint(nearest.global_position - player.global_position),
			event_seal_count - event_seals.size(), event_seal_count,
		]
		if not event_affix_text.is_empty():
			details += "\n" + event_affix_text
		if event_modifier_label.text != details:
			event_modifier_label.text = details





func start_moonwell_event(at := Vector2.INF) -> void:
	moonwell = Moonwell.new()
	var origin := player.global_position
	if at == Vector2.INF:
		at = arena.free_point(Rect2(origin - Vector2(460, 310), Vector2(920, 620)), origin, 148.0, Moonwell.SLOW_RADIUS)
	moonwell.position = to_local(at)
	add_child(moonwell)
	event_duration_timer.start(29.0)


func spawn_champion(spawn_position: Vector2, event_boost := 0.0, practice := false, forced_affix := "") -> Node2D:
	var champion = ENEMY_SCENE.instantiate()
	var progression := enemy_progression()
	champion.target = player
	champion.arena = arena
	champion.crowd = enemy_crowd
	champion.position = to_local(spawn_position)
	champion.max_health = (36.0 + progression.x) * 2.7 * (1.0 + event_boost)
	champion.move_speed = regular_enemy_speed() * 1.22
	champion.contact_damage = (11.0 + progression.y) * 1.55
	champion.experience_reward = 0 if practice else champion.experience_reward * 3
	var options := RunDiscoveries.ELITES.keys()
	var high_pressure := get_tree().get_node_count_in_group("regular_enemies") > max_enemies * 0.70
	var fragile: bool = player.health < player.max_health * 0.38
	var weight := PackedFloat32Array([0.35 if fragile else 0.9, 1.2, 0.9, 0.4 if high_pressure else 1.1,
		0.0 if high_pressure else 0.8, 1.1, 0.35 if fragile else 0.9, 1.1])
	var affix: String = forced_affix if forced_affix in options else options[event_director.rng.rand_weighted(weight)]
	champion.elite_affix = affix
	if affix == "swift_elite":
		champion.move_speed *= 1.35
	if not practice:
		record_build_discovery(affix)
	champion.modulate = Color(1.36, 1.14, 0.66)
	champion.set_meta(&"damage_name", "%s чемпион" % RunDiscoveries.ELITES[affix][0])
	champion.add_to_group("champions")
	champion.add_to_group("regular_enemies")
	actor_layer.add_child(champion)
	if event_boost <= 0.0:
		next_champion_at = run_seconds + randf_range(58.0, 91.0)
	return champion


func spawn_elite_fragments(at: Vector2) -> void:
	for side in [-1.0, 1.0]:
		if player.is_dead or get_tree().get_node_count_in_group("regular_enemies") >= max_enemies:
			return
		var point := at + Vector2(side * 36.0, 8.0)
		if not arena.is_clear(point, 25.0):
			continue
		var enemy := spawn_regular_enemy(point, false, true)
		enemy.max_health *= 0.36
		enemy.health = enemy.max_health
		enemy.contact_damage *= 0.53
		enemy.scale *= 0.78


func start_starlight_event() -> void:
	event_starlight = true
	player.set_meta(&"starlight_pickup_range", 85.0)
	player.event_move_multiplier = 1.22
	event_duration_timer.start(19.0)


func update_arena_event(delta: float) -> void:
	if player.is_dead:
		return
	var remaining := ceili(event_duration_timer.time_left)
	if not event_runtime.plan.is_empty():
		event_intro_left = maxf(0.0, event_intro_left - delta)
		if event_runtime.update(self, delta):
			var message := event_runtime.outcome
			end_random_event()
			show_combat_feedback(message)
			return
		if event_runtime.plan.is_empty():
			return
		event_hud_debounce -= delta
		if event_hud_debounce <= 0.0:
			event_hud_debounce = 0.14
			render_generated_event(remaining)
	if not event_seals.is_empty():
		update_event_seals(remaining)
	elif is_instance_valid(moonwell):
		var offset: Vector2 = moonwell.global_position - player.global_position
		if offset.length_squared() <= Moonwell.RADIUS ** 2:
			moonwell.charge = minf(1.0, moonwell.charge + delta * 2.0)
			player.restore_health(player.max_health * moonwell.heal_rate * delta)
		else:
			moonwell.charge = maxf(0.0, moonwell.charge - delta * 0.55)


func direction_hint(vector: Vector2) -> String:
	var arrows := ["→", "↘", "↓", "↙", "←", "↖", "↑", "↗"]
	return arrows[posmod(roundi(vector.angle() / (TAU / 8.0)), 8)]


func end_random_event(restart := true, release_altar_after_choice := false) -> void:
	event_duration_timer.stop()
	event_runtime.finish()
	if release_altar_after_choice and is_instance_valid(arena.ward_body):
		var previous_ward: WeakRef = weakref(arena.ward_body)
		get_tree().create_timer(0.48, false).timeout.connect(func() -> void:
			if previous_ward.get_ref() == arena.ward_body:
				arena.clear_altar_ward()
		)
	else:
		arena.clear_altar_ward()
	artifact_area_scale = 1.0
	artifact_damage_scale = 1.0
	event_attack_interval_scale = 1.0
	event_icon.hide()
	event_row.hide()
	event_affix_text = ""
	for seal in event_seals:
		seal.queue_free()
	event_seals.clear()
	event_spell_multiplier = 1.0
	event_spawn_multiplier = 1.0
	event_experience_bonus = 0
	event_movement_bonus = 0.0
	event_intensity = 0.0
	event_reward = 8
	abilities.event_cooldown_rate = 1.0
	player.event_guard_multiplier = 1.0
	event_modifier_label.hide()
	if is_instance_valid(moonwell):
		moonwell.queue_free()
		moonwell = null
	event_starlight = false
	player.remove_meta(&"starlight_pickup_range")
	player.event_move_multiplier = 1.0

	refresh_spawn_interval()
	update_spell_interval()
	if restart:
		if not spawn_timer.paused and spawn_timer.is_stopped():
			spawn_timer.start()
		schedule_next_event()
	else:
		event_timer.stop()

func create_random_quest_order(previous_last_quest: int = -1) -> void:
	quest_order = [0, 1, 2, 3]
	quest_order.shuffle()

	# Первое задание нового круга не должно совпадать
	# с последним заданием предыдущего круга.
	if previous_last_quest >= 0 and quest_order[0] == previous_last_quest:
		var swap_index := randi_range(1, quest_order.size() - 1)

		var temp := quest_order[0]
		quest_order[0] = quest_order[swap_index]
		quest_order[swap_index] = temp

	print("Новый порядок заданий: ", quest_order)

# --------------------------------------------------
# ЗАДАНИЯ
# --------------------------------------------------

func advance_objective() -> void:
	if player.get("is_dead") or is_instance_valid(active_boss):
		return
	if quest_active:
		objective_timer.start(4.0)
		return

	if completed_since_boss >= QUESTS_PER_BOSS:
		start_boss()
		return

	if quest_order_index >= quest_order.size():
		var previous_last_quest: int = quest_order.back()
		quest_order_index = 0
		create_random_quest_order(previous_last_quest)
	start_quest(quest_order[quest_order_index])


func start_boss() -> void:
	var available: Array[int] = []
	for index in range(BOSS_SCENES.size()):
		if BOSS_SCENES[index] != null:
			available.append(index)
	var boss_index := boss_bag.take(available)
	if boss_index < 0:
		return
	var rotation := floori(float(bosses_defeated) / available.size())
	spawn_boss(boss_index, rotation)
	notification_timer.stop()
	notification_panel.hide()
	rift_progress_bar.hide()


func apply_boss_balance(boss: ArenaBoss, rotation: int) -> void:
	# Sample permanent stats at spawn so HP does not change during an encounter.
	var offense := boss_build_offense()
	var received: float = clampf(player.incoming_damage_multiplier, 0.10, 2.0)
	var effective_health: float = player.max_health / received
	var durability := clampf(effective_health / 100.0, 0.7, 3.6)
	var cycle := float(clampi(rotation, 0, 6))
	var level_pressure := clampf((player_level - 20.0) / 55.0, 0.0, 1.15)
	var vitality_scale := 0.70 * pow(offense, 0.64) * (1.0 + 0.12 * cycle) * (1.0 + 0.42 * level_pressure)
	var failures := 0 if testing_boss else failed_since_boss
	boss.max_health = roundf(boss.max_health * clampf(vitality_scale, 0.43, 4.2) * (1.0 + failures * 0.08))

	var pressure := clampf(1.0 + 0.042 * (offense - 1.0), 0.94, 1.14)
	var damage_scale := 0.68 * pow(durability, 0.58) * pressure * (1.0 + 0.045 * cycle + 0.20 * level_pressure)
	boss.strike_damage = minf(boss.strike_damage * damage_scale * (1.0 + failures * 0.05), effective_health * (0.41 + 0.05 * level_pressure))
	boss.recovery_scale = clampf(1.10 - 0.067 * (offense - 1.0) - 0.018 * cycle, 0.88, 1.16) / (1.0 + failures * 0.03)
	boss.special_recovery_scale = 1.0 / (1.0 + failures * 0.03)
	boss.warning_scale = clampf(1.07 - 0.032 * (offense - 1.0), 0.96, 1.12)


func boss_build_offense() -> float:
	var profile := 1.0
	var volley := 1.0
	match abilities.kind:
		Characters.Kind.EVA:
			profile = 0.77 if uses_berserk() else 0.69
			volley += 0.30 * (projectile_count - 1)
		Characters.Kind.RUNES:
			profile = 0.74
			volley += 0.045 * (rune_count - 4)
		Characters.Kind.NAZUNA:
			profile = 0.95
		Characters.Kind.JINWOO:
			profile = 1.05 + 0.04 * (jinwoo_combat.shadow_limit - JinwooCombat.BASE_SHADOW_LIMIT)
		Characters.Kind.REM:
			profile = 0.92
			volley += 0.40 * (abilities.rem_spin_turns - 1)
		Characters.Kind.ARCANIST, Characters.Kind.ICE, Characters.Kind.GOJO, Characters.Kind.RAM, Characters.Kind.MARIN, Characters.Kind.CAPRI:
			volley += 0.32 * (projectile_count - 1)
	# Lightning and Zoltraak share damage across a cast, so extra shots do not multiply single-target damage.
	var power_rank: int = build_ranks["power"]
	var power := 1.0 + (0.12 if power_rank == MAX_BUILD_RANK else 0.09) * power_rank
	var cadence := 1.0 / maxf(0.30, sustained_attack_interval_scale())
	var reach := 1.0 + clampf((attack_range_multiplier - 1.0) * 0.18, 0.0, 0.15)
	return clampf(profile * damage_multiplier * power * cadence * volley * reach, 0.60, 9.0)


func spawn_boss(boss_index: int, rotation: int) -> void:
	if not event_runtime.plan.is_empty():
		end_random_event()
	active_boss = BOSS_SCENES[boss_index].instantiate()
	apply_boss_balance(active_boss, rotation)
	active_boss.set_meta(&"damage_name", active_boss.boss_name)
	active_boss.target = player
	active_boss.arena = arena
	active_boss.impact.connect(on_boss_impact)
	var bounds := Rect2(-820, -560, 1640, 1120)
	var distance := 340.0
	if testing_boss:
		bounds = Rect2(player.global_position - Vector2(535, 305), Vector2(1070, 610))
		distance = 240.0
	active_boss.position = to_local(arena.free_point(bounds, player.global_position, distance, 95.0))
	if testing_boss:
		active_boss.defeated.connect(on_test_boss_defeated.bind(active_boss), CONNECT_DEFERRED)
	else:
		active_boss.defeated.connect(on_boss_defeated.bind(boss_index), CONNECT_DEFERRED)
	actor_layer.add_child(active_boss)
	spawn_timer.paused = true
	refresh_spawn_interval()
	boss_title.text = active_boss.boss_name
	boss_title.modulate = active_boss.accent.lightened(0.44)
	boss_health.max_value = active_boss.max_health
	boss_health.value = active_boss.health
	update_objective_hud()


func start_test_boss(index: int) -> bool:
	if player.get("is_dead") or (quest_active and not is_test_quest) or index < 0 or index >= BOSS_SCENES.size():
		return false
	if is_instance_valid(active_boss):
		if not testing_boss:
			return false
		stop_test_boss()
	if quest_active:
		cancel_current_quest_for_test()
	testing_boss = true
	objective_timer.paused = true
	spawn_boss(index, 0)
	return true


func test_slime_wave() -> bool:
	for existing in get_tree().get_nodes_in_group("arena_test_effects"):
		if existing is SlimeWall:
			existing.queue_free()
	var wall := SlimeWall.new()
	wall.top_level = true
	wall.target = player
	wall.start_distance = 390.0
	wall.add_to_group("arena_test_effects")
	add_child(wall)
	return true


func test_meteor_volley() -> bool:
	for index in range(STORM_STRIKES_PER_BURST):
		spawn_single_storm_strike(index, true)
	return true


func test_arcane_flash() -> bool:
	for index in range(5):
		var desired := player.global_position + Vector2.from_angle(TAU * index / 5.0) * 130.0
		var area := Rect2(desired - Vector2(44, 44), Vector2(88, 88))
		var point := arena.free_point(area, player.global_position, 70.0, 28.0)
		if point.distance_to(player.global_position) > ARCANE_FLASH_RADIUS or not arena.is_clear(point):
			continue
		var enemy := spawn_regular_enemy(point, false, true)
		enemy.add_to_group("arena_test_effects")
	return cast_arcane_flash()


func test_experience_magnet() -> bool:
	if is_instance_valid(experience_magnet):
		test_status.text = "На арене уже есть магнит."
		return false
	for index in range(8):
		var direction := Vector2.from_angle(index * TAU / 8.0)
		var point := (player.global_position + direction * 225.0).clamp(Vector2(-1380, -880), Vector2(1380, 880))
		if arena.is_clear(point, 22.0):
			drop_experience_orb(point, 1, false)
	magnet_timer.stop()
	spawn_experience_magnet(true)
	return true


func test_fireball() -> bool:
	var enemy := find_nearest_enemy()
	var direction := Vector2.LEFT if player.get_node("AnimatedSprite2D").flip_h else Vector2.RIGHT
	if is_instance_valid(enemy):
		direction = player.global_position.direction_to(enemy.global_position)
	spawn_spell(direction, 1.0, Characters.Kind.ARCANIST).add_to_group("arena_test_effects")
	return true


func on_test_boss_defeated(_at: Vector2, boss: ArenaBoss) -> void:
	if testing_boss and boss == active_boss:
		stop_test_boss()


func stop_test_boss() -> void:
	if not testing_boss:
		return
	if is_instance_valid(active_boss):
		active_boss.queue_free()
	active_boss = null
	spawn_timer.paused = false
	refresh_spawn_interval()
	testing_boss = false
	objective_timer.paused = false
	update_objective_hud()


func stop_test_encounter() -> bool:
	var stopped := testing_boss or (quest_active and is_test_quest)
	if event_runtime.debug and not event_runtime.plan.is_empty():
		end_random_event()
		stopped = true
	if testing_boss:
		stop_test_boss()
	elif quest_active and is_test_quest:
		cancel_current_quest_for_test()
	for effect in get_tree().get_nodes_in_group("arena_test_effects"):
		stopped = true
		if effect == experience_magnet:
			experience_magnet = null
			magnet_hint.hide()
			magnet_timer.start(20.0)
		effect.queue_free()
	if not stopped:
		test_status.text = "Сейчас нет запущенных тестов."
	return stopped


func on_boss_defeated(at: Vector2, kind: int = 0) -> void:
	discoveries.last_boss = kind
	active_boss = null
	spawn_timer.paused = false
	refresh_spawn_interval()
	if player.get("is_dead"):
		return

	ArcaneAudio.boss_won()
	drop_experience_orb(at, 12)
	bosses_defeated += 1
	pending_vow_evolution = bosses_defeated == 1 and RunEvolutions.VOWS.has(run_traits.origin)
	pending_cursed_offer = bosses_defeated >= 2 and discoveries.curses.size() < 3 and run_traits.rng.randf() < 0.38
	if achievement_run:
		Achievements.add_stat("bosses")
		Achievements.record_max("run_bosses", bosses_defeated)
		Achievements.record_max("boss_level", player_level)

	completed_since_boss = 0
	successful_since_boss = 0
	failed_since_boss = 0
	trial_results.clear()
	objective_timer.start(AFTER_BOSS_DELAY)
	update_objective_hud()
	queue_build_chest()
	if choice_overlay.visible:
		pending_boss_reward = true
	else:
		show_boss_reward()


func show_boss_reward() -> void:
	open_choice("Реликвия босса", "Выбери один дар до конца забега.")
	var relics: Array[Dictionary] = []
	if can_upgrade_ultimate():
		relics.append({"id": "focus", "name": "Осколок вечности", "description": "Берсерк длится на 20% дольше (макс. 8 с)." if uses_berserk() else "Откат особой способности −20%."})
	if boss_guard_rank < 3:
		relics.append({"id": "guard", "name": "Печать покрова", "description": "Снижает входящий урон на 12%% (%d/3)." % (boss_guard_rank + 1)})
	if boss_stride_rank < MAX_BOSS_STRIDE_RANK:
		relics.append({
			"id": "stride",
			"name": "След скитальца",
			"description": "Скорость передвижения +%d%% (%d/%d)." % [
				roundi(BOSS_STRIDE_BONUS * 100.0), boss_stride_rank + 1, MAX_BOSS_STRIDE_RANK,
			],
		})
	if abilities.kind == Characters.Kind.NAZUNA and not nazuna_double_slash:
		relics.push_front({
			"id": "double_slash",
			"name": "Двойной взмах",
			"description": "Назуна одновременно наносит удар вперёд и назад. Действует до конца забега.",
		})
	if abilities.kind == Characters.Kind.REM and abilities.rem_spin_turns == 1:
		relics.push_front({
			"id": "double_spin",
			"name": "Двойной оборот",
			"description": "Булава делает два полных оборота и повторно ранит врагов при касании.",
		})
	if abilities.kind == Characters.Kind.RAM and ram_wind_pierce == 3:
		relics.push_front({
			"id": "ram_wind",
			"name": "Пронзающий шквал",
			"description": "Лезвие ветра пробивает до пяти врагов и медленнее теряет урон.",
		})
	if abilities.kind == Characters.Kind.NAZUNA and not abilities.nazuna_swarm_enhanced:
		relics.push_front({
			"id": "blood_swarm",
			"name": "Багровый рой",
			"description": "Радиус Ночного пира +24%. Предел исцеления за рой повышается с 32 до 48 HP.",
		})
	if marin_threadwork != null and marin_threadwork.stitches_required == 3:
		relics = run_traits.draft_upgrades(relics, relics.size(), player_level)
		relics = relics.slice(0, 2)
		relics.push_front({
			"id": "marin_double_stitch",
			"name": "Двойной стежок",
			"description": "Разрыв нити с площадным уроном срабатывает при двух стежках даже по живой цели.",
		})
	if jinwoo_combat != null and jinwoo_combat.shadow_limit < JinwooCombat.UPGRADED_SHADOW_LIMIT:
		relics = run_traits.draft_upgrades(relics, relics.size(), player_level)
		relics = relics.slice(0, 2)
		relics.push_front({
			"id": "jinwoo_legion",
			"name": "Легион Монарха",
			"description": "«Восстань» поднимает до четырёх теней за раз.",
		})
	if abilities.kind == Characters.Kind.CAPRI and capri_overload_scale == 1.0:
		relics = run_traits.draft_upgrades(relics, relics.size(), player_level)
		relics = relics.slice(0, 2)
		relics.push_front({
			"id": "capri_network", "name": "Расширенный контур",
			"description": "Радиус Перегрузки +25% до конца забега.",
		})
	var distinctive: Array = HeroRewards.EVA[abilities.eva.variant] if abilities.eva != null else HeroRewards.BOSS.get(abilities.kind, [])
	if not distinctive.is_empty() and not hero_boss_perk:
		relics.push_front(HeroRewards.card("hero_boss", distinctive, HeroRewards.boss_icon(abilities.kind, -1 if abilities.eva == null else abilities.eva.variant)))
	if player.dodge_chance < CombatStats.MAX_DODGE_CHANCE - 0.0001:
		var gain := minf(CombatStats.RELIC_DODGE, CombatStats.MAX_DODGE_CHANCE - player.dodge_chance)
		relics.insert(mini(1, relics.size()), {"id": "dodge", "name": "Шаг сквозь тень", "description": "Шанс уклонения: %d%% → %d%%. Максимум: 67%%." % [roundi(player.dodge_chance * 100.0), roundi((player.dodge_chance + gain) * 100.0)], "icon_fallback": 7})
	if relics.size() < 2:
		relics.append({"id": "force", "name": "Сердце короны", "description": "Урон атак +6% до конца забега.", "icon_fallback": 0})
	var legacy_ids: Array = RunDiscoveries.LEGACIES.keys().filter(func(id: String) -> bool:
		return RunDiscoveries.LEGACIES[id][3] == discoveries.last_boss and id not in discoveries.legacies
	)
	if not legacy_ids.is_empty():
		relics.insert(mini(1, relics.size()), RunDiscoveries.card(legacy_ids[run_traits.rng.randi_range(0, legacy_ids.size() - 1)], RunDiscoveries.LEGACIES, "Наследие"))
	for relic in relics.slice(0, 3):
		add_choice_card(relic, choose_boss_relic.bind(relic["id"]), Color("#F2BE7F"))
	reward_grid.get_child(0).grab_focus()


func choose_boss_relic(relic: String) -> void:
	if RunDiscoveries.LEGACIES.has(relic) and relic not in discoveries.legacies:
		discoveries.legacies.append(relic)
		record_build_discovery(relic)
	run_traits.learn(relic)
	match relic:
		"dodge":
			player.dodge_chance = minf(CombatStats.MAX_DODGE_CHANCE, player.dodge_chance + CombatStats.RELIC_DODGE)
		"hero_boss":
			hero_boss_perk = true
			match abilities.kind:
				Characters.Kind.ARCANIST:
					cinder_radius_scale *= 1.35
				Characters.Kind.ICE:
					abilities.frost_radius *= 1.25
				Characters.Kind.THUNDER:
					abilities.lightning_limit += 2
				Characters.Kind.RUNES:
					abilities.ward_radius *= 1.30
				Characters.Kind.EVA:
					abilities.eva.form_relic = true
		"focus":
			upgrade_ultimate(0.20)
		"guard":
			if boss_guard_rank < 3:
				boss_guard_rank += 1
				player.incoming_damage_multiplier *= 0.88
		"force":
			damage_multiplier *= 1.06
		"stride":
			if boss_stride_rank < MAX_BOSS_STRIDE_RANK:
				boss_stride_rank += 1
				player.move_speed *= 1.0 + BOSS_STRIDE_BONUS
		"double_slash":
			if abilities.kind == Characters.Kind.NAZUNA:
				nazuna_double_slash = true
				update_attack_range_hud()
		"double_spin":
			if abilities.kind == Characters.Kind.REM:
				abilities.rem_spin_turns = 2
				update_attack_range_hud()
		"ram_wind":
			if abilities.kind == Characters.Kind.RAM:
				ram_wind_pierce = 5
				update_attack_range_hud()
		"marin_double_stitch":
			if marin_threadwork != null:
				marin_threadwork.stitches_required = 2
				update_attack_range_hud()
		"jinwoo_legion":
			if jinwoo_combat != null:
				jinwoo_combat.shadow_limit = JinwooCombat.UPGRADED_SHADOW_LIMIT
				update_attack_range_hud()
		"capri_network":
			capri_overload_scale = 1.25
		"blood_swarm":
			if abilities.kind == Characters.Kind.NAZUNA:
				abilities.nazuna_swarm_enhanced = true
	finish_upgrade_choice()


func update_quest_countdown() -> void:
	quest_countdown.visible = quest_active
	if not quest_active:
		displayed_quest_seconds = -1
		return
	var timer := quest_deadline
	if current_quest_index == 1:
		timer = magic_stone_timer
	elif current_quest_index == 3:
		timer = storm_timer
	var remaining := ceili(timer.time_left)
	if remaining == displayed_quest_seconds:
		return
	displayed_quest_seconds = remaining
	quest_countdown.text = "Осталось · %02d:%02d" % [int(remaining / 60.0), remaining % 60]
	quest_countdown.add_theme_color_override("font_color", Color("#FFAC9A") if remaining <= 10 else Color("#E2C5FF"))


func create_objective_hud(canvas: CanvasLayer) -> void:
	objective_stack = VBoxContainer.new()
	objective_stack.name = "ObjectiveHUD"
	objective_stack.set_anchors_preset(Control.PRESET_CENTER_TOP)
	objective_stack.offset_top = 9
	objective_stack.add_theme_constant_override("separation", 7)
	objective_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(objective_stack)
	var fit_stack := func() -> void:
		var half := clampf((get_viewport_rect().size.x - 495.0) * 0.5, 90.0, 195.0)
		objective_stack.offset_left = -half
		objective_stack.offset_right = half
	get_viewport().size_changed.connect(fit_stack)
	fit_stack.call()

	var panel := PanelContainer.new()
	panel.name = "TrialProgress"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	use_hud_style(panel)
	objective_stack.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	panel.add_child(layout)
	objective_status = Label.new()
	objective_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	objective_status.add_theme_font_size_override("font_size", 14)
	objective_status.add_theme_color_override("font_color", Color("#F7E6D5"))
	layout.add_child(objective_status)

	objective_sigils = TrialSigils.new()
	layout.add_child(objective_sigils)

	boss_panel = PanelContainer.new()
	boss_panel.name = "BossHealth"
	boss_panel.hide()
	boss_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	use_hud_style(boss_panel)
	objective_stack.add_child(boss_panel)

	var boss_layout := VBoxContainer.new()
	boss_panel.add_child(boss_layout)
	boss_title = Label.new()
	boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_title.add_theme_font_override("font", SealFrame.TITLE_FONT)
	boss_title.add_theme_font_size_override("font_size", 16)
	boss_layout.add_child(boss_title)
	boss_health = ProgressBar.new()
	boss_health.custom_minimum_size.y = 10
	boss_health.show_percentage = false
	SealFrame.progress(boss_health, Color("#E49478"))
	boss_layout.add_child(boss_health)


func update_objective_hud() -> void:
	if tutorial_run:
		objective_status.text = "Учебный забег"
		return
	var remaining := QUESTS_PER_BOSS - completed_since_boss
	var progress := "Испытания %d/%d" % [completed_since_boss, QUESTS_PER_BOSS]
	var has_boss := is_instance_valid(active_boss)
	if boss_panel.visible != has_boss:
		boss_panel.visible = has_boss
	objective_sigils.update_state(trial_results, remaining == 0 or has_boss)
	var status: String

	if run_results_open or player.is_dead:
		status = progress + "  ·  Забег окончен"
	elif is_instance_valid(active_boss):
		if boss_health.value != active_boss.health:
			boss_health.value = active_boss.health
		status = "Тестовый бой" if testing_boss else progress + " · Бой с боссом"
	elif quest_active:
		status = "Тестовое испытание" if is_test_quest else "%s · До босса: %d · В процессе" % [progress, remaining]
	elif remaining == 0:
		status = "%s · Босс через %d с" % [progress, ceili(objective_timer.time_left)]
		if failed_since_boss > 0:
			status = "Босс через %d с · усилен · Провалов: %d" % [ceili(objective_timer.time_left), failed_since_boss]
	else:
		status = "%s · До босса: %d · Новое через %d с" % [
			progress, remaining, ceili(objective_timer.time_left),
		]

	if objective_status.text != status:
		objective_status.text = status


func on_vow_ability() -> void:
	if "energy_overflow" in discoveries.synergies:
		run_traits.arm("overflow", 5.0)
	if "black_sun" in discoveries.legacies:
		on_evolved_spell_impact("void_rift", player.global_position, Vector2.ZERO, spell_damage(2.1), 0)
	if evolutions.vow == "resonator":
		run_traits.arm("evolution_resonance", 5.0)
	if run_traits.owns("resonance"):
		run_traits.arm("resonance", 4.0)
	if run_traits.owns("afterglow"):
		run_traits.awaiting_afterglow = true
		run_traits.arm("ability_release", 0.38)


func reduce_vow_ability_recharge() -> void:
	if not run_traits.owns("accumulator") or run_traits.active("accumulator"):
		return
	if uses_berserk():
		if abilities.eva.berserk_recovery <= 0.0 or abilities.eva.active_left > 0.0:
			return
		abilities.eva.berserk_recovery = maxf(0.0, abilities.eva.berserk_recovery - 0.6)
	else:
		if abilities.cooldown_left <= 0.0 or (abilities.eva != null and abilities.eva.active_left > 0.0):
			return
		abilities.cooldown_left = maxf(0.0, abilities.cooldown_left - 0.6)
	run_traits.arm("accumulator", 1.0)


func collect_vow_orb() -> int:
	run_traits.orb_count += 1
	if "magnet_storm" in discoveries.synergies and run_traits.orb_count % 16 == 0:
		cast_vow_pulse.call_deferred(player.global_position, 164.0, BASE_DAMAGE * 1.35, 18.0)
	if evolutions.vow == "soul_alchemist" and run_traits.orb_count % 4 == 0:
		player.restore_health(3.0)
	if run_traits.orb_count % 12 == 0:
		if evolutions.vow == "knowledge_eater":
			run_traits.arm("evolution_orbs", 5.0)
		elif evolutions.vow == "soul_alchemist":
			cast_vow_pulse.call_deferred(player.global_position, 126.0, BASE_DAMAGE, 24.0)
			run_traits.arm("evolution_orbs" if run_traits.rng.randf() < 0.5 else "afterglow", 4.0)
	if run_traits.owns("orb_charge") and run_traits.orb_count % 12 == 0:
		run_traits.arm("orb_charge", 5.0)
	if run_traits.orb_count % 5 != 0:
		return 0
	if run_traits.owns("living_orb"):
		player.restore_health(3.0)
	return run_traits.rank("experience")


func apply_vow_area_upgrade(scale: float = 1.12) -> void:
	attack_range_multiplier = maxf(attack_range_multiplier, minf(2.10, attack_range_multiplier * scale))
	if jinwoo_combat != null:
		jinwoo_combat.slash_arc_scale = 1.12
		update_attack_range_hud()
		return
	match abilities.kind:
		Characters.Kind.ARCANIST:
			cinder_radius_scale = minf(2.0, cinder_radius_scale * scale)
		Characters.Kind.THUNDER:
			thunder_vow_area = maxf(thunder_vow_area, scale)
		Characters.Kind.GOJO:
			red_radius_scale = minf(1.90, red_radius_scale * scale)
		Characters.Kind.FRIEREN:
			beam_width_multiplier = minf(2.0, beam_width_multiplier * scale)
		Characters.Kind.REM:
			abilities.rem_flail_radius = minf(abilities.rem_flail_radius * 1.12, current_attack_range(false, false) * 0.45)
		Characters.Kind.MARIN:
			marin_threadwork.burst_scale = minf(2.0, marin_threadwork.burst_scale * scale)
	update_attack_range_hud()


func update_vow_effects(delta: float) -> void:
	if player.is_dead or run_results_open or run_traits.origin.is_empty():
		return
	run_traits.tick(delta)
	if "falling_star" in discoveries.legacies and not run_traits.active("falling_star"):
		var victim := find_nearest_enemy(360.0)
		if victim != null:
			run_traits.arm("falling_star", 10.0)
			on_evolved_spell_impact("meteor_barrage", victim.global_position, Vector2.ZERO, spell_damage(2.8), 0)
	if "blood_resonance" in discoveries.synergies and player.healing_received - discoveries.healing_checkpoint >= 45.0:
		discoveries.healing_checkpoint = player.healing_received
		cast_vow_pulse(player.global_position, 145.0, BASE_DAMAGE * 1.35, 25.0)
	player.vow_guard_multiplier = 0.78 if run_traits.active("unyielding") else 1.0
	if evolutions.tempo > 0 and not run_traits.active("evolution_tempo"):
		evolutions.tempo -= 1
		run_traits.arm("evolution_tempo", 0.6)
		update_spell_interval()
	if evolutions.vow == "space_lord" and not run_traits.active("evolution_space"):
		run_traits.arm("evolution_space", 5.0)
		cast_vow_pulse(player.global_position, 165.0, 0.0, 66.0, 0, 1.4)
	if run_traits.awaiting_afterglow and not run_traits.active("ability_release"):
		if abilities.effect_left <= 0.0 and (abilities.eva == null or abilities.eva.active_left <= 0.0):
			run_traits.awaiting_afterglow = false
			run_traits.arm("afterglow", 4.0)
	player.vow_move_multiplier = 1.12 if run_traits.active("afterglow") else 1.0
	if run_traits.rhythm > 0 and not run_traits.active("rhythm"):
		run_traits.rhythm = 0
		update_spell_interval()
	if run_traits.owns("regeneration") and not run_traits.active("regeneration"):
		run_traits.arm("regeneration", 4.0)
		player.restore_health(float(run_traits.rank("regeneration")))
	if run_traits.owns("energy_pull") and not run_traits.active("energy_pull"):
		run_traits.arm("energy_pull", 8.0)
		for orb in get_tree().get_nodes_in_group("experience_orbs"):
			if player.global_position.distance_squared_to(orb.global_position) <= 175.0 ** 2:
				orb.attraction_speed = maxf(orb.attraction_speed, 320.0)
	if run_traits.owns("repelling_pulse") and not run_traits.active("repelling_pulse"):
		run_traits.arm("repelling_pulse", 8.0)
		cast_vow_pulse(player.global_position, 139.0, 0.0, 61.0)


func clear_vow_effects() -> void:
	run_traits.timers.clear()
	run_traits.rhythm = 0
	run_traits.cast_scale = 1.0
	run_traits.awaiting_afterglow = false
	player.vow_guard_multiplier = 1.0
	player.vow_move_multiplier = 1.0


func cast_evolution_ground_pulse(at: Vector2, radius: float, strength: float, push: float) -> void:
	cast_vow_pulse(at, radius, strength, push)
	if not player.is_dead and is_instance_valid(active_boss) and not active_boss.is_queued_for_deletion() and active_boss.global_position.distance_squared_to(at) <= radius ** 2:
		run_traits.proc_depth += 1
		active_boss.take_damage(strength * 0.75)
		run_traits.proc_depth -= 1


func cast_vow_pulse(at: Vector2, radius: float, strength: float, push: float, exclude := 0, slow := 0.0) -> void:
	if player.is_dead or run_results_open:
		return
	var did_hit := false
	run_traits.proc_depth += 1
	for enemy: Node2D in get_tree().get_nodes_in_group("regular_enemies"):
		if enemy.defeated or enemy.is_queued_for_deletion() or enemy.get_instance_id() == exclude or (
				at.distance_squared_to(enemy.global_position) > radius * radius):
			continue
		did_hit = true
		if push > 0.0:
			var away := at.direction_to(enemy.global_position)
			if away == Vector2.ZERO:
				away = Vector2.RIGHT
			enemy.move_and_collide(away * push)
		if slow > 0.0 and enemy.has_method("apply_evolution_slow"):
			enemy.apply_evolution_slow(slow)
		if strength > 0.0:
			enemy.take_damage(strength)
	run_traits.proc_depth -= 1
	if did_hit:
		var impact := FireImpact.new()
		impact.position = to_local(at)
		impact.arcane = true
		impact.radius_scale = radius / 28.0
		impact.hot_color = Color("#FFAEAE") if exclude != 0 else Color("#94DDAF")
		impact.core_color = Color("#EFDCF9")
		add_child(impact)


func use_hud_style(panel: PanelContainer, opacity: float = 0.40) -> void:
	var style := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	style.bg_color.a = minf(opacity + 0.09, 1.0)
	style.border_color.a = 0.48
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 7.0
	style.content_margin_bottom = 7.0
	panel.add_theme_stylebox_override("panel", style)
	SealFrame.border(panel, Color("#C7A0F2", 0.72), true)


func start_test_quest(quest_index: int) -> bool:
	if player.get("is_dead") or (quest_active and not is_test_quest) or quest_index < 0 or quest_index >= quest_names.size():
		return false
	if is_instance_valid(active_boss):
		if not testing_boss:
			return false
		stop_test_boss()
	if quest_active:
		cancel_current_quest_for_test()
	objective_timer.paused = true
	start_quest(quest_index, false)
	return true

func start_quest(
	quest_index: int,
	count_for_quest_order: bool = true
) -> void:
	current_quest_index = quest_index
	is_test_quest = not count_for_quest_order
	mage_attack_index = 0
	if quest_index == 0:
		quest_deadline.start(PORTAL_QUEST_LIMIT)
	elif quest_index == 2:
		quest_deadline.start(MAGE_QUEST_LIMIT)

	# При обычном запуске увеличиваем индекс очередности.
	# При тестовом запуске этого не делаем.
	if count_for_quest_order:
		quest_order_index += 1

	if not event_runtime.plan.is_empty():
		end_random_event()
	quest_active = true

	notification_timer.stop()
	notification_panel.visible = true

	quest_label.text = "Новое задание"

	quest_description_label.text = (
		quest_names[quest_index]
		+ "\n"
		+ quest_descriptions[quest_index]
	)

	if quest_index == 0:
		quest_button.visible = false
		create_rift()

	elif quest_index == 1:
		quest_button.visible = false
		start_magic_stone_quest()

	elif quest_index == 2:
		quest_button.visible = false
		spawn_quest_mobs()

	elif quest_index == 3:
		quest_button.visible = false
		start_magic_storm_quest()

	print(
		"Началось задание: ",
		quest_names[quest_index],
		" | Тест: ",
		not count_for_quest_order
	)

func cancel_current_quest_for_test() -> void:
	if not quest_active or not is_test_quest:
		return
	quest_deadline.stop()
	objective_timer.paused = false

	print(
		"Тестовое испытание остановлено: ",
		quest_names[current_quest_index]
	)

	quest_active = false
	update_quest_countdown()

	# Останавливаем таймер кристаллов.
	if magic_stone_timer != null:
		magic_stone_timer.stop()

	# Останавливаем таймер шторма.
	if storm_timer != null:
		storm_timer.stop()

	if storm_strike_timer != null:
		storm_strike_timer.stop()

	# Удаляем портал.
	if is_instance_valid(rift_object):
		rift_object.queue_free()

	rift_object = null

	# Удаляем кристаллы.
	clear_magic_stones()

	# Удаляем магов.
	clear_quest_mobs()

	# Удаляем зоны шторма.
	clear_storm_strikes()

	# Сбрасываем прогресс портала.
	rift_seal_progress = 0.0

	if rift_progress_bar != null:
		rift_progress_bar.value = 0.0
		rift_progress_bar.visible = false

	quest_button.visible = false

	notification_timer.stop()

	notification_panel.visible = false

func complete_current_quest() -> void:
	if not quest_active:
		return

	quest_active = false
	ArcaneAudio.complete_trial()
	if not is_test_quest:
		run_trials += 1
		if achievement_run:
			Achievements.record_max("run_trials", run_trials)
	update_quest_countdown()

	if is_instance_valid(player):
		player.call("play_quest_attack_animation")

	quest_button.visible = false

	var closing_portal := is_instance_valid(rift_object) and current_quest_index == 0
	if is_instance_valid(rift_object):
		if closing_portal:
			rift_object.call("close_rift")
		else:
			rift_object.queue_free()

	rift_object = null

	rift_seal_progress = 0.0
	rift_progress_bar.value = 0.0
	rift_progress_bar.visible = false

	if magic_stone_timer != null:
		magic_stone_timer.stop()

	clear_magic_stones()
	clear_quest_mobs()

	if storm_timer != null:
		storm_timer.stop()

	if storm_strike_timer != null:
		storm_strike_timer.stop()

	clear_storm_strikes()

	notification_timer.stop()
	notification_panel.visible = true

	quest_label.text = "Задание выполнено!"

	quest_description_label.text = (
		"Испытание пройдено!
"
		+ "Выбери одну особую награду."
	)

	print("Задание выполнено: ", quest_names[current_quest_index])

	quest_deadline.stop()
	if not is_test_quest:
		if achievement_run and current_quest_index == 0:
			Achievements.add_stat("rifts")
		record_trial_result(true)
	else:
		objective_timer.paused = false
		quest_description_label.text = "Тестовое испытание пройдено."
		notification_timer.start(3.0)
		return
	if closing_portal:
		await get_tree().create_timer(0.77, false).timeout
		if player.is_dead:
			return
	show_quest_reward_cards()

func record_trial_result(passed: bool) -> void:
	trial_results.append(passed)
	completed_since_boss = trial_results.size()
	if passed:
		successful_since_boss += 1
		if successful_since_boss == 2:
			queue_build_chest()
	else:
		failed_since_boss += 1
	objective_timer.start(BEFORE_BOSS_DELAY if completed_since_boss >= QUESTS_PER_BOSS else BETWEEN_QUESTS_DELAY)
	update_objective_hud()


func fail_current_quest() -> void:
	if not quest_active:
		return

	ArcaneAudio.fail_trial()
	quest_deadline.stop()
	if is_test_quest:
		objective_timer.paused = false
	else:
		record_trial_result(false)
	if is_instance_valid(rift_object):
		rift_object.queue_free()
		rift_object = null

	quest_active = false
	update_quest_countdown()
	quest_button.visible = false

	if magic_stone_timer != null:
		magic_stone_timer.stop()

	if storm_timer != null:
		storm_timer.stop()

	if storm_strike_timer != null:
		storm_strike_timer.stop()

	clear_magic_stones()
	clear_quest_mobs()
	clear_storm_strikes()

	rift_progress_bar.visible = false

	notification_timer.stop()
	notification_panel.visible = true

	quest_label.text = "Задание провалено!"

	if current_quest_index == 1:
		quest_description_label.text = "Время вышло. Кристаллы маны исчезли."
	elif current_quest_index == 3:
		quest_description_label.text = "Магический шторм оказался слишком сильным."
	else:
		quest_description_label.text = "Задание не выполнено."

	if not is_test_quest and completed_since_boss == QUESTS_PER_BOSS:
		quest_description_label.text += "\nПровалов: %d. Босс усилен." % failed_since_boss
	notification_timer.start(4.0)

	print("Задание провалено: ", quest_names[current_quest_index])


func hide_quest_notification() -> void:
	notification_panel.visible = false


# --------------------------------------------------
# ЗАДАНИЕ: ПОБЕДИ ТРЁХ МАГОВ
# --------------------------------------------------

func spawn_quest_mobs() -> void:
	clear_quest_mobs()

	var mob_scenes: Array[PackedScene] = [
		WANDERING_MOB_SCENE_1,
		WANDERING_MOB_SCENE_2,
		WANDERING_MOB_SCENE_3
	]

	quest_mobs_remaining = mob_scenes.size()

	rift_progress_bar.max_value = QUEST_MOB_COUNT
	rift_progress_bar.value = 0
	rift_progress_bar.show_percentage = false
	rift_progress_bar.visible = true

	for mob_scene in mob_scenes:
		var mob := mob_scene.instantiate() as CharacterBody2D

		if mob == null:
			push_error("Не удалось создать моба из сцены: " + str(mob_scene))
			quest_mobs_remaining -= 1
			continue

		var progression := enemy_progression() * 0.5
		mob.set("max_health", float(mob.get("max_health")) + progression.x)
		mob.set("contact_damage", float(mob.get("contact_damage")) + 3.0 + progression.y)
		actor_layer.add_child(mob)

		mob.set("target", player)
		mob.set("practice", is_test_quest)
		mob.global_position = get_quest_mob_spawn_position()

	update_quest_mobs_ui()

	if quest_mobs_remaining <= 0:
		complete_current_quest()


func get_quest_mob_spawn_position() -> Vector2:
	return arena.free_point(Rect2(-1200, -750, 2400, 1500), player.global_position, 360.0)

func on_quest_mob_died(_mob: Node) -> void:
	if not quest_active:
		return

	if current_quest_index != 2:
		return

	quest_mobs_remaining = maxi(quest_mobs_remaining - 1, 0)

	update_quest_mobs_ui()

	if quest_mobs_remaining <= 0:
		complete_current_quest()


func update_quest_mobs_ui() -> void:
	if not quest_active or current_quest_index != 2:
		return

	var defeated := QUEST_MOB_COUNT - quest_mobs_remaining

	quest_label.text = "Охота на магов"

	quest_description_label.text = (
		"Уничтожено: "
		+ str(defeated)
		+ " / "
		+ str(QUEST_MOB_COUNT)
		+ " · Указатели у края экрана"
	)

	rift_progress_bar.max_value = QUEST_MOB_COUNT
	rift_progress_bar.value = defeated
	rift_progress_bar.visible = true


func clear_quest_mobs() -> void:
	if is_instance_valid(quest_mage_guide):
		quest_mage_guide.track([])
	for mob in get_tree().get_nodes_in_group("quest_mobs"):
		if is_instance_valid(mob):
			mob.queue_free()

	quest_mobs_remaining = 0


# --------------------------------------------------
# ЗАДАНИЕ: СОБЕРИ МАГИЧЕСКИЕ КАМНИ
# --------------------------------------------------

func start_magic_stone_quest() -> void:
	magic_stones_collected = 0

	clear_magic_stones()

	rift_progress_bar.visible = true
	rift_progress_bar.max_value = MAGIC_STONE_COUNT
	rift_progress_bar.value = 0
	rift_progress_bar.show_percentage = false

	spawn_magic_stones()

	magic_stone_timer.start(MAGIC_STONE_TIME)

	update_magic_stone_quest_ui()

	print("Начался сбор магических камней.")


func spawn_magic_stones() -> void:
	for i in range(MAGIC_STONE_COUNT):
		var stone := create_magic_stone()
		add_child(stone)

		stone.global_position = get_magic_stone_position()
		magic_stones.append(stone)


func get_magic_stone_position() -> Vector2:
	return arena.free_point(Rect2(-800, -500, 1600, 1000), player.global_position, MAGIC_STONE_MIN_DISTANCE_FROM_PLAYER, 50.0)

func create_magic_stone() -> Area2D:
	var stone := Area2D.new()
	stone.name = "MagicStone"

	stone.collision_layer = 0
	stone.collision_mask = 4
	stone.monitoring = true
	stone.monitorable = true

	var collision := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 30.0
	collision.shape = circle
	stone.add_child(collision)

	stone.add_child(PickupArt.new())

	stone.body_entered.connect(
		_on_magic_stone_body_entered.bind(stone)
	)

	return stone


func _on_magic_stone_body_entered(
	body: Node2D,
	stone: Area2D
) -> void:
	if not quest_active or current_quest_index != 1:
		return

	if body != player:
		return

	if not is_instance_valid(stone):
		return

	if not magic_stones.has(stone):
		return

	magic_stones.erase(stone)
	stone.queue_free()

	magic_stones_collected += 1

	update_magic_stone_quest_ui()

	if magic_stones_collected >= MAGIC_STONE_COUNT:
		complete_current_quest()


func update_magic_stone_quest_ui() -> void:
	if not quest_active or current_quest_index != 1:
		return

	quest_label.text = "Собрать кристаллы маны"
	quest_description_label.text = "Собрано: %d / %d" % [magic_stones_collected, MAGIC_STONE_COUNT]

	rift_progress_bar.max_value = MAGIC_STONE_COUNT
	rift_progress_bar.value = magic_stones_collected
	rift_progress_bar.visible = true


func _on_magic_stone_time_finished() -> void:
	if not quest_active or current_quest_index != 1:
		return

	if magic_stones_collected >= MAGIC_STONE_COUNT:
		complete_current_quest()
	else:
		fail_current_quest()


func clear_magic_stones() -> void:
	for stone in magic_stones:
		if is_instance_valid(stone):
			stone.queue_free()

	magic_stones.clear()


# --------------------------------------------------
# ЗАДАНИЕ: ПЕРЕЖИВИ МАГИЧЕСКИЙ ШТОРМ
# --------------------------------------------------

func start_magic_storm_quest() -> void:
	clear_storm_strikes()

	storm_timer.start(STORM_DURATION)
	spawn_storm_strike()

	rift_progress_bar.max_value = STORM_DURATION
	rift_progress_bar.value = 0.0
	rift_progress_bar.show_percentage = false
	rift_progress_bar.visible = true

	update_magic_storm_ui()


func update_magic_storm_ui() -> void:
	if not quest_active or current_quest_index != 3:
		return

	var time_left := 0.0

	if storm_timer != null and not storm_timer.is_stopped():
		time_left = storm_timer.time_left

	quest_label.text = "Переживи метеоритный шторм"

	quest_description_label.text = "Следи за кругами падения метеоритов!"

	rift_progress_bar.max_value = STORM_DURATION
	rift_progress_bar.value = STORM_DURATION - time_left
	rift_progress_bar.visible = true


func storm_stage(elapsed: float) -> int:
	return clampi(floori(elapsed / 15.0), 0, 2)


func spawn_storm_strike() -> void:
	if not quest_active or current_quest_index != 3 or player.is_dead:
		return
	var stage := storm_stage(STORM_DURATION - storm_timer.time_left)
	var count := STORM_STRIKES_PER_BURST if stage == 0 else (4 if stage == 1 else randi_range(4, 5))
	var interval: float = [1.93, 1.62, 1.34][stage]
	var escape := storm_escape_direction()
	for index in range(count):
		spawn_single_storm_strike(index, false, stage, escape)
	storm_strike_timer.start(interval)


func spawn_single_storm_strike(strike_index: int, practice: bool = false, stage := 0, escape := Vector2.ZERO) -> void:
	var strike := MeteorStrike.new()
	strike.name = "MeteorStrike"
	strike.radius = STORM_STRIKE_RADIUS
	var warning: float = [1.86, 1.65, 1.46][stage]
	strike.warning = warning + float(strike_index) * 0.055
	var origin := player.global_position
	var point := origin
	if strike_index < TARGETED_METEORS_PER_BURST:
		strike.aim_target = player
		strike.tracking_time = 0.27 if stage > 0 else 0.23
		strike.track_allowed = func(at: Vector2) -> bool: return storm_target_clear(at, strike, escape)
		if not storm_target_clear(point, strike, escape):
			point = storm_peripheral_point(origin, escape)
	elif strike_index == 1 and stage > 0 and player.velocity.length() > 36.0:
		point = origin + (player.velocity * (warning + strike_index * 0.055)).limit_length(380.0)
		if not arena.is_clear(point, 24.0) or not storm_target_clear(point, strike, escape):
			point = storm_peripheral_point(origin, escape)
	else:
		point = storm_peripheral_point(origin, escape)
	if point == Vector2.INF:
		strike.free()
		return
	strike.position = to_local(point)
	strike.landed.connect(on_meteor_landed.bind(practice))
	if practice:
		strike.add_to_group("arena_test_effects")
	strike.tree_exiting.connect(func() -> void: storm_strikes.erase(strike))
	storm_strikes.append(strike)
	add_child(strike)


func storm_escape_direction() -> Vector2:
	var origin := player.global_position
	var heading: float = player.velocity.angle() if player.velocity.length() > 36.0 else randf_range(0.0, TAU)
	for index in range(16):
		var axis := Vector2.from_angle(heading + (index + 1) * TAU / 16.0)
		if not arena.is_clear(origin + axis * 165.0, 24.0) or not arena.is_clear(origin + axis * 255.0, 24.0):
			continue
		if storm_strikes.all(func(other: Node2D) -> bool:
			return not is_instance_valid(other) or other.did_land or origin.distance_squared_to(other.global_position) < 128.0 ** 2 or (
				Geometry2D.get_closest_point_to_segment(other.global_position, origin, origin + axis * 255.0).distance_squared_to(other.global_position) > 119.0 ** 2)):
			return axis
	return Vector2.ZERO


func storm_target_clear(at: Vector2, source: Node2D, escape := Vector2.ZERO) -> bool:
	var origin := player.global_position
	if escape != Vector2.ZERO and at.distance_squared_to(origin) > 113.0 ** 2:
		var nearest := Geometry2D.get_closest_point_to_segment(at, origin, origin + escape * 258.0)
		if nearest.distance_squared_to(at) < 108.0 ** 2:
			return false
	for existing in storm_strikes:
		if is_instance_valid(existing) and existing != source and not existing.did_land and at.distance_squared_to(existing.global_position) < 194.0 ** 2:
			return false
	return true


func storm_peripheral_point(origin: Vector2, escape := Vector2.ZERO) -> Vector2:
	for attempt in range(32):
		var at := origin + Vector2.from_angle(randf_range(0.0, TAU)) * randf_range(215.0, 415.0)
		if arena.is_clear(at, 24.0) and storm_target_clear(at, null, escape):
			return at
	return Vector2.INF


func on_meteor_landed(at: Vector2, practice: bool = false) -> void:
	if player.get("is_dead") or (not practice and (not quest_active or current_quest_index != 3)):
		return
	var distance := player.global_position.distance_to(at)
	shake_strength = maxf(shake_strength, 9.0 * (1.0 - smoothstep(55.0, 490.0, distance)))
	if distance <= STORM_STRIKE_RADIUS and (practice or not is_test_quest):
		player.take_damage(STORM_STRIKE_DAMAGE + minf((player_level - 1) * 0.08, 1.0), false, "Метеорит магического шторма")


func _on_storm_timer_finished() -> void:
	if not quest_active or current_quest_index != 3:
		return

	if storm_strike_timer != null:
		storm_strike_timer.stop()

	clear_storm_strikes()
	complete_current_quest()


func clear_storm_strikes() -> void:
	for strike in storm_strikes:
		if is_instance_valid(strike):
			strike.queue_free()

	storm_strikes.clear()


# --------------------------------------------------
# РАЗЛОМ
# --------------------------------------------------

func create_rift() -> void:
	if is_instance_valid(rift_object):
		rift_object.queue_free()

	rift_seal_progress = 0.0

	rift_progress_bar.value = 0.0
	rift_progress_bar.max_value = RIFT_SEAL_TIME
	rift_progress_bar.visible = true

	notification_panel.visible = true
	notification_timer.stop()

	var rift_position := arena.free_point(Rect2(-750, -450, 1500, 900), player.global_position, RIFT_MIN_DISTANCE_FROM_PLAYER, 68.0)

	rift_object = RIFT_SCENE.instantiate()
	rift_object.name = "MagicRift"
	rift_object.z_index = -2
	rift_object.seal_radius = RIFT_SEAL_RADIUS

	add_child(rift_object)
	rift_object.global_position = rift_position

	print("Магический разлом появился в точке: ", rift_position)


func _process(delta: float) -> void:
	if quest_active and current_quest_index == 2 and not player.is_dead:
		quest_mage_guide.track(get_tree().get_nodes_in_group("quest_mobs"))
	if not player.get("is_dead") and not testing_boss and not (quest_active and is_test_quest):
		run_seconds += delta
		if achievement_run:
			Achievements.record_max("seconds", int(run_seconds))
			if abilities.kind == Characters.Kind.ARCANIST:
				Achievements.record_max("arcanist_seconds", int(run_seconds))
		if not tutorial_run:
			update_slime_wall()
			update_potions(delta)
			redistribute_enemies(delta)
	update_vow_effects(delta)
	update_arena_event(delta)
	update_camera_shake(delta)
	update_experience_magnet()
	update_ability_hud(delta)
	update_objective_hud()
	if is_instance_valid(build_chest):
		build_chest.prompt.visible = not player.get("is_dead") and player.global_position.distance_to(build_chest.global_position) <= BuildChest.OPEN_RANGE and not (shared_interaction_hint() and altar_has_priority())
	update_reward_progress_ui()
	update_quest_countdown()
	var inside_portal := quest_active and not is_test_quest and is_instance_valid(rift_object) and player.global_position.distance_to(rift_object.global_position) <= RIFT_SEAL_RADIUS
	if inside_portal != portal_spawn_relief:
		portal_spawn_relief = inside_portal
		refresh_spawn_interval()

	if not quest_active:
		return

	if current_quest_index == 1:
		update_magic_stone_quest_ui()
		return

	if current_quest_index == 2:
		return

	if current_quest_index == 3:
		update_magic_storm_ui()
		return

	if current_quest_index != 0:
		return

	if not is_instance_valid(rift_object):
		return

	var distance := player.global_position.distance_to(rift_object.global_position)
	if distance <= RIFT_SEAL_RADIUS:
		rift_seal_progress += delta
		rift_object.seal_progress = clampf(rift_seal_progress / RIFT_SEAL_TIME, 0.0, 1.0)

		rift_progress_bar.value = rift_seal_progress

		quest_description_label.text = (
			"Закрытие портала: "
			+ ("%.1f" % rift_seal_progress).replace(".", ",")
			+ " / "
			+ ("%.1f" % RIFT_SEAL_TIME).replace(".", ",")
			+ " сек."
		)

		if rift_seal_progress >= RIFT_SEAL_TIME:
			complete_current_quest()
	else:
		rift_progress_bar.value = rift_seal_progress
		quest_description_label.text = "Вернись в круг портала · прогресс сохранён" if rift_seal_progress > 0.0 else "Встань в круг портала, чтобы начать запечатывание"


# --------------------------------------------------
# ИНТЕРФЕЙС
# --------------------------------------------------

func create_ability_hud(canvas: CanvasLayer) -> void:
	var panel := PanelContainer.new()
	panel.name = "AbilityHud"
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.offset_left = -232
	panel.offset_right = -12
	panel.offset_top = -90
	panel.offset_bottom = -10
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	use_hud_style(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	panel.add_child(content)

	ability_heading = Label.new()
	var heading := ability_heading
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size", 15)
	heading.add_theme_color_override("font_color", abilities.profile["color"])
	content.add_child(heading)

	ability_status = Label.new()
	ability_status.name = "AbilityStatus"
	ability_status.add_theme_font_size_override("font_size", 14)
	ability_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(ability_status)

	ability_progress = ProgressBar.new()
	ability_progress.custom_minimum_size.y = 5
	ability_progress.max_value = abilities.profile["cooldown"]
	ability_progress.show_percentage = false
	content.add_child(ability_progress)
	SealFrame.progress(ability_progress, abilities.profile["color"])
	attack_range_label = Label.new()
	attack_range_label.add_theme_font_size_override("font_size", 14)
	attack_range_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	update_attack_range_hud()
	update_ability_hud(0.0)


func update_attack_range_hud() -> void:
	if jinwoo_combat != null:
		attack_range_label.text = "Клинок: %d/%d · Тени: до %d" % [roundi(current_attack_range()), JinwooCombat.MAX_BLADE_REACH, jinwoo_combat.shadow_limit]
		attack_range_label.visible = true
		return
	if marin_threadwork != null:
		attack_range_label.text = "Иглы · Стежков до разрыва: %d" % marin_threadwork.stitches_required
		attack_range_label.visible = true
		return
	if abilities.eva != null:
		attack_range_label.text = "Копьё · Урон слабеет при пробивании"
		if attack_range_multiplier > 1.0:
			attack_range_label.text += " · Ширина +%d%%" % roundi((attack_range_multiplier - 1.0) * 100.0)
		attack_range_label.visible = true
		return
	if abilities.kind == Characters.Kind.FRIEREN:
		attack_range_label.text = "Зольтраак · Целей: %d" % zoltraak_limit()
		if attack_range_multiplier > 1.0:
			attack_range_label.text += " · Дальность +%d%%" % roundi((attack_range_multiplier - 1.0) * 100.0)
		attack_range_label.visible = true
		return
	if abilities.kind == Characters.Kind.RAM:
		attack_range_label.text = "Лезвие ветра · Целей: %d" % ram_wind_pierce
		if attack_range_multiplier > 1.0:
			attack_range_label.text += " · Дальность +%d%%" % roundi((attack_range_multiplier - 1.0) * 100.0)
		attack_range_label.visible = true
		return
	if has_sweep_attack():
		attack_range_label.text = "Дальность взмаха: %d" % roundi(current_attack_range())
		if nazuna_double_slash:
			attack_range_label.text += " · В две стороны"
		elif abilities.kind == Characters.Kind.REM and abilities.rem_spin_turns > 1:
			attack_range_label.text += " · Оборотов: %d" % abilities.rem_spin_turns
	else:
		attack_range_label.text = "Дальность основных атак: %+d%%" % roundi((attack_range_multiplier - 1.0) * 100.0)
		attack_range_label.visible = not is_equal_approx(attack_range_multiplier, 1.0)


func update_ability_hud(delta: float) -> void:
	var prefix := "Авто" if abilities.eva != null else GameSettings.ability_hint()
	ability_heading.text = prefix + " · " + str(abilities.profile["ability"])
	ability_hint_left = maxf(0.0, ability_hint_left - delta)
	var cooldown: float = abilities.cooldown_left
	if abilities.eva != null:
		update_eva_hud(cooldown)
		return
	ability_progress.max_value = abilities.get_cooldown()
	ability_progress.value = ability_progress.max_value - cooldown
	if player.get("is_dead"):
		ability_status.text = "Персонаж погиб"
	elif is_instance_valid(classic_cut_in) or is_instance_valid(experimental_cut_in) or is_instance_valid(gojo_cut_in):
		ability_status.text = "Подготовка способности"
	elif jinwoo_combat != null and abilities.effect_left > 0.0:
		ability_status.text = "Тени: %d · %d с · Откат %d с" % [get_tree().get_node_count_in_group("jinwoo_shadows"), ceili(abilities.effect_left), ceili(cooldown)]
	elif abilities.kind == Characters.Kind.MARIN and abilities.effect_left > 0.0:
		ability_status.text = "Два стежка: %d с · Откат %d с" % [ceili(abilities.effect_left), ceili(cooldown)]
	elif abilities.kind == Characters.Kind.FRIEREN and abilities.effect_left > 0.0:
		ability_status.text = "Цветение: %d с · Откат: %d с" % [ceili(abilities.effect_left), ceili(cooldown)]
	elif abilities.effect_left > 0.0 and [Characters.Kind.ARCANIST, Characters.Kind.RUNES].has(abilities.kind):
		ability_status.text = "Активно: %d сек. · Откат: %d сек." % [ceili(abilities.effect_left), ceili(cooldown)]
	elif cooldown > 0.0:
		ability_status.text = "Перезарядка: %d сек." % ceili(cooldown)
	elif ability_hint_left > 0.0:
		ability_status.text = "Подойди ближе к врагам"
	elif abilities.kind == Characters.Kind.RUNES:
		ability_status.text = "Готово · %s · Рун: %d" % [GameSettings.ability_hint(), rune_count]
	else:
		ability_status.text = "Готово · %s" % GameSettings.ability_hint()


func update_eva_hud(cooldown: float) -> void:
	var eva := abilities.eva
	if player.get("is_dead"):
		ability_status.text = "Ева отключена"
		ability_progress.value = 0.0
	elif eva.active_left > 0.0:
		ability_progress.max_value = eva.active_duration
		ability_progress.value = eva.active_left
		ability_status.text = "Активен: %d с" % ceili(eva.active_left)
		if eva.variant == Characters.EvaVariant.UNIT_00:
			ability_status.text += " · Щит: %d HP" % ceili(eva.shield_budget)
		elif eva.is_beast():
			ability_status.text += " · " + ("Рывок · %s" % GameSettings.ability_hint() if eva.dash_available else "Рывок использован")
	elif eva.variant == Characters.EvaVariant.UNIT_01:
		ability_progress.max_value = eva.BERSERK_RECOVERY
		ability_progress.value = eva.BERSERK_RECOVERY - eva.berserk_recovery
		if eva.berserk_recovery > 0.0:
			ability_status.text = "Откат берсерка: %d с" % ceili(eva.berserk_recovery)
		else:
			ability_status.text = "Берсерк при HP < 30%" if eva.berserk_armed else "Восстанови минимум 55% HP"
	else:
		ability_progress.max_value = abilities.get_cooldown()
		ability_progress.value = ability_progress.max_value - cooldown
		ability_status.text = "Активация через %d с" % ceili(cooldown)


func shared_interaction_hint() -> bool:
	return GameSettings.active_pad < 0 and GameSettings.altar_button_hint() == GameSettings.chest_button_hint()


func altar_has_priority() -> bool:
	if event_runtime.plan.is_empty() or event_runtime.sites.is_empty() or int(event_runtime.plan.kind) not in [
		ArenaEventDirector.Kind.ALTAR, ArenaEventDirector.Kind.CURSED_CACHE,
	]:
		return false
	var site_distance: float = player.global_position.distance_to(event_runtime.sites[0].global_position)
	if site_distance > ArenaEventRuntime.INTERACT_RANGE:
		return false
	if not is_instance_valid(build_chest):
		return true
	var chest_distance := player.global_position.distance_to(build_chest.global_position)
	return chest_distance > BuildChest.OPEN_RANGE or site_distance <= chest_distance


func _input(event: InputEvent) -> void:
	if not is_instance_valid(player) or player.is_dead or run_results_open or event_runtime.plan.is_empty():
		return
	if not event.is_action_pressed(&"interact_altar"):
		return
	if int(event_runtime.plan.kind) not in [ArenaEventDirector.Kind.ALTAR, ArenaEventDirector.Kind.CURSED_CACHE] or event_runtime.sites.is_empty():
		return
	if event.is_action_pressed(&"open_chest") and not altar_has_priority():
		return
	get_viewport().set_input_as_handled()
	interact_expansion_site()


func _unhandled_input(event: InputEvent) -> void:
	if player.get("is_dead") or run_results_open:
		return
	var potion_pressed: bool = (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_Q)
	potion_pressed = potion_pressed or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_LEFT_SHOULDER)
	if potion_pressed:
		get_viewport().set_input_as_handled()
		use_potion()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and GameSettings.current_aim_mode() == GameSettings.AimMode.MOUSE_CLICK:
		get_viewport().set_input_as_handled()
		if manual_ready:
			cast_character_spell()
			spell_timer.start()
		return
	if event.is_action_pressed("open_chest"):
		get_viewport().set_input_as_handled()
		open_build_chest()
		return
	if not event.is_action_pressed("character_ability"):
		return
	get_viewport().set_input_as_handled()
	var activated := abilities.activate()
	if activated and "sacrifice_seal" in discoveries.curses:
		player.health = maxf(1.0, player.health - player.max_health * 0.08)
		update_health_ui(player.health, player.max_health)
	if not activated and abilities.eva == null and abilities.cooldown_left <= 0.0:
		ability_hint_left = 1.8
	update_ability_hud(0.0)


func queue_build_chest() -> void:
	earned_chests += 1
	spawn_build_chest()


func spawn_build_chest() -> void:
	if earned_chests <= 0 or is_instance_valid(build_chest) or player.get("is_dead"):
		return
	if build_ranks.values().all(func(rank: int) -> bool: return rank >= MAX_BUILD_RANK) and run_traits.available_sigils().is_empty():
		return

	var chest_point := arena.free_point(Rect2(-620, -345, 1240, 690), player.global_position, 220.0, 85.0)
	earned_chests -= 1
	build_chest = BuildChest.new()
	build_chest.name = "BuildChest"
	build_chest.position = to_local(chest_point)
	add_child(build_chest)
	update_build_hud()


func open_build_chest() -> void:
	if not is_instance_valid(build_chest) or build_chest.global_position.distance_to(player.global_position) > BuildChest.OPEN_RANGE:
		return

	build_chest.queue_free()
	build_chest = null
	if achievement_run:
		Achievements.add_stat("chests")
	update_build_hud()
	open_choice("Сундук с реликвиями", "Выбери печать или усили ветку. Две ветки II уровня открывают синергию.")
	var branch_ids := BUILD_BRANCHES.keys().filter(func(id: String) -> bool: return build_ranks[id] < MAX_BUILD_RANK)
	var sigils := run_traits.draft(run_traits.available_sigils(), 1)
	var branches := branch_ids.map(func(id: String) -> Dictionary: return {"id": id})
	for option in run_traits.draft_upgrades(branches, 3 - sigils.size(), player_level):
		var id: String = option.id
		var rank: int = build_ranks[id]
		if rank == MAX_BUILD_RANK:
			continue
		var branch: Dictionary = BUILD_BRANCHES[id]
		var description: String = branch["mastery"] if rank + 1 == MAX_BUILD_RANK else branch["description"]
		for synergy in BUILD_SYNERGIES:
			if rank + 1 != BUILD_SYNERGY_RANK or id not in [synergy["first"], synergy["second"]]:
				continue
			var partner: String = synergy["second"] if id == synergy["first"] else synergy["first"]
			if build_ranks[partner] >= BUILD_SYNERGY_RANK:
				description += "\n%s — %s" % [synergy["name"], synergy["effect"]]
		var card := {
			"id": id,
			"name": "%s · %d/%d" % [branch["name"], rank + 1, MAX_BUILD_RANK],
			"description": description,
		}
		add_choice_card(card, choose_build_upgrade.bind(id), branch["color"])
	for id in sigils:
		var sigil: Dictionary = RunTraits.SIGILS[id]
		add_choice_card({"id": id, "name": sigil["name"], "description": sigil["effect"], "icon_fallback": 10}, choose_sigil.bind(id), sigil["color"])
	reward_grid.get_child(0).grab_focus()


func choose_sigil(id: String) -> void:
	if not RunTraits.SIGILS.has(id) or run_traits.sigils.has(id):
		return
	run_traits.sigils.append(id)
	run_traits.learn(id)
	if achievement_run:
		Achievements.record_max("sigils", run_traits.sigils.size())
	match id:
		"echo":
			abilities.shorten_cooldown(0.87)
		"reach":
			attack_range_multiplier *= 1.15
		"jade":
			player.max_health += 16.0
			player.restore_health(player.max_health * 0.18)
		"pulse":
			cooldown_multiplier *= 0.90
	update_spell_interval()
	update_attack_range_hud()
	update_build_hud()
	spawn_build_chest()
	finish_upgrade_choice()


func choose_build_upgrade(id: String) -> void:
	run_traits.learn(id)
	if not build_ranks.has(id) or build_ranks[id] >= MAX_BUILD_RANK:
		return
	build_ranks[id] += 1
	if achievement_run and BUILD_SYNERGIES.any(func(pair: Dictionary) -> bool: return has_build_synergy(pair["first"], pair["second"])):
		Achievements.record_max("synergy", 1)
	if id == "vitality":
		player.max_health += 20.0
		player.health += 20.0
		update_health_ui(player.health, player.max_health)
		if build_ranks[id] == MAX_BUILD_RANK:
			player.incoming_damage_multiplier *= 0.88
	update_spell_interval()
	spawn_build_chest()
	update_build_hud()
	finish_upgrade_choice()


func has_build_synergy(first: String, second: String) -> bool:
	return build_ranks[first] >= BUILD_SYNERGY_RANK and build_ranks[second] >= BUILD_SYNERGY_RANK


func autoattack_playback_speed() -> float:
	return 1.0 / clampf(cooldown_multiplier, 0.5, 1.5)


func sustained_attack_interval_scale() -> float:
	var evolution_scale := 1.0 - evolutions.tempo * 0.04
	if evolutions.vow == "berserker" and player.health < player.max_health * 0.35:
		evolution_scale *= 0.88
	return maxf(0.44, evolution_scale * cooldown_multiplier * event_attack_interval_scale * (1.0 - 0.03 * run_traits.rhythm) * (0.82 if has_build_synergy("power", "tempo") else 1.0))


func base_spell_interval() -> float:
	var base := 3.0 if abilities.eva != null else BASE_COOLDOWN
	if abilities.kind == Characters.Kind.ICE:
		base = BASE_COOLDOWN * 0.92
	elif abilities.kind == Characters.Kind.THUNDER:
		base = BASE_COOLDOWN * 1.12
	elif abilities.kind == Characters.Kind.RUNES:
		base = BASE_COOLDOWN * 1.10
	elif abilities.kind == Characters.Kind.FRIEREN:
		base = 1.4
	elif abilities.kind == Characters.Kind.MARIN:
		base = 1.18
	elif jinwoo_combat != null:
		base = 1.06
	elif abilities.kind == Characters.Kind.CAPRI:
		base = 1.12
	return base


func update_spell_interval() -> void:
	var base := base_spell_interval()
	var form := abilities.eva.attack_interval_scale() if abilities.eva != null else 1.0
	var interval := base * sustained_attack_interval_scale() * form
	if not spell_timer.is_stopped():
		var ratio := spell_timer.time_left / spell_timer.wait_time
		spell_timer.start(maxf(0.01, interval * ratio))
	spell_timer.wait_time = interval


func record_build_discovery(id: String) -> void:
	RunDiscoveries.discover(id, achievement_run and not tutorial_run)
	BuildFeedback.reveal(self, player, id)


func interact_expansion_site() -> void:
	if event_runtime.plan.is_empty() or event_runtime.sites.is_empty():
		return
	var kind: int = event_runtime.plan.kind
	if kind not in [ArenaEventDirector.Kind.ALTAR, ArenaEventDirector.Kind.CURSED_CACHE]:
		return
	var site := event_runtime.sites[0]
	if player.global_position.distance_squared_to(site.global_position) > ArenaEventRuntime.INTERACT_RANGE ** 2:
		show_combat_feedback("Подойди к объекту ближе")
		return
	if choice_overlay.visible or get_tree().paused:
		return
	site.retire(true)
	if event_runtime.debug:
		achievement_run = false
	record_build_discovery("altar_event" if kind == ArenaEventDirector.Kind.ALTAR else "cursed_cache")
	end_random_event(true, kind == ArenaEventDirector.Kind.ALTAR)
	if kind == ArenaEventDirector.Kind.CURSED_CACHE:
		show_cursed_offer()
	else:
		show_altar_deals()


func show_altar_deals() -> void:
	var options := RunDiscoveries.DEALS.keys()
	if player.max_health < 55.0:
		options.erase("flesh")
		options.erase("soul")
	if discoveries.curses.size() >= 3:
		options.erase("void_deal")
	if crit_chance >= CombatStats.MAX_CRIT_CHANCE - 0.01:
		options.erase("defense")
	if uses_berserk():
		options.erase("exchange")
		options.erase("conductor")
	if current_experience < 3:
		options.erase("knowledge")
	if cooldown_multiplier <= MIN_AUTOATTACK_COOLDOWN_SCALE:
		options.erase("soul")
	var preference: String = {"glass": "blood", "swift": "soul", "warden": "flesh", "mystic": "conductor",
		"hunter": "defense", "harvester": "knowledge"}.get(run_traits.origin, "blood")
	open_choice("Алтарь сделок", "Выбери сделку либо уйди. Цена списывается сразу.")
	for _index in range(mini(2, options.size())):
		var index := options.find(preference) if _index == 0 and options.has(preference) else run_traits.rng.randi_range(0, options.size() - 1)
		var id: String = options.pop_at(index)
		add_choice_card(RunDiscoveries.card(id, RunDiscoveries.DEALS, "Сделка"), take_altar_deal.bind(id), Color("#B897EC"))
	add_choice_card({"id": "back", "name": "Уйти", "description": "Ничего не менять."}, finish_upgrade_choice, Color("#998AB5"))
	reward_grid.get_child(reward_grid.get_child_count() - 1).grab_focus()


func take_altar_deal(id: String) -> void:
	match id:
		"flesh":
			change_build_max_health(player.max_health - 18.0)
			if abilities.kind == Characters.Kind.RUNES and rune_count < MAX_RUNES:
				rune_count += 1
			elif not has_sweep_attack() and projectile_count < MAX_PROJECTILES:
				projectile_count += 1
			else:
				damage_multiplier *= 1.16
		"blood":
			player.health = maxf(1.0, player.health * 0.70)
			update_health_ui(player.health, player.max_health)
			damage_multiplier *= 1.14
		"soul":
			change_build_max_health(player.max_health - 12.0)
			cooldown_multiplier *= 0.87
		"defense":
			player.incoming_damage_multiplier *= 1.12
			crit_chance = minf(CombatStats.MAX_CRIT_CHANCE, crit_chance + 0.08)
		"knowledge":
			current_experience -= ceili(current_experience * 0.40)
			update_experience_ui()
			match run_traits.rng.randi_range(0, 2):
				0: damage_multiplier *= 1.14
				1:
					attack_range_multiplier *= 1.12
					update_attack_range_hud()
				2: cooldown_multiplier *= 0.88
		"void_deal":
			var options := eligible_curses()
			if discoveries.curses.size() >= 3 or options.is_empty():
				return
			player.move_speed *= 0.92
			discoveries.deals.append(id)
			record_build_discovery(id)
			take_cursed_relic(options[run_traits.rng.randi_range(0, options.size() - 1)])
			return
		"exchange":
			abilities.shorten_cooldown(1.15)
			damage_multiplier *= 1.18
		"conductor":
			damage_multiplier *= 0.90
			upgrade_ultimate(0.16)
	update_spell_interval()
	discoveries.deals.append(id)
	record_build_discovery(id)
	show_combat_feedback(RunDiscoveries.DEALS[id][0])
	finish_upgrade_choice()


func eligible_curses() -> Array:
	return RunDiscoveries.CURSES.keys().filter(func(id: String) -> bool:
		return id not in discoveries.curses and (id != "sacrifice_seal" or abilities.eva == null)
	)


func show_cursed_offer() -> void:
	var options := eligible_curses()
	if discoveries.curses.size() >= 3 or options.is_empty():
		finish_upgrade_choice()
		return
	open_choice("Проклятая реликвия", "Дар действует до конца забега. Можно отказаться.")
	for _index in range(mini(2, options.size())):
		var id: String = options.pop_at(run_traits.rng.randi_range(0, options.size() - 1))
		add_choice_card(RunDiscoveries.card(id, RunDiscoveries.CURSES, "Проклятие"), take_cursed_relic.bind(id), Color("#D578A9"))
	add_choice_card({"id": "back", "name": "Отказаться", "description": "Оставить реликвии нетронутыми."}, finish_upgrade_choice, Color("#998AB5"))
	reward_grid.get_child(reward_grid.get_child_count() - 1).grab_focus()


func take_cursed_relic(id: String) -> void:
	if not RunDiscoveries.CURSES.has(id) or id in discoveries.curses or discoveries.curses.size() >= 3:
		return
	discoveries.curses.append(id)
	match id:
		"abyss_heart":
			damage_multiplier *= 1.65
			change_build_max_health(player.max_health * 0.70)
		"broken_hourglass":
			cooldown_multiplier /= 1.40
			player.move_speed *= 0.85
		"cursed_echo":
			cooldown_multiplier *= 1.20
		"glass_crown":
			crit_chance = minf(CombatStats.MAX_CRIT_CHANCE, crit_chance + 0.15)
			crit_damage = minf(CombatStats.MAX_CRIT_DAMAGE, crit_damage + 0.20)
			player.incoming_damage_multiplier *= 1.25
		"sacrifice_seal":
			if not uses_berserk():
				abilities.shorten_cooldown(0.70)
		"abyss_eye":
			apply_vow_area_upgrade(1.50)
			cooldown_multiplier *= 1.25
		"blood_coin":
			player.healing_multiplier *= 0.70
		"phantom_chains":
			change_build_max_health(player.max_health * 0.80)
			player.dodge_chance = minf(CombatStats.MAX_DODGE_CHANCE, player.dodge_chance + 0.15)
		"unstable_core":
			player.incoming_damage_multiplier *= 1.15
	update_spell_interval()
	record_build_discovery(id)
	show_combat_feedback(RunDiscoveries.CURSES[id][0])
	update_build_hud()
	finish_upgrade_choice()


func change_build_max_health(value: float) -> void:
	player.max_health = maxf(25.0, value)
	player.health = minf(player.health, player.max_health)
	update_health_ui(player.health, player.max_health)


func update_discovered_synergies() -> void:
	for id: String in RunDiscoveries.SYNERGIES:
		if id in discoveries.synergies:
			continue
		var required: Dictionary = RunDiscoveries.SYNERGIES[id][3]
		if not required.keys().all(func(key: String) -> bool: return run_traits.rank(key) >= required[key]):
			continue
		discoveries.synergies.append(id)
		record_build_discovery(id)
		show_combat_feedback("Синергия · " + RunDiscoveries.SYNERGIES[id][0])
	update_build_hud()


func show_vow_evolution() -> void:
	pending_vow_evolution = false
	open_choice("Эволюция обета", "Выбери специализацию · %s" % RunTraits.ORIGINS[run_traits.origin].name)
	for id: String in RunEvolutions.VOWS[run_traits.origin]:
		add_choice_card(RunEvolutions.card(id, "Эволюция обета"), choose_vow_evolution.bind(id), RunTraits.ORIGINS[run_traits.origin].color)
	reward_grid.get_child(0).grab_focus()


func choose_vow_evolution(id: String) -> void:
	if not evolutions.vow.is_empty() or id not in RunEvolutions.VOWS[run_traits.origin]:
		return
	evolutions.vow = id
	record_build_discovery(id)
	run_traits.specialization = RunEvolutions.AFFINITY[id]
	match id:
		"crusher":
			crit_chance = minf(CombatStats.MAX_CRIT_CHANCE, crit_chance + 0.06)
			crit_damage = minf(CombatStats.MAX_CRIT_DAMAGE, crit_damage + 0.15)
		"energy_lord":
			if not uses_berserk():
				upgrade_ultimate(0.16)
		"resonator":
			abilities.ultimate_power_scale = 1.15
		"bastion":
			player.max_health += 24.0
			player.restore_health(24.0)
			player.incoming_damage_multiplier *= 0.90
		"phantom_guard":
			player.dodge_chance = minf(CombatStats.MAX_DODGE_CHANCE, player.dodge_chance + 0.09)
		"sniper":
			attack_range_multiplier *= 1.12
			update_attack_range_hud()
		"space_lord":
			apply_vow_area_upgrade()
	update_build_hud()
	show_combat_feedback(RunEvolutions.DATA[id][0])
	finish_upgrade_choice()


func finish_upgrade_choice() -> void:
	close_choice()
	update_discovered_synergies()
	if pending_boss_reward:
		pending_boss_reward = false
		show_boss_reward()
	elif pending_vow_evolution:
		show_vow_evolution()
	elif pending_cursed_offer:
		pending_cursed_offer = false
		show_cursed_offer()
	elif pending_quest_reward:
		pending_quest_reward = false
		if not show_quest_reward_cards():
			check_level_up()
	else:
		check_level_up()


func create_build_hud(canvas: CanvasLayer) -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel.name = "BuildHUD"
	panel.offset_left = 12
	panel.offset_right = 230
	panel.offset_top = -88
	panel.offset_bottom = -10
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	use_hud_style(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(panel)

	var content := VBoxContainer.new()
	panel.add_child(content)
	build_status = Label.new()
	build_status.add_theme_font_size_override("font_size", 14)
	build_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_status.add_theme_color_override("font_color", Color("#F7DAA3"))
	content.add_child(build_status)
	build_synergy_status = Label.new()
	build_synergy_status.add_theme_font_size_override("font_size", 14)
	build_synergy_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_synergy_status.add_theme_color_override("font_color", Color("#C6E8FF"))
	content.add_child(build_synergy_status)
	chest_status = Label.new()
	chest_status.add_theme_font_size_override("font_size", 14)
	chest_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(chest_status)
	content.add_child(attack_range_label)
	update_build_hud()


func update_build_hud() -> void:
	build_status.text = "Мощь %d · Темп %d · Стойкость %d" % [
		build_ranks["power"], build_ranks["tempo"], build_ranks["vitality"],
	]
	var active_synergies := PackedStringArray()
	for synergy in BUILD_SYNERGIES:
		if has_build_synergy(synergy["first"], synergy["second"]):
			active_synergies.append(synergy["name"])
	if not run_traits.origin.is_empty():
		var origin: Dictionary = RunTraits.ORIGINS[run_traits.origin]
		active_synergies.insert(0, "Обет · %s" % origin.name)
	if not evolutions.vow.is_empty():
		active_synergies.insert(0, RunEvolutions.DATA[evolutions.vow][0])
	if not evolutions.weapon.is_empty():
		active_synergies.insert(0, RunEvolutions.DATA[evolutions.weapon][0])
	for id in discoveries.synergies:
		active_synergies.append(RunDiscoveries.SYNERGIES[id][0])
	for id in discoveries.curses:
		active_synergies.append(RunDiscoveries.CURSES[id][0])
	for id in discoveries.legacies:
		active_synergies.append(RunDiscoveries.LEGACIES[id][0])
	build_synergy_status.visible = not active_synergies.is_empty()
	build_synergy_status.text = ""
	build_synergy_status.tooltip_text = ""
	if not active_synergies.is_empty():
		build_synergy_status.text = active_synergies[0]
		if active_synergies.size() > 1:
			build_synergy_status.text += " · ещё %d" % (active_synergies.size() - 1)
		build_synergy_status.tooltip_text = "\n".join(active_synergies)
	if not run_traits.sigils.is_empty():
		var prefix := "" if build_synergy_status.text.is_empty() else build_synergy_status.text + " · "
		build_synergy_status.text = "%sПечатей %d" % [prefix, run_traits.sigils.size()]
		build_synergy_status.visible = true
	chest_status.text = "Сундук · 2 испытания или босс"
	if is_instance_valid(build_chest):
		chest_status.text = "Сундук · %s рядом" % GameSettings.chest_button_hint()
	elif build_ranks.values().all(func(rank: int) -> bool: return rank >= MAX_BUILD_RANK) and run_traits.available_sigils().is_empty():
		chest_status.text = "Билд полностью развит"


func spawn_experience_magnet(for_test: bool = false) -> void:
	if player.is_dead or run_results_open or is_instance_valid(experience_magnet):
		return
	if not for_test and get_tree().get_node_count_in_group("experience_orbs") < 4:
		magnet_timer.start(randf_range(32.0, 50.0))
		return

	var box := Rect2(-1150.0, -690.0, 2300.0, 1380.0)
	if for_test:
		box = box.intersection(Rect2(player.global_position - Vector2(220, 170), Vector2(440, 340)))
	var at := arena.free_point(box, player.global_position, 110.0 if for_test else 185.0, 62.0)
	if not arena.is_clear(at, 62.0):
		magnet_timer.start(randf_range(32.0, 50.0))
		return
	experience_magnet = PickupArt.new()
	experience_magnet.name = "ExperienceMagnet"
	experience_magnet.icon = 1
	experience_magnet.accent = Color("#FFD48F")
	experience_magnet.position = to_local(at)
	if for_test:
		experience_magnet.add_to_group("arena_test_effects")
	add_child(experience_magnet)
	magnet_timer.stop()
	magnet_hint.show()


func update_experience_magnet() -> void:
	if not is_instance_valid(experience_magnet) or player.is_dead or run_results_open:
		return
	var offset := experience_magnet.global_position - player.global_position
	var distance := offset.length()
	if distance > 32.0:
		var arrows := ["→", "↘", "↓", "↙", "←", "↖", "↑", "↗"]
		var index := posmod(roundi(offset.angle() / (TAU / 8.0)), 8)
		magnet_hint.text = "Магнит %s" % arrows[index]
		return

	clear_experience_magnet()
	magnet_timer.start(randf_range(122.0, 177.0))
	if achievement_run:
		Achievements.add_stat("magnets")
	for orb in get_tree().get_nodes_in_group("experience_orbs"):
		orb.attraction_speed = maxf(orb.attraction_speed, 450.0)
	magnet_hint.text = "Магнит: сферы летят к тебе"
	magnet_hint.show()
	var hide_timer := get_tree().create_timer(2.2, false)
	hide_timer.timeout.connect(func() -> void:
		if not is_instance_valid(experience_magnet):
			magnet_hint.hide()
	)


func clear_experience_magnet() -> void:
	if is_instance_valid(experience_magnet):
		experience_magnet.queue_free()
	experience_magnet = null
	magnet_hint.hide()
	magnet_timer.stop()


func create_magnet_hint(canvas: CanvasLayer) -> void:
	magnet_hint = Label.new()
	magnet_hint.add_theme_font_size_override("font_size", 13)
	magnet_hint.add_theme_color_override("font_color", Color("#FFE3A7"))
	magnet_hint.add_theme_color_override("font_outline_color", Color("#161222"))
	magnet_hint.add_theme_constant_override("outline_size", 6)
	magnet_hint.hide()
	alert_stack.add_child(magnet_hint)


func update_slime_wall() -> void:
	if run_seconds >= next_slime_wall and get_tree().get_node_count_in_group("slime_walls") == 0:
		if not is_instance_valid(active_boss) and not (quest_active and current_quest_index == 3) and event_runtime.allows_slime_wall():
			arena_slime_wall = SlimeWall.new()
			arena_slime_wall.top_level = true
			arena_slime_wall.target = player
			arena_slime_wall.passed_cleanly.connect(_on_clean_slime_wall)
			add_child(arena_slime_wall)
			next_slime_wall = run_seconds + randf_range(100.0, 132.0)
	var wall := get_tree().get_first_node_in_group("slime_walls") as SlimeWall
	if wall == null:
		wall_alert.hide()
		return
	var time_left := wall.time_until_player()
	wall_alert.visible = time_left > -0.45
	if wall_alert.visible:
		var timing := "%d с" % ceili(time_left) if time_left > 0.5 else "СЕЙЧАС"
		wall_alert.text = "%s Волна слаймов · %s\nИщи зелёный просвет" % [direction_hint(-wall.direction), timing]


func _on_clean_slime_wall() -> void:
	if achievement_run:
		Achievements.add_stat("clean_walls")


func _run_arena_test(action: Callable) -> void:
	if player.get("is_dead"):
		return
	test_status.text = ""
	var result: Variant = action.call()
	if result is bool and not result:
		if test_status.text.is_empty():
			test_status.text = "Недоступно во время обычного боя или испытания."
		return
	achievement_run = false
	if test_status.text.is_empty():
		test_status.text = "Выполнено · достижения отключены."


func on_boss_impact(at: Vector2, strength: float) -> void:
	if player.is_dead:
		return
	var distance := player.global_position.distance_to(at)
	shake_strength = maxf(shake_strength, strength * (1.0 - smoothstep(70.0, 580.0, distance)))


func update_camera_shake(delta: float) -> void:
	var camera := player.get_node("Camera2D") as Camera2D
	if shake_strength <= 0.0 and camera.offset == Vector2.ZERO:
		return
	shake_phase += delta
	shake_strength = move_toward(shake_strength, 0.0, delta * 39.0)
	camera.offset = Vector2(sin(shake_phase * 93.0), sin(shake_phase * 117.0 + 0.4)) * shake_strength


func create_interface() -> void:
	var canvas := CanvasLayer.new()
	hud_canvas = canvas
	add_child(canvas)
	quest_mage_guide = QuestMageGuide.new()
	quest_mage_guide.name = "QuestMageGuide"
	quest_mage_guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(quest_mage_guide)
	quest_mage_guide.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	alert_stack = VBoxContainer.new()
	alert_stack.name = "ArenaAlerts"
	alert_stack.position = Vector2(14, 68)
	alert_stack.custom_minimum_size.x = 220
	alert_stack.add_theme_constant_override("separation", 3)
	alert_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(alert_stack)
	wall_alert = Label.new()
	wall_alert.add_theme_font_size_override("font_size", 14)
	wall_alert.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wall_alert.add_theme_color_override("font_color", Color("#FFD389"))
	wall_alert.add_theme_color_override("font_outline_color", Color("#160F19"))
	wall_alert.add_theme_constant_override("outline_size", 5)
	wall_alert.hide()
	alert_stack.add_child(wall_alert)
	create_ability_hud(canvas)
	create_magnet_hint(canvas)
	create_build_hud(canvas)
	create_objective_hud(canvas)
	combat_hint = Label.new()
	combat_hint.add_theme_color_override("font_color", Color("#FFD3B8"))
	combat_hint.add_theme_font_size_override("font_size", 13)
	combat_hint.add_theme_constant_override("outline_size", 5)
	combat_hint.hide()
	alert_stack.add_child(combat_hint)
	GameSettings.input_device_changed.connect(update_build_hud)
	add_child(AimReticle.new())

	notification_panel = PanelContainer.new()

	notification_panel.name = "TrialNotice"
	notification_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notification_panel.hide()
	objective_stack.add_child(notification_panel)
	use_hud_style(notification_panel, 0.47)

	var notification_layout := VBoxContainer.new()
	notification_panel.add_child(notification_layout)

	quest_label = Label.new()
	quest_label.text = ""
	quest_label.add_theme_font_size_override("font_size", 15)
	quest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notification_layout.add_child(quest_label)

	quest_description_label = Label.new()
	quest_description_label.text = ""
	quest_description_label.add_theme_font_size_override("font_size", 14)
	quest_description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quest_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notification_layout.add_child(quest_description_label)

	quest_countdown = Label.new()
	quest_countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quest_countdown.add_theme_font_size_override("font_size", 14)
	quest_countdown.hide()
	notification_layout.add_child(quest_countdown)

	rift_progress_bar = ProgressBar.new()
	rift_progress_bar.custom_minimum_size.y = 7
	rift_progress_bar.max_value = RIFT_SEAL_TIME
	rift_progress_bar.value = 0.0
	rift_progress_bar.show_percentage = false
	rift_progress_bar.visible = false
	notification_layout.add_child(rift_progress_bar)

	# Кнопка оставлена для возможных тестов, но четвёртое задание её не использует.
	quest_button = Button.new()
	quest_button.text = "Завершить тестовое задание"
	quest_button.visible = false
	quest_button.pressed.connect(complete_current_quest)
	notification_layout.add_child(quest_button)
	GameSettings.use_navigation_focus_style(quest_button)

	event_label = Label.new()
	event_label.text = "Событие: нет"
	event_label.add_theme_font_size_override("font_size", 14)
	event_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_label.add_theme_color_override("font_outline_color", Color("#171327"))
	event_label.add_theme_constant_override("outline_size", 5)
	event_row = HBoxContainer.new()
	event_row.add_theme_constant_override("separation", 6)
	event_row.hide()
	alert_stack.add_child(event_row)
	event_icon = TextureRect.new()
	event_icon.custom_minimum_size = Vector2(23, 23)
	event_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	event_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	event_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	event_row.add_child(event_icon)
	event_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_row.add_child(event_label)
	event_modifier_label = Label.new()
	event_modifier_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_modifier_label.add_theme_font_size_override("font_size", 14)
	event_modifier_label.add_theme_color_override("font_color", Color("#CEBAFF"))
	event_modifier_label.add_theme_color_override("font_outline_color", Color("#171327"))
	event_modifier_label.add_theme_constant_override("outline_size", 5)
	event_modifier_label.hide()
	alert_stack.add_child(event_modifier_label)

	reward_progress_label = Label.new()
	reward_progress_label.text = ""
	reward_progress_label.add_theme_font_size_override("font_size", 14)
	reward_progress_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reward_progress_label.visible = false
	alert_stack.add_child(reward_progress_label)

	reward_progress_bar = ProgressBar.new()
	reward_progress_bar.custom_minimum_size.y = 6
	reward_progress_bar.max_value = MASS_KILL_INTERVAL
	reward_progress_bar.value = 0.0
	reward_progress_bar.show_percentage = false
	SealFrame.progress(reward_progress_bar)
	reward_progress_bar.visible = false
	alert_stack.add_child(reward_progress_bar)

	# Полноэкранная вспышка для уникальной способности.
	flash_overlay = ColorRect.new()
	flash_overlay.color = Color.WHITE
	flash_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_overlay.visible = false
	flash_overlay.modulate.a = 0.0
	flash_overlay.z_index = 100
	canvas.add_child(flash_overlay)

	var bottom_hud := PanelContainer.new()

	bottom_hud.anchor_left = 0.5
	bottom_hud.anchor_right = 0.5
	bottom_hud.anchor_top = 1.0
	bottom_hud.anchor_bottom = 1.0

	bottom_hud.name = "VitalsHUD"
	bottom_hud.offset_left = -181
	bottom_hud.offset_right = 181
	bottom_hud.offset_top = -66
	bottom_hud.offset_bottom = -10
	bottom_hud.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bottom_hud.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE

	use_hud_style(bottom_hud)
	canvas.add_child(bottom_hud)

	var vitals_row := HBoxContainer.new()
	vitals_row.add_theme_constant_override("separation", 12)
	vitals_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_hud.add_child(vitals_row)
	create_revive_hud(vitals_row)
	var bottom_layout := VBoxContainer.new()
	bottom_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_layout.add_theme_constant_override("separation", 3)
	bottom_layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vitals_row.add_child(bottom_layout)
	create_potion_hud(vitals_row)

	level_label = Label.new()
	level_label.text = "Уровень: 1"
	level_label.add_theme_font_size_override("font_size", 14)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom_layout.add_child(level_label)

	health_bar_holder = Control.new()
	health_bar_holder.custom_minimum_size.y = 19.0
	health_bar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_layout.add_child(health_bar_holder)
	health_bar = ProgressBar.new()
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_bar.max_value = player.max_health
	health_bar.value = player.health
	health_bar.show_percentage = false
	health_bar_holder.add_child(health_bar)
	health_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	SealFrame.progress(health_bar, Color("#6BDD98"))
	health_fill = health_bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	health_bar.add_theme_stylebox_override("fill", health_fill)
	health_values = Label.new()
	health_values.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	health_values.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	health_values.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_values.add_theme_font_size_override("font_size", 14)
	health_values.add_theme_color_override("font_outline_color", Color("#151224"))
	health_values.add_theme_constant_override("outline_size", 3)
	health_bar.add_child(health_values)
	health_values.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	experience_bar = ProgressBar.new()
	experience_bar.custom_minimum_size.y = 6
	experience_bar.show_percentage = false
	SealFrame.progress(experience_bar, Color("#A779E0"))
	bottom_layout.add_child(experience_bar)

	update_experience_ui()
	update_health_ui(player.health, player.max_health)

	modal_layer = CanvasLayer.new()
	modal_layer.layer = 2
	modal_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(modal_layer)
	pause_menu = preload("res://scenes/main_menu/pause_menu.tscn").instantiate()
	modal_layer.add_child(pause_menu)
	pause_menu.visibility_changed.connect(update_pause_stats)
	pause_menu.connect("end_run_requested", end_run_from_pause)

	choice_overlay = ColorRect.new()
	choice_overlay.name = "ChoiceOverlay"
	choice_overlay.set_script(RewardShortcuts)
	choice_overlay.connect("picked", pick_card)
	GameSettings.input_device_changed.connect(update_reward_hint)
	choice_overlay.color = Color(0.029, 0.014, 0.060, 0.78)
	choice_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	choice_overlay.hide()
	modal_layer.add_child(choice_overlay)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.follow_focus = true
	choice_overlay.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	var card_panel := PanelContainer.new()
	var card_back := StyleBoxFlat.new()
	card_back.bg_color = Color("#100C1E", 0.98)
	card_back.shadow_color = Color("#08050E", 0.8)
	card_back.shadow_size = 14
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		card_back.set_content_margin(side, 23)
	card_panel.add_theme_stylebox_override("panel", card_back)
	center.add_child(card_panel)

	card_container = VBoxContainer.new()
	card_container.add_theme_constant_override("separation", 24)
	card_panel.add_child(card_container)
	SealFrame.border(card_panel)
	get_viewport().size_changed.connect(fit_reward_grid)
	
	# --------------------------------------------------
	# ПАНЕЛЬ ТЕСТИРОВАНИЯ ИСПЫТАНИЙ
	# --------------------------------------------------

	var test_panel := PanelContainer.new()
	test_panel.name = "ArenaTestPanel"
	test_panel.position = Vector2(14, 150)
	test_panel.custom_minimum_size = Vector2(158, 0)
	_refresh_test_panel(test_panel)
	GameSettings.settings_saved.connect(_refresh_test_panel.bind(test_panel))

	use_hud_style(test_panel)
	canvas.add_child(test_panel)

	var test_layout := VBoxContainer.new()
	test_panel.add_child(test_layout)

	var test_toggle := Button.new()
	test_toggle.name = "TestPanelToggle"
	test_toggle.text = "Тесты арены  ▸"
	test_toggle.tooltip_text = "Развернуть панель тестирования"
	test_toggle.toggle_mode = true
	test_toggle.custom_minimum_size.y = 32.0
	test_layout.add_child(test_toggle)
	GameSettings.use_navigation_focus_style(test_toggle)

	var test_scroll := ScrollContainer.new()
	test_scroll.name = "TestPanelBody"
	test_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	test_scroll.follow_focus = true
	test_scroll.hide()
	test_layout.add_child(test_scroll)
	var test_body := VBoxContainer.new()
	test_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	test_scroll.add_child(test_body)
	var testing_notice := Label.new()
	testing_notice.text = "Запуск теста отключает достижения до конца забега."
	testing_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	testing_notice.add_theme_font_size_override("font_size", 13)
	test_body.add_child(testing_notice)
	var build_panel := canvas.get_node("BuildHUD") as PanelContainer
	var place_tests := func() -> void:
		var top := maxf(145.0, alert_stack.position.y + alert_stack.size.y + 9.0)
		if notification_panel.visible and notification_panel.global_position.x < 330.0:
			top = maxf(top, notification_panel.global_position.y + notification_panel.size.y + 9.0)
		var bottom := build_panel.position.y - 8.0
		test_panel.position.y = minf(top, maxf(0.0, bottom - 70.0))
		var remaining := maxf(22.0, bottom - test_panel.position.y - 52.0)
		test_scroll.custom_minimum_size = Vector2(277.0, minf(remaining, test_body.get_combined_minimum_size().y))
		test_panel.call_deferred("reset_size")
	alert_stack.resized.connect(place_tests, CONNECT_DEFERRED)
	build_panel.resized.connect(place_tests, CONNECT_DEFERRED)
	notification_panel.resized.connect(place_tests, CONNECT_DEFERRED)
	notification_panel.visibility_changed.connect(place_tests, CONNECT_DEFERRED)
	get_viewport().size_changed.connect(place_tests, CONNECT_DEFERRED)
	place_tests.call_deferred()
	test_toggle.toggled.connect(func(expanded: bool) -> void:
		test_scroll.visible = expanded
		test_toggle.text = "Тесты арены  ▾" if expanded else "Тесты арены  ▸"
		test_toggle.tooltip_text = "Свернуть панель тестирования" if expanded else "Развернуть панель тестирования"
		place_tests.call_deferred()
	)

	var test_grid := GridContainer.new()
	test_grid.columns = 2
	test_grid.add_theme_constant_override("h_separation", 7)
	test_grid.add_theme_constant_override("v_separation", 6)
	test_body.add_child(test_grid)
	var actions := {
		"Тест: Портал": start_test_quest.bind(0),
		"Тест: Кристаллы": start_test_quest.bind(1),
		"Тест: Маги": start_test_quest.bind(2),
		"Тест: Шторм": start_test_quest.bind(3),
		ArenaBoss.FORGE_NAME: start_test_boss.bind(0),
		ArenaBoss.ECLIPSE_NAME: start_test_boss.bind(1),
		"Волна слаймов": test_slime_wave,
		"Залп метеоритов": test_meteor_volley,
		"Магнит и сферы": test_experience_magnet,
		"Огненный шар": test_fireball,
		"Арканная вспышка": test_arcane_flash,
	}
	for label in actions:
		var button := Button.new()
		button.text = label
		button.custom_minimum_size = Vector2(119, 27)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 13)
		button.pressed.connect(_run_arena_test.bind(actions[label]))
		test_grid.add_child(button)
		GameSettings.use_navigation_focus_style(button)

	var stop_test_button := Button.new()
	stop_test_button.text = "Остановить тест"
	stop_test_button.custom_minimum_size.y = 28
	stop_test_button.add_theme_font_size_override("font_size", 13)
	stop_test_button.pressed.connect(_run_arena_test.bind(stop_test_encounter))
	test_body.add_child(stop_test_button)
	GameSettings.use_navigation_focus_style(stop_test_button)
	test_status = Label.new()
	test_status.add_theme_font_size_override("font_size", 12)
	test_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	test_body.add_child(test_status)
	create_event_debug_controls(test_body)
	create_build_debug_controls(test_body)
	create_boss_attack_controls(test_body)
	create_performance_controls(test_body)
	test_body.minimum_size_changed.connect(place_tests, CONNECT_DEFERRED)


func _refresh_test_panel(panel: Control) -> void:
	panel.visible = GameSettings.values["trial_panel"] and not tutorial_run


func create_boss_attack_controls(body: VBoxContainer) -> void:
	var chooser := OptionButton.new()
	chooser.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	chooser.add_item("Боссы · отдельные атаки")
	var attacks := [
		["Кузня · Пепельный обстрел", "Кузня · Кузнечный удар", "Кузня · Магматический разлом",
			"Кузня · Волна жара", "Кузня · Извержение", "Кузня · Поток пламени", "Кузня · Перегрев"],
		["Ткачиха · скачок и луч", "Ткачиха · кольцо и всплески", "Ткачиха · перекрёстные лучи", "Ткачиха · паутина арены"],
	]
	for boss_index in range(attacks.size()):
		for pattern in range(attacks[boss_index].size()):
			chooser.add_item(attacks[boss_index][pattern], boss_index * 16 + pattern)
	body.add_child(chooser)

	var setup := HBoxContainer.new()
	body.add_child(setup)
	var range_pick := OptionButton.new()
	range_pick.add_item("Как спавн")
	range_pick.add_item("Близко", 150)
	range_pick.add_item("Средне", 290)
	range_pick.add_item("Далеко", 520)
	setup.add_child(range_pick)
	var phase := CheckButton.new()
	phase.text = "½ HP"
	setup.add_child(phase)
	var geometry := CheckButton.new()
	geometry.text = "Хитбоксы"
	body.add_child(geometry)

	chooser.item_selected.connect(func(selection: int) -> void:
		var id := chooser.get_item_id(selection)
		chooser.select(0)
		if selection > 0:
			var distance := 0 if range_pick.selected == 0 else range_pick.get_selected_id()
			_run_arena_test(start_test_boss_attack.bind(id >> 4, id % 16, phase.button_pressed, geometry.button_pressed, distance))
	)


func start_test_boss_attack(boss_index: int, pattern: int, half_health := false, show_geometry := false, distance := 0) -> bool:
	var special_index := 6 if boss_index == 0 else 3
	if pattern < 0 or pattern > special_index or not start_test_boss(boss_index):
		return false
	achievement_run = false
	active_boss.attack_rehearsal = true
	active_boss.show_damage_geometry = show_geometry
	if distance > 0:
		for index in range(16):
			var axis := Vector2.from_angle(index * TAU / 16.0)
			var spot: Vector2 = player.global_position + axis * distance
			if arena.is_clear(spot, active_boss.body_radius() + 8.0):
				active_boss.global_position = spot
				break
	if half_health or pattern == special_index:
		active_boss.health = active_boss.max_health * 0.5
	if pattern == special_index:
		active_boss.begin_special_phase()
	else:
		active_boss.prepare_attack(pattern)
	return true


func create_performance_controls(body: VBoxContainer) -> void:
	var chooser := OptionButton.new()
	chooser.add_item("Нагрузка · выбери число врагов")
	for count in [100, 250, 500]:
		chooser.add_item("%d врагов · 6 с замера" % count, count)
	body.add_child(chooser)
	chooser.item_selected.connect(func(index: int) -> void:
		var count := chooser.get_item_id(index)
		chooser.select(0)
		if index > 0:
			_run_arena_test(start_performance_test.bind(count))
	)


func start_performance_test(count: int) -> bool:
	if is_instance_valid(get_node_or_null("ArenaProfile")) or quest_active or is_instance_valid(active_boss):
		return false
	achievement_run = false
	var measure := ArenaProfile.new()
	measure.name = "ArenaProfile"
	add_child(measure)
	measure.begin(self, count)
	return true


func create_build_debug_controls(body: VBoxContainer) -> void:
	var chooser := OptionButton.new()
	chooser.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	chooser.custom_minimum_size.x = 240.0
	chooser.add_item("Билды · выбери действие")
	var actions: Array = [["Пересчитать и показать билд", "inspect", ""],
		["Сбросить временные эффекты", "clear", ""], ["Открыть галерею иконок", "gallery", ""]]
	for id: String in RunTraits.ORIGINS:
		actions.append(["Обет · " + RunTraits.ORIGINS[id].name, "origin", id])
	for id: String in RunTraits.CARD_DATA:
		actions.append(["Улучшение · " + id, "card", id])
	for id: String in RunEvolutions.DATA:
		actions.append([RunEvolutions.DATA[id][0], "evolution", id])
	for id: String in RunDiscoveries.SYNERGIES:
		actions.append([RunDiscoveries.SYNERGIES[id][0], "synergy", id])
	for id: String in RunDiscoveries.CURSES:
		actions.append([RunDiscoveries.CURSES[id][0], "curse", id])
	for id: String in RunDiscoveries.ELITES:
		actions.append([RunDiscoveries.ELITES[id][0], "elite", id])
	for id: String in RunDiscoveries.LEGACIES:
		actions.append([RunDiscoveries.LEGACIES[id][0], "legacy", id])
	actions.append(["Создать алтарь", "altar", ""])
	actions.append(["Создать проклятый сундук", "cache", ""])
	for entry: Array in actions:
		chooser.add_item(entry[0])
	body.add_child(chooser)
	chooser.item_selected.connect(func(index: int) -> void:
		chooser.select(0)
		if index > 0:
			var row: Array = actions[index - 1]
			_run_arena_test(apply_build_debug.bind(row[1], row[2]))
	)


func apply_build_debug(action: String, id: String) -> bool:
	if player.is_dead or run_results_open or choice_overlay.visible:
		return false
	achievement_run = false
	match action:
		"origin":
			if not run_traits.origin.is_empty():
				test_status.text = "Для нового обета начни новый забег."
				return false
			choose_origin(id)
		"card":
			choose_upgrade(id, 10)
		"evolution":
			if RunEvolutions.VOWS.get(run_traits.origin, []).has(id) and evolutions.vow.is_empty():
				choose_vow_evolution(id)
			elif RunEvolutions.SPELLS.get(abilities.kind, {}).has(id):
				evolutions.weapon = id
			else:
				test_status.text = "Нужен совместимый герой или исходный обет."
				return false
		"synergy":
			if not discoveries.synergies.has(id):
				discoveries.synergies.append(id)
		"curse":
			take_cursed_relic(id)
		"elite":
			spawn_champion(arena.free_point(Rect2(-500, -340, 1000, 680), player.global_position, 145.0, 35.0), 0.0, true, id)
		"legacy":
			choose_boss_relic(id)
		"altar":
			return start_test_event(ArenaEventDirector.Kind.ALTAR, false, 0)
		"cache":
			return start_test_event(ArenaEventDirector.Kind.CURSED_CACHE, false, 0)
		"clear":
			clear_vow_effects()
			evolutions.tempo = 0
			evolutions.empower_attack = false
			update_spell_interval()
		"inspect":
			var offers: Dictionary = RunEvolutions.SPELLS.get(abilities.kind, {})
			var requirements := PackedStringArray()
			for spell in offers:
				requirements.append("%s %s" % [RunEvolutions.DATA[spell][0], offers[spell]])
			test_status.text = "%s\nРанги: %s\nЭволюции: %s" % [build_summary(), run_traits.purchases, " · ".join(requirements)]
		"gallery":
			open_build_gallery()
	update_build_hud()
	return true


func open_build_gallery() -> void:
	var window := AcceptDialog.new()
	window.title = "Библиотека артов"
	window.process_mode = Node.PROCESS_MODE_ALWAYS
	window.exclusive = true
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(682, 440)
	var grid := GridContainer.new()
	grid.columns = 8
	scroll.add_child(grid)
	window.add_child(scroll)
	for index in range(64):
		for width in [32, 48]:
			var icon := TextureRect.new()
			icon.texture = BuildArt.tile(index)
			icon.custom_minimum_size = Vector2(width, width)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			grid.add_child(icon)
	add_child(window)
	get_tree().paused = true
	window.popup_centered()
	var dismiss := func() -> void:
		get_tree().paused = false
		window.queue_free()
	window.confirmed.connect(dismiss)
	window.canceled.connect(dismiss)


func create_event_debug_controls(body: VBoxContainer) -> void:
	var chooser := OptionButton.new()
	chooser.add_theme_font_size_override("font_size", 12)
	for row in ArenaEventDirector.EVENTS:
		chooser.add_item(row[0])
	chooser.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	body.add_child(chooser)
	var seed_row := HBoxContainer.new()
	body.add_child(seed_row)
	var fixed_seed := CheckBox.new()
	fixed_seed.text = "Фикс. сид"
	seed_row.add_child(fixed_seed)
	var seed_field := SpinBox.new()
	seed_field.min_value = 0.0
	seed_field.max_value = 2147483647.0
	seed_field.value = 42.0
	seed_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_row.add_child(seed_field)
	var launch := Button.new()
	launch.text = "Запустить событие"
	launch.pressed.connect(func() -> void:
		_run_arena_test(start_test_event.bind(chooser.selected, fixed_seed.button_pressed, int(seed_field.value))))
	body.add_child(launch)
	var weights := Button.new()
	weights.text = "Веса и ограничения"
	weights.pressed.connect(show_event_debug_weights)
	body.add_child(weights)
	for button in [chooser, fixed_seed, launch, weights]:
		GameSettings.use_navigation_focus_style(button)


func show_event_debug_weights() -> void:
	var rows := event_director.inspect_weights(event_context())
	var lines := PackedStringArray()
	for row in rows:
		var data: Array = ArenaEventDirector.EVENTS[row.kind]
		var availability: String = "%.2f" % row.weight if row.reason.is_empty() else row.reason
		lines.append("%s · %s · %s" % [data[0], ArenaEventDirector.RARITIES[data[4]], availability])
	var window := AcceptDialog.new()
	window.title = "Генератор событий"
	window.borderless = true
	window.ok_button_text = "Закрыть"
	window.dialog_text = "ГЕНЕРАТОР СОБЫТИЙ\n\n" + "\n".join(lines)
	var dialog_theme := Theme.new()
	var surface := StyleBoxFlat.new()
	surface.bg_color = Color("#151024", 0.98)
	surface.border_color = Color("#9272BE")
	surface.set_border_width_all(1)
	surface.content_margin_left = 21.0
	surface.content_margin_right = 21.0
	surface.content_margin_top = 14.0
	surface.content_margin_bottom = 12.0
	dialog_theme.set_stylebox(&"panel", &"AcceptDialog", surface)
	window.theme = dialog_theme
	window.confirmed.connect(window.queue_free)
	window.canceled.connect(window.queue_free)
	add_child(window)
	SealFrame.dress(window.get_ok_button(), SealFrame.VIOLET, false, true)
	window.popup_centered()



# --------------------------------------------------
# ОТРИСОВКА АРЕНЫ
# --------------------------------------------------

func create_arena_scenery() -> void:
	var field := Vector2(ARENA_WIDTH, ARENA_HEIGHT)
	var scenery := ColorRect.new()
	scenery.name = "ArenaFloor"
	scenery.size = field + Vector2(520.0, 500.0)
	scenery.position = -scenery.size / 2.0
	scenery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scenery.z_index = -10
	var landscape := ShaderMaterial.new()
	landscape.shader = preload("res://resources/arena_floor.gdshader")
	landscape.set_shader_parameter("show_lightning", GameSettings.values["screen_flashes"])
	landscape.set_shader_parameter("landscape", preload("res://art/arena/storm-cliffs-hd.png"))
	landscape.set_shader_parameter("scenery_size", scenery.size)
	var walkable_size := field - Vector2.ONE * SCENERY_FLOOR_INSET * 2.0
	landscape.set_shader_parameter("walkable_size", walkable_size)
	landscape.set_shader_parameter("art_floor_start", ArenaLayout.ART_FLOOR_START)
	landscape.set_shader_parameter("art_floor_end", ArenaLayout.ART_FLOOR_END)
	arena.set_rock_boundary(walkable_size, scenery.size)
	scenery.material = landscape
	add_child(scenery)

	# Show scenery past the walls when the player reaches the perimeter.
	var camera: Camera2D = player.get_node("Camera2D")
	camera.limit_left = roundi(scenery.position.x)
	camera.limit_right = -camera.limit_left
	camera.limit_top = roundi(scenery.position.y)
	camera.limit_bottom = -camera.limit_top
