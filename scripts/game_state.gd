extends Node

signal stats_changed
signal stage_changed(stage_number: int)

const SAVE_PATH := "user://thankappan_save.cfg"
const BASE_HEALTH := 100.0
const MAX_PERMANENT_HEALTH_BONUS := 20.0
const MAX_KARATE_BONUS := 20.0

var current_stage: int = 1
var coins: int = 0
var max_health: float = BASE_HEALTH
var health: float = BASE_HEALTH
var karate_power: float = 10.0
var permanent_health_bonus: float = 0.0
var permanent_karate_bonus: float = 0.0
var medicine_count: int = 2
var unlocked_techniques: Array[String] = []
var highest_stage_unlocked: int = 1

func _ready() -> void:
    load_progress()

func reset_new_game() -> void:
    current_stage = 1
    coins = 0
    permanent_health_bonus = 0.0
    permanent_karate_bonus = 0.0
    unlocked_techniques.clear()
    highest_stage_unlocked = 1
    medicine_count = 2
    _recalculate_stats()
    health = max_health
    save_progress()
    stats_changed.emit()
    stage_changed.emit(current_stage)

func begin_stage(stage_number: int) -> void:
    current_stage = clampi(stage_number, 1, 2)
    health = max_health
    stage_changed.emit(current_stage)
    stats_changed.emit()

func _recalculate_stats() -> void:
    max_health = BASE_HEALTH + permanent_health_bonus
    karate_power = 10.0 * (1.0 + permanent_karate_bonus / 100.0)
    health = clampf(health, 0.0, max_health)

func damage_player(amount: float) -> void:
    health = maxf(0.0, health - maxf(0.0, amount))
    stats_changed.emit()

func heal_with_medicine() -> bool:
    if medicine_count <= 0 or health >= max_health:
        return false
    var tier_percent := 1.0 if current_stage == 1 else 2.0
    var restored := max_health * tier_percent / 100.0
    health = minf(max_health, health + restored)
    medicine_count -= 1
    stats_changed.emit()
    save_progress()
    return true

func add_coins(amount: int) -> void:
    coins += maxi(0, amount)
    stats_changed.emit()
    save_progress()

func award_technique(technique_name: String) -> void:
    if not unlocked_techniques.has(technique_name):
        unlocked_techniques.append(technique_name)
    save_progress()
    stats_changed.emit()

func complete_current_stage() -> void:
    highest_stage_unlocked = maxi(highest_stage_unlocked, mini(2, current_stage + 1))
    save_progress()

func buy_health_upgrade() -> bool:
    const COST := 50
    if coins < COST or permanent_health_bonus >= MAX_PERMANENT_HEALTH_BONUS:
        return false
    coins -= COST
    permanent_health_bonus = minf(MAX_PERMANENT_HEALTH_BONUS, permanent_health_bonus + 2.0)
    _recalculate_stats()
    save_progress()
    stats_changed.emit()
    return true

func buy_karate_upgrade() -> bool:
    const COST := 50
    if coins < COST or permanent_karate_bonus >= MAX_KARATE_BONUS:
        return false
    coins -= COST
    permanent_karate_bonus = minf(MAX_KARATE_BONUS, permanent_karate_bonus + 2.0)
    _recalculate_stats()
    save_progress()
    stats_changed.emit()
    return true

func save_progress() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("progress", "coins", coins)
    cfg.set_value("progress", "health_bonus", permanent_health_bonus)
    cfg.set_value("progress", "karate_bonus", permanent_karate_bonus)
    cfg.set_value("progress", "medicine_count", medicine_count)
    cfg.set_value("progress", "highest_stage", highest_stage_unlocked)
    cfg.set_value("progress", "techniques", unlocked_techniques)
    cfg.save(SAVE_PATH)

func load_progress() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) != OK:
        _recalculate_stats()
        health = max_health
        return
    coins = int(cfg.get_value("progress", "coins", 0))
    permanent_health_bonus = float(cfg.get_value("progress", "health_bonus", 0.0))
    permanent_karate_bonus = float(cfg.get_value("progress", "karate_bonus", 0.0))
    medicine_count = int(cfg.get_value("progress", "medicine_count", 2))
    highest_stage_unlocked = clampi(int(cfg.get_value("progress", "highest_stage", 1)), 1, 2)
    var saved_techniques = cfg.get_value("progress", "techniques", [])
    unlocked_techniques.clear()
    for item in saved_techniques:
        unlocked_techniques.append(str(item))
    _recalculate_stats()
    health = max_health
