extends CharacterBody2D
class_name PrototypeEnemy

signal defeated(enemy: PrototypeEnemy)

const GRAVITY := 1200.0
var is_boss := false
var max_hp := 30.0
var hp := 30.0
var damage := 7.0
var move_speed := 90.0
var attack_range := 62.0
var attack_timer := 0.0
var hurt_flash := 0.0
var target: Node2D
var boss_name := "Forest Guardian"
var boss_attack_interval := 1.35
var attack_pose := 0.0
var facing := -1
var animation_clock := 0.0
var rig: Node2D
var arm_front: Node2D
var arm_back: Node2D
var leg_front: Node2D
var leg_back: Node2D
var shin_front: Node2D
var shin_back: Node2D
var forearm_front: Node2D
var forearm_back: Node2D
var body_color := Color("#42634d")
var trim_color := Color("#b8a06a")

func setup(boss: bool, stage_number: int, hero: Node2D) -> void:
    is_boss = boss
    target = hero
    if is_boss:
        boss_name = "Stone-Fist Karan" if stage_number == 1 else "Monsoon Warden"
        max_hp = 120.0 if stage_number == 1 else 119.0
        damage = 11.0
        move_speed = 75.0 if stage_number == 1 else 90.0
        attack_range = 88.0
        boss_attack_interval = 1.35 if stage_number == 1 else 1.15
        body_color = Color("#6c493e") if stage_number == 1 else Color("#345b70")
        trim_color = Color("#e0ae55") if stage_number == 1 else Color("#a3dce0")
    else:
        max_hp = 30.0 if stage_number == 1 else 38.0
        damage = 6.0 if stage_number == 1 else 7.0
        move_speed = 85.0 if stage_number == 1 else 105.0
        body_color = Color("#486b4e") if stage_number == 1 else Color("#3c6471")
        trim_color = Color("#c0a36b")
    hp = max_hp
    _build_pixel_rig()

func _poly(parent: Node2D, points: PackedVector2Array, color: Color) -> void:
    var p := Polygon2D.new()
    p.polygon = points
    p.color = color
    parent.add_child(p)

func _block(parent: Node2D, x: float, y: float, w: float, h: float, color: Color) -> void:
    _poly(parent, PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)]), color)

func _limb(parent: Node2D, length: float, width: float, color: Color, is_leg: bool) -> Node2D:
    var p := Node2D.new()
    parent.add_child(p)
    _block(p,-width/2-4,-2,width+8,length+8,Color("#211f29"))
    _block(p,-width/2,0,width,length,color)
    _block(p,-width/2+4,4,width-8,length-12,color.lightened(0.16))
    _block(p,-width/2-4,length-8,width+8,8,trim_color if is_leg else Color("#d7b98a"))
    return p

func _build_pixel_rig() -> void:
    rig = Node2D.new()
    rig.name = "PixelArtBossRig" if is_boss else "PixelArtEnemyRig"
    rig.position.y = -70.0 if is_boss else -54.0
    add_child(rig)
    var scale_factor := 1.25 if is_boss else 1.0
    rig.scale = Vector2(scale_factor, scale_factor)
    leg_back = Node2D.new()
    leg_back.position = Vector2(-9, 24)
    rig.add_child(leg_back)
    shin_back = _limb(leg_back, 22, 14, body_color.darkened(0.15), true)
    shin_back.position.y = 15
    leg_front = Node2D.new()
    leg_front.position = Vector2(8, 24)
    rig.add_child(leg_front)
    shin_front = _limb(leg_front, 22, 14, body_color, true)
    shin_front.position.y = 15
    _block(leg_back,-10,34,22,9,Color("#29232b"))
    _block(leg_front,-10,34,22,9,Color("#29232b"))
    # Broad torso with armor/tunic plates and visible pixel highlights.
    _block(rig,-21,-10,42,43,Color("#211f29"))
    _block(rig,-17,-10,34,38,body_color)
    _block(rig,-17,-6,10,25,body_color.lightened(0.22))
    _block(rig,7,-5,10,24,body_color.darkened(0.2))
    _block(rig,-17,17,34,6,trim_color)
    _block(rig,-5,17,10,6,Color("#f1d28a"))
    # Head silhouette; bosses get a larger, horned/crested profile.
    _block(rig,-15,-38,30,27,Color("#211f29"))
    _block(rig,-11,-34,22,23,Color("#a9684a") if is_boss else Color("#986247"))
    _block(rig,-15,-42,30,9,Color("#2b2029"))
    _block(rig,-11,-22,6,5,Color("#f3d6a0"))
    _block(rig,5,-22,6,5,Color("#f3d6a0"))
    _block(rig,-5,-14,10,4,Color("#3b2526"))
    if is_boss:
        _block(rig,-21,-47,12,10,trim_color)
        _block(rig,9,-47,12,10,trim_color)
        _block(rig,-7,-50,14,8,Color("#30212a"))
        _block(rig,-25,-4,8,18,trim_color)
        _block(rig,17,-4,8,18,trim_color)
    # Articulated arms with separate elbow pivots.
    arm_back = Node2D.new()
    arm_back.position = Vector2(-18,-4)
    rig.add_child(arm_back)
    forearm_back = _limb(arm_back,18,12,body_color.darkened(0.08),false)
    forearm_back.position.y = 13
    _block(arm_back,-8,26,17,9,Color("#a9684a"))
    arm_front = Node2D.new()
    arm_front.position = Vector2(18,-4)
    rig.add_child(arm_front)
    forearm_front = _limb(arm_front,18,12,body_color,false)
    forearm_front.position.y = 13
    _block(arm_front,-8,26,17,9,Color("#b97851"))
    _block(arm_front,-9,9,18,5,trim_color)

