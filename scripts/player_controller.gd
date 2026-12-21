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
var hurt_flash: float = 0.0
var animated_sprite: AnimatedSprite2D
var animation_clock: float = 0.0

func _ready() -> void:
    _create_animated_hero()

func _create_animated_hero() -> void:
    var atlas := load("res://assets/sprites/hero_atlas.svg") as Texture2D
    var frames := SpriteFrames.new()
    frames.add_animation("idle")
    frames.set_animation_speed("idle", 3.0)
    frames.set_animation_loop("idle", true)
    frames.add_animation("run")
    frames.set_animation_speed("run", 11.0)
    frames.set_animation_loop("run", true)
    frames.add_animation("jump")
    frames.set_animation_speed("jump", 1.0)
    frames.set_animation_loop("jump", false)
    frames.add_animation("attack")
    frames.set_animation_speed("attack", 16.0)
    frames.set_animation_loop("attack", false)
    frames.add_animation("guard")
    frames.set_animation_speed("guard", 5.0)
    frames.set_animation_loop("guard", true)
    frames.add_animation("hurt")
    frames.set_animation_speed("hurt", 10.0)
    frames.set_animation_loop("hurt", false)
    for frame_index in range(8):
        var frame := AtlasTexture.new()
        frame.atlas = atlas
        frame.region = Rect2(frame_index * 128, 0, 128, 128)
        var animation_name := "idle" if frame_index == 0 else "run" if frame_index <= 3 else "jump" if frame_index == 4 else "attack" if frame_index <= 5 else "guard" if frame_index == 6 else "hurt"
        frames.add_frame(animation_name, frame)
    animated_sprite = AnimatedSprite2D.new()
    animated_sprite.name = "HeroSprite"
    animated_sprite.sprite_frames = frames
    animated_sprite.position = Vector2(0, -58)
    animated_sprite.scale = Vector2(0.96, 0.96)
    animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    add_child(animated_sprite)
    animated_sprite.play("idle")

func _physics_process(delta: float) -> void:
    animation_clock += delta
    var was_on_floor := is_on_floor()
    if not was_on_floor:
        velocity.y += GRAVITY * delta
    var direction := Input.get_axis("move_left", "move_right")
    if direction != 0.0:
        facing = 1 if direction > 0.0 else -1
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
    _update_animation(was_on_floor, direction)
    queue_redraw()

func _update_animation(was_on_floor: bool, direction: float) -> void:
    if not is_instance_valid(animated_sprite):
        return
    animated_sprite.flip_h = facing < 0
    var bob := sin(animation_clock * 8.0) * 2.2 if absf(velocity.x) > 12.0 and is_on_floor() else sin(animation_clock * 2.5) * 1.2
    animated_sprite.position.y = -58.0 + bob
    animated_sprite.scale = Vector2(0.96, 0.96)
    if not is_on_floor():
        animated_sprite.rotation = clampf(velocity.y / 1800.0, -0.18, 0.18)
    elif attack_flash > 0.0:
        animated_sprite.rotation = -0.08 * float(facing)
        animated_sprite.scale = Vector2(1.04, 0.94)
    else:
        animated_sprite.rotation = 0.0
    if hurt_flash > 0.0:
        _play_animation("hurt")
        animated_sprite.modulate = Color(1.0, 0.82, 0.72, 1.0)
    else:
        animated_sprite.modulate = Color.WHITE
        if attack_flash > 0.0:
            _play_animation("attack")
        elif not is_on_floor():
            _play_animation("jump")
        elif Input.is_action_pressed("block"):
            _play_animation("guard")
        elif absf(direction) > 0.05:
            _play_animation("run")
        else:
            _play_animation("idle")

func _play_animation(animation_name: String) -> void:
    if animated_sprite.animation != animation_name:
        animated_sprite.play(animation_name)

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
    _update_animation(is_on_floor(), 0.0)
    queue_redraw()

func _draw() -> void:
    draw_circle(Vector2(0, -1), 19.0, Color(0.02, 0.03, 0.04, 0.28))
