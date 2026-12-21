extends CharacterBody2D
class_name ThankappanPlayer

signal attack_started

@export var move_speed: float = 300.0
@export var jump_velocity: float = -520.0
@export var attack_duration: float = 0.18

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing: int = 1
var attack_time_left: float = 0.0

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y += gravity * delta

    var direction := Input.get_axis("move_left", "move_right")
    if direction != 0.0:
        facing = 1 if direction > 0.0 else -1
    velocity.x = direction * move_speed

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity

    if Input.is_action_just_pressed("attack") and attack_time_left <= 0.0:
        attack_time_left = attack_duration
        attack_started.emit()

    attack_time_left = maxf(0.0, attack_time_left - delta)
    move_and_slide()
    queue_redraw()

func _draw() -> void:
    # Temporary code-drawn stand-in; the approved hero sprite will replace this
    # only after the sprite sheet and animation states are integrated.
    var skin := Color("#d9a477")
    var cloth := Color("#263d52")
    var sash := Color("#c63b32")
    draw_rect(Rect2(-12, -57, 24, 27), skin)
    draw_rect(Rect2(-15, -31, 30, 27), cloth)
    draw_rect(Rect2(-16, -11, 13, 11), Color("#e6e0d2"))
    draw_rect(Rect2(3, -11, 13, 11), Color("#e6e0d2"))
    draw_rect(Rect2(-16, -35, 32, 5), sash)
    draw_rect(Rect2(5 if facing > 0 else -9, -49, 3, 3), Color("#171717"))
    if attack_time_left > 0.0:
        var fist_x := 26.0 * float(facing)
        draw_rect(Rect2(fist_x - 6.0, -36.0, 12.0, 10.0), skin)
        draw_arc(Vector2(0, -34), 37.0, -0.7 if facing > 0 else PI - 0.7, 0.7 if facing > 0 else PI + 0.7, 12, Color("#f3d27a"), 3.0)
