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
var animation_time: float = 0.0
var walk_phase: float = 0.0
var hurt_flash: float = 0.0

func _physics_process(delta: float) -> void:
    animation_time += delta
    var was_on_floor := is_on_floor()
    if not was_on_floor:
        velocity.y += GRAVITY * delta
    var direction := Input.get_axis("move_left", "move_right")
    if direction != 0.0:
        facing = 1 if direction > 0.0 else -1
        walk_phase += delta * 11.0
    else:
        walk_phase += delta * 2.0
    velocity.x = direction * MOVE_SPEED
    if Input.is_action_just_pressed("jump") and was_on_floor:
        velocity.y = JUMP_SPEED
    if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
        attack_cooldown = ATTACK_COOLDOWN
        attack_flash = 0.24
        attack_requested.emit()
    if Input.is_action_just_pressed("skill") and skill_cooldown <= 0.0 and not GameState.unlocked_techniques.is_empty():
        skill_cooldown = SKILL_COOLDOWN
        attack_flash = 0.32
        skill_requested.emit()
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    skill_cooldown = maxf(0.0, skill_cooldown - delta)
    hurt_cooldown = maxf(0.0, hurt_cooldown - delta)
    hurt_flash = maxf(0.0, hurt_flash - delta)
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
    hurt_flash = 0.24
    health_changed.emit()
    queue_redraw()

func _draw() -> void:
    var skin := Color("#d9a477")
    var gi := Color("#263d52")
    var gi_light := Color("#49667a")
    var sash := Color("#c63b32")
    var on_ground := is_on_floor()
    var moving := absf(velocity.x) > 15.0 and on_ground
    var bob := sin(animation_time * 3.0) * 1.5 if not moving and on_ground else 0.0
    var stride := sin(walk_phase) * 9.0 if moving else 0.0
    var jump_pose := not on_ground
    var guarding := Input.is_action_pressed("block")
    var attacking := attack_flash > 0.0
    var tint := Color("#fff0c4") if hurt_flash > 0.0 and int(animation_time * 22.0) % 2 == 0 else Color.WHITE

    # Ground shadow and animated feet.
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 1.0))
    draw_ellipse(Vector2(0, -1), Vector2(20, 4), Color(0.02, 0.03, 0.04, 0.30))
    var rear_leg_x := -5.0 - stride * 0.55 if moving else -7.0
    var front_leg_x := 5.0 + stride * 0.55 if moving else 7.0
    if jump_pose:
        rear_leg_x -= 4.0
        front_leg_x += 3.0
    draw_line(Vector2(-5, -20 + bob), Vector2(rear_leg_x, -5), gi, 9.0)
    draw_line(Vector2(5, -20 + bob), Vector2(front_leg_x, -5), gi, 9.0)
    draw_rect(Rect2(rear_leg_x - 7, -7, 14, 6), Color("#e7dfcf"))
    draw_rect(Rect2(front_leg_x - 7, -7, 14, 6), Color("#e7dfcf"))

    # Karate jacket and belt.
    draw_rect(Rect2(-12, -53 + bob, 24, 31), tint * gi)
    draw_colored_polygon(PackedVector2Array([Vector2(-10, -51 + bob), Vector2(0, -34 + bob), Vector2(10, -51 + bob), Vector2(5, -22 + bob), Vector2(-5, -22 + bob)]), tint * gi_light)
    draw_line(Vector2(-10, -34 + bob), Vector2(10, -34 + bob), sash, 4.0)
    draw_line(Vector2(0, -35 + bob), Vector2(0, -26 + bob), Color("#f2e8d7"), 2.0)

    # Back arm, shoulder, and animated guard/strike arm.
    var back_arm_end := Vector2(-17.0, -25.0 + bob + (stride * 0.25))
    draw_line(Vector2(-9, -47 + bob), back_arm_end, gi, 8.0)
    draw_circle(back_arm_end, 4.5, skin)
    var front_start := Vector2(9.0, -46.0 + bob)
    var front_end := Vector2(17.0 * float(facing), -27.0 + bob)
    if guarding:
        front_end = Vector2(24.0 * float(facing), -47.0 + bob)
    elif attacking:
        front_end = Vector2(36.0 * float(facing), -43.0 + bob)
    elif jump_pose:
        front_end = Vector2(18.0 * float(facing), -54.0 + bob)
    draw_line(front_start, front_end, gi_light, 9.0)
    draw_circle(front_end, 5.0, skin)

    # Head, hair, eyes and signature red headband.
    draw_circle(Vector2(0, -64 + bob), 12.0, tint * skin)
    draw_rect(Rect2(-12, -72 + bob, 24, 5), sash)
    draw_rect(Rect2(-10, -76 + bob, 20, 5), Color("#211d1a"))
    draw_rect(Rect2(4.0 * facing - 2.0, -66 + bob, 3, 3), Color("#171717"))
    draw_line(Vector2(-5, -57 + bob), Vector2(5, -57 + bob), Color("#6e392d"), 2.0)

    # Block aura and short strike trail are purely visual; hit logic remains unchanged.
    if guarding:
        draw_arc(Vector2(13.0 * facing, -43 + bob), 28.0, -1.2, 1.2, 18, Color(0.45, 0.82, 0.95, 0.9), 3.0)
    if attacking:
        var trail_color := Color(1.0, 0.82, 0.35, clampf(attack_flash * 4.0, 0.0, 0.9))
        draw_line(Vector2(18.0 * facing, -43 + bob), Vector2(54.0 * facing, -47 + bob), trail_color, 4.0)
        draw_circle(Vector2(54.0 * facing, -47 + bob), 4.0, trail_color)
