extends CharacterBody2D
class_name PrototypeHero

signal attack_requested
signal skill_requested
signal health_changed

const GRAVITY := 1200.0
const MOVE_SPEED := 300.0
const JUMP_SPEED := -620.0
const ATTACK_COOLDOWN := 0.38
const SKILL_COOLDOWN := 2.8
const BLOCK_DAMAGE_FACTOR := 0.25

var facing: int = 1
var attack_cooldown: float = 0.0
var hurt_cooldown: float = 0.0
var attack_flash: float = 0.0
var skill_cooldown: float = 0.0

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    var direction := Input.get_axis("move_left", "move_right")
    if direction != 0.0:
        facing = 1 if direction > 0.0 else -1
    velocity.x = direction * MOVE_SPEED
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_SPEED
    if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
        attack_cooldown = ATTACK_COOLDOWN
        attack_flash = 0.16
        attack_requested.emit()
    if Input.is_action_just_pressed("skill") and skill_cooldown <= 0.0 and not GameState.unlocked_techniques.is_empty():
        skill_cooldown = SKILL_COOLDOWN
        skill_requested.emit()
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    skill_cooldown = maxf(0.0, skill_cooldown - delta)
    hurt_cooldown = maxf(0.0, hurt_cooldown - delta)
    attack_flash = maxf(0.0, attack_flash - delta)
    move_and_slide()
    queue_redraw()

func receive_hit(raw_damage: float) -> void:
    if hurt_cooldown > 0.0:
        return
    var damage := raw_damage
    if Input.is_action_pressed("block"):
        damage *= BLOCK_DAMAGE_FACTOR
    GameState.damage_player(damage)
    hurt_cooldown = 0.65
    health_changed.emit()
    queue_redraw()

func _draw() -> void:
    var skin := Color("#d9a477")
    var cloth := Color("#263d52")
    var sash := Color("#c63b32")
    draw_rect(Rect2(-12, -57, 24, 27), skin)
    draw_rect(Rect2(-15, -31, 30, 27), cloth)
    draw_rect(Rect2(-16, -11, 13, 11), Color("#e6e0d2"))
    draw_rect(Rect2(3, -11, 13, 11), Color("#e6e0d2"))
    draw_rect(Rect2(-16, -35, 32, 5), sash)
    draw_rect(Rect2(5 if facing > 0 else -9, -49, 3, 3), Color("#171717"))
    if Input.is_action_pressed("block"):
        draw_arc(Vector2(0, -30), 35.0, -1.2, 1.2, 16, Color("#80c7dc"), 4.0)
    if attack_flash > 0.0:
        draw_rect(Rect2(22.0 * facing - 6.0, -37, 14, 11), skin)
