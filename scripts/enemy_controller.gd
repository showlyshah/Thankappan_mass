extends CharacterBody2D
class_name PrototypeEnemy

signal defeated(enemy: PrototypeEnemy)

const GRAVITY := 1200.0
var is_boss: bool = false
var max_hp: float = 30.0
var hp: float = 30.0
var damage: float = 7.0
var move_speed: float = 90.0
var attack_range: float = 62.0
var attack_timer: float = 0.0
var hurt_flash: float = 0.0
var target: Node2D
var boss_name: String = "Forest Guardian"
var boss_attack_interval: float = 1.35
var animation_time: float = 0.0
var attack_pose: float = 0.0
var facing: int = -1

func setup(boss: bool, stage_number: int, hero: Node2D) -> void:
    is_boss = boss
    target = hero
    if is_boss:
        boss_name = "Stone-Fist Karan" if stage_number == 1 else "Monsoon Warden"
        max_hp = 120.0 if stage_number == 1 else 119.0
        damage = 11.0
        move_speed = 75.0 if stage_number == 1 else 90.0
        attack_range = 88.0
        attack_timer = 0.0
        boss_attack_interval = 1.35 if stage_number == 1 else 1.15
    else:
        max_hp = 30.0 if stage_number == 1 else 38.0
        damage = 6.0 if stage_number == 1 else 7.0
        move_speed = 85.0 if stage_number == 1 else 105.0
    hp = max_hp

func _physics_process(delta: float) -> void:
    animation_time += delta
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    attack_timer = maxf(0.0, attack_timer - delta)
    hurt_flash = maxf(0.0, hurt_flash - delta)
    attack_pose = maxf(0.0, attack_pose - delta)
    if is_instance_valid(target):
        var dx := target.global_position.x - global_position.x
        if absf(dx) > 2.0:
            facing = 1 if dx > 0.0 else -1
        if absf(dx) > attack_range:
            velocity.x = signf(dx) * move_speed
        else:
            velocity.x = 0.0
            if attack_timer <= 0.0:
                attack_timer = boss_attack_interval if is_boss else 1.8
                attack_pose = 0.32 if is_boss else 0.22
                if target.has_method("receive_hit"):
                    target.receive_hit(damage)
    move_and_slide()
    queue_redraw()

func take_hit(amount: float) -> void:
    hp = maxf(0.0, hp - amount)
    hurt_flash = 0.16
    if hp <= 0.0:
        defeated.emit(self)
        queue_free()
    queue_redraw()

func _draw() -> void:
    var body_color := Color("#a44c35") if is_boss else Color("#6f7650")
    var trim_color := Color("#e0b56c") if is_boss else Color("#b7a06a")
    if hurt_flash > 0.0:
        body_color = Color("#fff0c4")
    var width := 48.0 if is_boss else 30.0
    var height := 66.0 if is_boss else 43.0
    var moving := absf(velocity.x) > 12.0
    var phase := animation_time * (7.0 if moving else 2.0)
    var bob := absf(sin(phase)) * 2.0 if moving else sin(phase) * 1.0
    var stride := sin(phase) * (10.0 if is_boss else 7.0) if moving else 0.0
    draw_ellipse(Vector2(0, -1), Vector2(width * 0.55, 4), Color(0.02, 0.03, 0.04, 0.30))
    # Legs with a heavier, wider stance for bosses.
    var leg_spread := 10.0 if is_boss else 6.0
    draw_line(Vector2(-leg_spread * 0.45, -height * 0.42 + bob), Vector2(-leg_spread - stride, -4), body_color.darkened(0.18), 9.0 if is_boss else 6.0)
    draw_line(Vector2(leg_spread * 0.45, -height * 0.42 + bob), Vector2(leg_spread + stride, -4), body_color.darkened(0.18), 9.0 if is_boss else 6.0)
    # Torso, shoulder guards and waist sash.
    draw_rect(Rect2(-width * 0.5, -height + 12 + bob, width, height - 22), body_color)
    draw_rect(Rect2(-width * 0.5 - 3, -height + 16 + bob, width + 6, 9 if is_boss else 5), trim_color)
    draw_line(Vector2(-width * 0.5, -height * 0.42 + bob), Vector2(width * 0.5, -height * 0.42 + bob), Color("#342d29"), 5.0)
    # Guarding or striking arms.
    var arm_y := -height * 0.62 + bob
    var reach := 17.0 if is_boss else 12.0
    var strike := attack_pose > 0.0
    var front_end := Vector2(float(facing) * (reach + (22.0 if strike else 0.0)), arm_y + (5.0 if strike else 12.0))
    draw_line(Vector2(-float(facing) * width * 0.32, arm_y), Vector2(-float(facing) * (width * 0.5 + 5.0), arm_y + 18.0 + stride * 0.2), body_color, 8.0 if is_boss else 6.0)
    draw_line(Vector2(float(facing) * width * 0.32, arm_y), front_end, body_color.lightened(0.12), 9.0 if is_boss else 7.0)
    draw_circle(front_end, 5.0 if is_boss else 3.5, trim_color)
    # Head and eyes.
    draw_rect(Rect2(-width * 0.30, -height - 7 + bob, width * 0.60, 17), body_color.lightened(0.12))
    draw_rect(Rect2(-width * 0.24, -height - 1 + bob, 5, 4), Color("#fff0c4"))
    draw_rect(Rect2(width * 0.08, -height - 1 + bob, 5, 4), Color("#fff0c4"))
    if is_boss:
        draw_colored_polygon(PackedVector2Array([Vector2(-15, -height - 7 + bob), Vector2(-9, -height - 19 + bob), Vector2(-3, -height - 7 + bob)]), trim_color)
        draw_colored_polygon(PackedVector2Array([Vector2(3, -height - 7 + bob), Vector2(9, -height - 19 + bob), Vector2(15, -height - 7 + bob)]), trim_color)
    # Health bar remains stable and readable above each enemy.
    draw_rect(Rect2(-width * 0.5 - 3, -height - 29, width + 6, 6), Color("#20252a"))
    draw_rect(Rect2(-width * 0.5 - 3, -height - 29, (width + 6) * (hp / max_hp), 6), Color("#dc4d42"))
