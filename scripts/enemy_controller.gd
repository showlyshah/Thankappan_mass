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
var stage_number_placeholder: bool = false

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
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    attack_timer = maxf(0.0, attack_timer - delta)
    hurt_flash = maxf(0.0, hurt_flash - delta)
    if is_instance_valid(target):
        var dx := target.global_position.x - global_position.x
        if absf(dx) > attack_range:
            velocity.x = signf(dx) * move_speed
        else:
            velocity.x = 0.0
            if attack_timer <= 0.0:
                attack_timer = boss_attack_interval if is_boss else 1.8
                if target.has_method("receive_hit"):
                    target.receive_hit(damage)
    move_and_slide()
    queue_redraw()

func take_hit(amount: float) -> void:
    hp = maxf(0.0, hp - amount)
    hurt_flash = 0.12
    if hp <= 0.0:
        defeated.emit(self)
        queue_free()
    queue_redraw()

func _draw() -> void:
    var body_color := Color("#a44c35") if is_boss else Color("#6f7650")
    if hurt_flash > 0.0:
        body_color = Color("#fff0c4")
    var width := 48.0 if is_boss else 30.0
    var height := 66.0 if is_boss else 43.0
    draw_rect(Rect2(-width * 0.5, -height, width, height), body_color)
    draw_rect(Rect2(-width * 0.5 - 3, -height - 8, width + 6, 8), Color("#20252a"))
    draw_rect(Rect2(-width * 0.5 - 3, -height - 8, (width + 6) * (hp / max_hp), 8), Color("#dc4d42"))
    draw_rect(Rect2(-width * 0.25, -height + 13, 5, 5), Color("#f4e7c7"))
    draw_rect(Rect2(width * 0.12, -height + 13, 5, 5), Color("#f4e7c7"))