func _physics_process(delta: float) -> void:
    animation_clock += delta
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    attack_timer = maxf(0.0, attack_timer-delta)
    hurt_flash = maxf(0.0, hurt_flash-delta)
    attack_pose = maxf(0.0, attack_pose-delta)
    if is_instance_valid(target):
        var dx := target.global_position.x-global_position.x
        if absf(dx)>2.0:
            facing = 1 if dx>0.0 else -1
        if absf(dx)>attack_range:
            velocity.x = signf(dx)*move_speed
        else:
            velocity.x = 0.0
            if attack_timer<=0.0:
                attack_timer = boss_attack_interval if is_boss else 1.8
                attack_pose = 0.42 if is_boss else 0.3
                if target.has_method("receive_hit"):
                    target.receive_hit(damage)
    move_and_slide()
    _animate_rig()
    queue_redraw()

func _animate_rig() -> void:
    if not is_instance_valid(rig):
        return
    rig.scale.x = (1.25 if is_boss else 1.0) * float(facing)
    var moving := absf(velocity.x)>12.0
    var swing := sin(animation_clock*(8.5 if is_boss else 10.0))
    leg_front.rotation = swing*0.48 if moving else 0.0
    leg_back.rotation = -swing*0.48 if moving else 0.0
    shin_front.rotation = maxf(0.0,-swing)*0.58 if moving else 0.0
    shin_back.rotation = maxf(0.0,swing)*0.58 if moving else 0.0
    arm_front.rotation = -swing*0.38 if moving else sin(animation_clock*2.5)*0.035
    arm_back.rotation = swing*0.38 if moving else -sin(animation_clock*2.5)*0.035
    forearm_front.rotation = maxf(0.0,swing)*0.36 if moving else 0.0
    forearm_back.rotation = maxf(0.0,-swing)*0.36 if moving else 0.0
    if attack_pose>0.0:
        arm_front.rotation = -1.6
        arm_back.rotation = 0.5
        forearm_front.rotation = -0.45
        forearm_back.rotation = 0.25
        leg_front.rotation = -0.18
    rig.position.y = (-70.0 if is_boss else -54.0) + (absf(sin(animation_clock*17.0))*2.5 if moving else sin(animation_clock*2.6)*0.8)
    rig.modulate = Color("#ffb5a8") if hurt_flash>0.0 else Color.WHITE
    if hurt_flash>0.0:
        rig.rotation = sin(animation_clock*40.0)*0.06
    else:
        rig.rotation = 0.0

func take_hit(amount: float) -> void:
    hp = maxf(0.0,hp-amount)
    hurt_flash = 0.2
    if hp<=0.0:
        defeated.emit(self)
        queue_free()
    queue_redraw()

func _draw() -> void:
    var width := 70.0 if is_boss else 46.0
    var height := 84.0 if is_boss else 62.0
    draw_circle(Vector2(0,-1),width*0.42,Color(0.02,0.03,0.04,0.3))
    draw_rect(Rect2(-width*0.5-3,-height-29,width+6,7),Color("#20232a"))
    draw_rect(Rect2(-width*0.5-3,-height-29,(width+6)*(hp/max_hp),7),Color("#e04f43"))
