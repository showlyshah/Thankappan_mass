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
var attack_pose: float = 0.0
var facing: int = -1
var animated_sprite: AnimatedSprite2D
var animation_clock: float = 0.0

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
    _create_animated_sprite()

func _create_animated_sprite() -> void:
    var atlas_path := "res://assets/sprites/boss_atlas.svg" if is_boss else "res://assets/sprites/enemy_atlas.svg"
    var atlas := load(atlas_path) as Texture2D
    var frames := SpriteFrames.new()
    frames.add_animation("idle")
    frames.set_animation_speed("idle", 3.0)
    frames.set_animation_loop("idle", true)
    frames.add_animation("walk")
    frames.set_animation_speed("walk", 9.0)
    frames.set_animation_loop("walk", true)
    frames.add_animation("attack")
    frames.set_animation_speed("attack", 12.0)
    frames.set_animation_loop("attack", false)
    for frame_index in range(4):
        var frame := AtlasTexture.new()
        frame.atlas = atlas
        frame.region = Rect2(frame_index * 128, 0, 128, 128)
        var animation_name := "idle" if frame_index == 0 else "walk" if frame_index <= 2 else "attack"
        frames.add_frame(animation_name, frame)
    animated_sprite = AnimatedSprite2D.new()
    animated_sprite.name = "EnemySprite"
    animated_sprite.sprite_frames = frames
    animated_sprite.position = Vector2(0, -72 if is_boss else -54)
    animated_sprite.scale = Vector2(1.25, 1.25) if is_boss else Vector2(0.9, 0.9)
    animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    add_child(animated_sprite)
    animated_sprite.play("idle")

func _physics_process(delta: float) -> void:
    animation_clock += delta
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
    _update_animation()
    queue_redraw()

func _update_animation() -> void:
    if not is_instance_valid(animated_sprite):
        return
    animated_sprite.flip_h = facing < 0
    animated_sprite.modulate = Color(1.0, 0.78, 0.72, 1.0) if hurt_flash > 0.0 else Color.WHITE
    var moving := absf(velocity.x) > 12.0
    var bob := absf(sin(animation_clock * 11.0)) * 3.2 if moving else sin(animation_clock * 2.8) * 1.6
    animated_sprite.position.y = (-72.0 if is_boss else -54.0) + bob
    animated_sprite.scale = (Vector2(1.25, 1.25) if is_boss else Vector2(0.9, 0.9))
    if attack_pose > 0.0:
        animated_sprite.scale.x *= 1.08
        animated_sprite.position.x = float(facing) * (9.0 if is_boss else 5.0)
    else:
        animated_sprite.position.x = 0.0
    var next_animation := "attack" if attack_pose > 0.0 else "walk" if moving else "idle"
    if animated_sprite.animation != next_animation:
        animated_sprite.play(next_animation)

func take_hit(amount: float) -> void:
    hp = maxf(0.0, hp - amount)
    hurt_flash = 0.16
    if hp <= 0.0:
        defeated.emit(self)
        queue_free()
    queue_redraw()

func _draw() -> void:
    var width := 56.0 if is_boss else 34.0
    var height := 84.0 if is_boss else 62.0
    draw_circle(Vector2(0, -1), width * 0.42, Color(0.02, 0.03, 0.04, 0.30))
    draw_rect(Rect2(-width * 0.5 - 3, -height - 29, width + 6, 6), Color("#20252a"))
    draw_rect(Rect2(-width * 0.5 - 3, -height - 29, (width + 6) * (hp / max_hp), 6), Color("#dc4d42"))
