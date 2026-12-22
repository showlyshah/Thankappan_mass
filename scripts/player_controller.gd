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
const PIXEL := 4.0

var facing: int = 1
var attack_cooldown := 0.0
var hurt_cooldown := 0.0
var attack_flash := 0.0
var skill_cooldown := 0.0
var hurt_flash := 0.0
var animation_clock := 0.0
var rig: Node2D
var arm_back: Node2D
var arm_front: Node2D
var leg_back: Node2D
var leg_front: Node2D
var forearm_front: Node2D
var forearm_back: Node2D
var shin_front: Node2D
var shin_back: Node2D
var torso: Node2D
var head: Node2D

func _ready() -> void:
    _build_pixel_hero()

func _poly(parent: Node2D, points: PackedVector2Array, color: Color) -> Polygon2D:
    var p := Polygon2D.new()
    p.polygon = points
    p.color = color
    parent.add_child(p)
    return p

func _block(parent: Node2D, x: float, y: float, w: float, h: float, color: Color) -> void:
    _poly(parent, PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)]), color)

func _segment(parent: Node2D, length: float, width: float, skin: Color, shade: Color, cloth: Color, is_leg: bool) -> Node2D:
    var part := Node2D.new()
    parent.add_child(part)
    var edge := Color("#25232b")
    _block(part, -width/2-4, -2, width+8, length+8, edge)
    _block(part, -width/2, 0, width, length, cloth if is_leg else skin)
    _block(part, -width/2+4, 4, width-8, length-12, cloth.lightened(0.12) if is_leg else skin.lightened(0.12))
    if is_leg:
        _block(part, -width/2-4, length-12, width+8, 12, Color("#342d32"))
        _block(part, -width/2-4, length-8, width+8, 4, Color("#d6b77c"))
    else:
        _block(part, -width/2-4, length-12, width+8, 12, skin.darkened(0.08))
        _block(part, -width/2-4, length-8, width+8, 4, shade)
    return part

func _build_pixel_hero() -> void:
    rig = Node2D.new()
    rig.name = "Thankappan_64px_Rig"
    rig.position = Vector2(0, -64)
    add_child(rig)
    var skin := Color("#b9784d")
    var skin_light := Color("#e5a16d")
    var gi := Color("#eee6d3")
    var gi_shadow := Color("#b8b5a8")
    var pants := Color("#d8d0bc")
    # Rear limbs are drawn first; each is a separate pivot for real joint movement.
    leg_back = Node2D.new()
    leg_back.position = Vector2(-8, 27)
    rig.add_child(leg_back)
    shin_back = _segment(leg_back, 20, 12, skin, Color("#8d583e"), pants, true)
    shin_back.position = Vector2(0, 17)
    leg_front = Node2D.new()
    leg_front.position = Vector2(7, 27)
    rig.add_child(leg_front)
    shin_front = _segment(leg_front, 20, 12, skin, Color("#8d583e"), pants, true)
    shin_front.position = Vector2(0, 17)
    # Feet: chunky 4px clusters, intentionally aligned to the pixel grid.
    _block(leg_back, -8, 34, 20, 8, Color("#342d32"))
    _block(leg_back, 0, 34, 12, 4, Color("#b98b59"))
    _block(leg_front, -8, 34, 20, 8, Color("#342d32"))
    _block(leg_front, 0, 34, 12, 4, Color("#b98b59"))
    # Tunic body and folds.
    torso = Node2D.new()
    rig.add_child(torso)
    _block(torso, -16, -3, 32, 36, Color("#28232b"))
    _block(torso, -12, -3, 24, 32, gi)
    _block(torso, -12, 1, 8, 24, Color("#fff8e8"))
    _block(torso, 4, 3, 8, 24, gi_shadow)
    _block(torso, -4, 1, 8, 24, Color("#d7d1c4"))
    _block(torso, -12, 27, 24, 5, Color("#6d3f2b"))
    _block(torso, -4, 27, 8, 5, Color("#e2b85f"))
    _block(torso, -12, 8, 4, 12, Color("#a8a69d"))
    # Head and hair silhouette.
    head = Node2D.new()
    head.position = Vector2(0, -19)
    rig.add_child(head)
    _block(head, -12, -15, 24, 24, Color("#28202a"))
    _block(head, -8, -15, 16, 24, skin)
    _block(head, -8, -11, 8, 12, skin_light)
    _block(head, -12, -19, 24, 8, Color("#211d27"))
    _block(head, -16, -15, 8, 12, Color("#211d27"))
    _block(head, 8, -15, 8, 12, Color("#211d27"))
    _block(head, -8, -7, 4, 4, Color("#fff0cf"))
    _block(head, 4, -7, 4, 4, Color("#fff0cf"))
    _block(head, -4, -3, 8, 4, Color("#50302a"))
    _block(head, -4, 5, 8, 4, Color("#5d302b"))
    _block(head, -12, -23, 16, 4, Color("#c28a3e"))
    _block(head, 4, -23, 8, 4, Color("#e8bd69"))
    # Separate shoulders, upper arms, forearms and fists.
    arm_back = Node2D.new()
    arm_back.position = Vector2(-13, 2)
    rig.add_child(arm_back)
    forearm_back = _segment(arm_back, 17, 10, skin, Color("#8d583e"), gi, false)
    forearm_back.position = Vector2(0, 13)
    _block(arm_back, -7, 27, 16, 8, skin)
    arm_front = Node2D.new()
    arm_front.position = Vector2(13, 2)
    rig.add_child(arm_front)
    forearm_front = _segment(arm_front, 17, 10, skin, Color("#8d583e"), gi, false)
    forearm_front.position = Vector2(0, 13)
    _block(arm_front, -7, 27, 16, 8, skin_light)
    # Cuff and belt details, crisp 4px pixel clusters.
    _block(arm_front, -7, 10, 14, 5, Color("#c8c3b5"))
    _block(arm_back, -7, 10, 14, 5, Color("#c8c3b5"))
    _block(torso, -16, 30, 32, 4, Color("#3e2a25"))
    _block(torso, 4, 30, 8, 4, Color("#e4b65f"))

func _physics_process(delta: float) -> void:
    animation_clock += delta
    var on_floor := is_on_floor()
    if not on_floor:
        velocity.y += GRAVITY * delta
    var direction := Input.get_axis("move_left", "move_right")
    if direction != 0.0:
        facing = 1 if direction > 0.0 else -1
    velocity.x = direction * MOVE_SPEED
    if Input.is_action_just_pressed("jump") and on_floor:
        velocity.y = JUMP_SPEED
    if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
        attack_cooldown = ATTACK_COOLDOWN
        attack_flash = 0.34
        attack_requested.emit()
    if Input.is_action_just_pressed("skill") and skill_cooldown <= 0.0 and not GameState.unlocked_techniques.is_empty():
        skill_cooldown = SKILL_COOLDOWN
        attack_flash = 0.46
        skill_requested.emit()
    attack_cooldown = maxf(0.0, attack_cooldown-delta)
    skill_cooldown = maxf(0.0, skill_cooldown-delta)
    hurt_cooldown = maxf(0.0, hurt_cooldown-delta)
    hurt_flash = maxf(0.0, hurt_flash-delta)
    attack_flash = maxf(0.0, attack_flash-delta)
    move_and_slide()
    _animate_rig(direction)
    queue_redraw()

func _animate_rig(direction: float) -> void:
    if not is_instance_valid(rig):
        return
    rig.scale.x = float(facing)
    var moving := absf(direction) > 0.05 and is_on_floor()
    var phase := animation_clock * 10.5
    var swing := sin(phase)
    var jump_pose := not is_on_floor()
    var attack_pose := attack_flash > 0.0
    var guard := Input.is_action_pressed("block")
    if moving:
        leg_front.rotation = swing * 0.58
        leg_back.rotation = -swing * 0.58
        arm_front.rotation = -swing * 0.48
        arm_back.rotation = swing * 0.48
        forearm_front.rotation = maxf(0.0, swing) * 0.42
        forearm_back.rotation = maxf(0.0, -swing) * 0.42
        shin_front.rotation = maxf(0.0, -swing) * 0.72
        shin_back.rotation = maxf(0.0, swing) * 0.72
    else:
        var breathe := sin(animation_clock * 3.2) * 0.035
        leg_front.rotation = 0.0
        leg_back.rotation = 0.0
        shin_front.rotation = 0.0
        shin_back.rotation = 0.0
        arm_front.rotation = breathe
        arm_back.rotation = -breathe
        forearm_front.rotation = 0.0
        forearm_back.rotation = 0.0
    if jump_pose:
        leg_front.rotation = -0.65
        leg_back.rotation = 0.55
        shin_front.rotation = 0.85
        shin_back.rotation = 0.65
        forearm_front.rotation = -0.3
        forearm_back.rotation = 0.3
        arm_front.rotation = -0.95
        arm_back.rotation = 0.95
    if guard:
        arm_front.rotation = -1.15
        arm_back.rotation = -0.65
        forearm_front.rotation = -0.35
        forearm_back.rotation = -0.25
    if attack_pose:
        var attack_t := 1.0 - attack_flash / 0.34
        arm_front.rotation = lerpf(-0.35, -1.85, clampf(attack_t * 2.0, 0.0, 1.0))
        forearm_front.rotation = -0.45
        leg_front.rotation = -0.12
        leg_back.rotation = 0.18
    if hurt_flash > 0.0:
        rig.modulate = Color("#ffb5a6")
        rig.rotation = sin(animation_clock * 42.0) * 0.08
    else:
        rig.modulate = Color.WHITE
        rig.rotation = 0.0
    rig.position.y = -64.0 + (sin(animation_clock * 21.0) * 2.0 if moving else sin(animation_clock * 2.8) * 0.7)

func receive_hit(raw_damage: float) -> void:
    if hurt_cooldown > 0.0:
        return
    var damage := raw_damage * (BLOCK_DAMAGE_FACTOR if Input.is_action_pressed("block") else 1.0)
    GameState.damage_player(damage)
    hurt_cooldown = 0.65
    hurt_flash = 0.32
    health_changed.emit()

func _draw() -> void:
    draw_rect(Rect2(-20, -4, 40, 8), Color(0.02, 0.03, 0.04, 0.26))
