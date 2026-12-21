extends Node3D

# Thankappan the Unbeatable — 3D vertical slice.
# All geometry is generated locally so the prototype has no external asset dependency.
const HERO_SPEED := 6.8
const ENEMY_SPEED := 2.3
const HERO_MAX_HP := 100.0
const ENEMY_MAX_HP := 42.0
const BOSS_MAX_HP := 150.0

var hero: CharacterBody3D
var camera_rig: Node3D
var camera: Camera3D
var hud: CanvasLayer
var hp_bar: ProgressBar
var foe_bar: ProgressBar
var foe_label: Label
var message_label: Label
var coins_label: Label
var enemies: Array[Node3D] = []
var boss: Node3D
var coins := 0
var hero_hp := HERO_MAX_HP
var attack_cd := 0.0
var skill_cd := 0.0
var hurt_flash := 0.0
var boss_active := false
var boss_defeated := false
var move_axis := Vector2.ZERO
var touch_flags := {"attack": false, "block": false, "jump": false, "skill": false}
var hero_parts: Dictionary = {}
var foe_parts: Dictionary = {}
var hero_anim := 0.0
var attack_anim := 0.0
var boss_attack_cd := 1.5
var enemy_attack_cds: Dictionary = {}

func _ready() -> void:
    _setup_input()
    _build_world()
    _build_hero()
    _build_encounter()
    _build_camera()
    _build_hud()
    _say("THE WESTERN GHATS  •  STAGE 01", 3.5)

func _setup_input() -> void:
    var bindings := {"move_forward": KEY_W, "move_back": KEY_S, "block": KEY_K, "skill": KEY_L}
    for action in bindings:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var event := InputEventKey.new()
        event.physical_keycode = bindings[action]
        InputMap.action_add_event(action, event)

func _process(delta: float) -> void:
    attack_cd = maxf(0.0, attack_cd - delta)
    skill_cd = maxf(0.0, skill_cd - delta)
    boss_attack_cd = maxf(0.0, boss_attack_cd - delta)
    hurt_flash = maxf(0.0, hurt_flash - delta)
    hero_anim += delta
    attack_anim = move_toward(attack_anim, 0.0, delta * 3.8)
    _animate_hero()
    _update_camera(delta)
    _update_hud()
    if Input.is_action_just_pressed("ui_cancel"):
        get_tree().paused = not get_tree().paused

func _physics_process(delta: float) -> void:
    if not is_instance_valid(hero):
        return
    var keyboard := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
    )
    var axis := move_axis
    if keyboard.length() > 0.12:
        axis = keyboard.normalized()
    var direction := Vector3(axis.x, 0.0, axis.y)
    if direction.length() > 0.08:
        hero.velocity.x = direction.x * HERO_SPEED
        hero.velocity.z = direction.z * HERO_SPEED
        hero.rotation.y = lerp_angle(hero.rotation.y, atan2(direction.x, direction.z), delta * 12.0)
    else:
        hero.velocity.x = move_toward(hero.velocity.x, 0.0, HERO_SPEED * 7.0 * delta)
        hero.velocity.z = move_toward(hero.velocity.z, 0.0, HERO_SPEED * 7.0 * delta)
    if hero.is_on_floor() and (Input.is_action_just_pressed("jump") or touch_flags.jump):
        hero.velocity.y = 7.2
        touch_flags.jump = false
    hero.velocity.y -= 20.0 * delta
    hero.move_and_slide()
    if Input.is_action_just_pressed("attack") or touch_flags.attack:
        _hero_attack(false)
        touch_flags.attack = false
    if Input.is_action_just_pressed("skill") or touch_flags.skill:
        _hero_attack(true)
        touch_flags.skill = false
    _update_enemies(delta)

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color("142d45")
    sky_mat.sky_horizon_color = Color("d18a61")
    sky_mat.ground_bottom_color = Color("182c28")
    sky_mat.ground_horizon_color = Color("6c8066")
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("a8c5b1")
    env.ambient_light_energy = 0.65
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_light_color = Color("9aa98b")
    env.fog_density = 0.012
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_color = Color("ffe0b0")
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 48.0
    add_child(sun)

    _box(self, Vector3(0, -0.55, 0), Vector3(42, 1, 48), Color("263e32"), "Forest floor")
    _box(self, Vector3(0, -0.04, 0), Vector3(10, 0.12, 39), Color("7b6848"), "Ancient trail")
    # Layered cliffs frame the arena and give the camera a strong silhouette.
    for side in [-1.0, 1.0]:
        _box(self, Vector3(side * 13.0, 2.8, -5.0), Vector3(5.0, 8.0, 34.0), Color("344c3e"), "Moss cliff")
        for i in range(6):
            var z := -17.0 + float(i) * 5.8
            _rock(Vector3(side * (9.0 + randf_range(0, 2)), randf_range(0.2, 1.4), z), randf_range(1.2, 2.8), Color("52604a"))
    # Distinct jungle trees with layered crowns, trunks, hanging vines.
    for i in range(42):
        var side := -1.0 if i % 2 == 0 else 1.0
        var x := side * randf_range(7.5, 18.0)
        var z := randf_range(-22.0, 20.0)
        _tree(Vector3(x, 0, z), randf_range(0.8, 1.5))
    # Giant roots and foreground foliage.
    for i in range(16):
        var x := randf_range(-8.5, 8.5)
        var z := randf_range(-19.0, 20.0)
        if absf(x) > 5.8:
            _rock(Vector3(x, -0.1, z), randf_range(0.35, 0.9), Color("485947"))
    # Ancient fictional stone gateway at the far end of the forest path.
    _box(self, Vector3(-4.0, 2.4, -17.5), Vector3(0.9, 4.8, 1.0), Color("777866"), "Old gateway")
    _box(self, Vector3(4.0, 2.4, -17.5), Vector3(0.9, 4.8, 1.0), Color("777866"), "Old gateway")
    _box(self, Vector3(0, 5.0, -17.5), Vector3(8.8, 0.8, 1.25), Color("92866a"), "Old gateway")
    for i in range(7):
        var lantern := _sphere(self, Vector3(-3.0 + i, 4.9, -16.8), 0.13, Color("ffbd62"), "Warm gateway lights")
        var glow := OmniLight3D.new()
        glow.position = lantern.position
        glow.light_color = Color("ff9b4b")
        glow.light_energy = 0.7
        glow.omni_range = 4.0
        add_child(glow)
    # Waterfall in the distant ravine.
    _box(self, Vector3(0, 5.8, -23.0), Vector3(3.5, 9.0, 0.35), Color("4f9caa"), "Distant waterfall")
    # Fireflies.
    for i in range(30):
        var firefly := _sphere(self, Vector3(randf_range(-9, 9), randf_range(0.8, 4.5), randf_range(-18, 18)), 0.045, Color("d5ed8a"), "Firefly")
        var light := OmniLight3D.new()
        light.position = firefly.position
        light.light_color = Color("b9ed79")
        light.light_energy = 0.35
        light.omni_range = 1.6
        add_child(light)

func _build_hero() -> void:
    hero = CharacterBody3D.new()
    hero.name = "Thankappan"
    hero.position = Vector3(0, 0.1, 9.0)
    hero.floor_snap_length = 0.25
    add_child(hero)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.85
    collision.shape = capsule
    collision.position.y = 0.92
    hero.add_child(collision)
    var rig := Node3D.new()
    rig.name = "ProceduralCharacterRig"
    hero.add_child(rig)
    hero_parts["rig"] = rig
    var skin := Color("bd805b")
    var cloth := Color("e8d5ae")
    var red := Color("a83232")
    var dark := Color("222a2c")
    _cylinder(rig, Vector3(0, 1.02, 0), 0.34, 0.72, cloth, "Gi jacket")
    _sphere(rig, Vector3(0, 1.62, 0), 0.28, skin, "Head")
    _sphere(rig, Vector3(0, 1.82, 0.02), 0.29, Color("202322"), "Hair")
    _box(rig, Vector3(0, 1.30, -0.015), Vector3(0.72, 0.12, 0.62), red, "Red sash")
    # Face details, kept stylised and readable at mobile scale.
    _sphere(rig, Vector3(-0.105, 1.64, 0.245), 0.035, Color("211d1a"), "Eye")
    _sphere(rig, Vector3(0.105, 1.64, 0.245), 0.035, Color("211d1a"), "Eye")
    hero_parts["left_arm"] = _limb(rig, Vector3(-0.43, 1.15, 0), Vector3(-0.62, 0.82, 0.05), 0.14, skin)
    hero_parts["right_arm"] = _limb(rig, Vector3(0.43, 1.15, 0), Vector3(0.62, 0.82, 0.05), 0.14, skin)
    hero_parts["left_leg"] = _limb(rig, Vector3(-0.18, 0.62, 0), Vector3(-0.2, 0.12, 0), 0.18, dark)
    hero_parts["right_leg"] = _limb(rig, Vector3(0.18, 0.62, 0), Vector3(0.2, 0.12, 0), 0.18, dark)
    _box(rig, Vector3(0, 0.82, 0), Vector3(0.7, 0.08, 0.45), red, "Belt")
    _say("THANKAPPAN", 2.0)

func _build_encounter() -> void:
    _make_enemy(Vector3(-2.4, 0, -1.0), false, "Jungle Raider")
    _make_enemy(Vector3(2.5, 0, -4.2), false, "Jungle Raider")
    boss = _make_enemy(Vector3(0, 0, -13.2), true, "Stoneback Warden")
    boss.visible = false
    boss.set_meta("active", false)

func _make_enemy(pos: Vector3, is_boss: bool, title: String) -> CharacterBody3D:
    var foe := CharacterBody3D.new()
    foe.name = title
    foe.position = pos
    foe.set_meta("boss", is_boss)
    foe.set_meta("hp", BOSS_MAX_HP if is_boss else ENEMY_MAX_HP)
    foe.set_meta("max_hp", BOSS_MAX_HP if is_boss else ENEMY_MAX_HP)
    foe.set_meta("attack_cd", randf_range(0.5, 1.5))
    foe.set_meta("active", not is_boss)
    add_child(foe)
    var shape := CollisionShape3D.new()
    var cap := CapsuleShape3D.new()
    cap.radius = 0.5 if is_boss else 0.38
    cap.height = 2.0 if is_boss else 1.7
    shape.shape = cap
    shape.position.y = 1.0 if is_boss else 0.85
    foe.add_child(shape)
    var rig := Node3D.new()
    foe.add_child(rig)
    var body_color := Color("4c4540") if is_boss else Color("394d47")
    var armor := Color("777b70") if is_boss else Color("8a6548")
    _cylinder(rig, Vector3(0, 1.0, 0), 0.42 if is_boss else 0.31, 0.75, armor, "Armoured torso")
    _sphere(rig, Vector3(0, 1.62 if is_boss else 1.42, 0), 0.34 if is_boss else 0.27, body_color, "Head")
    _sphere(rig, Vector3(0, 1.78 if is_boss else 1.55, 0.03), 0.31 if is_boss else 0.27, armor, "Crest")
    _limb(rig, Vector3(-0.4, 1.18, 0), Vector3(-0.62, 0.82, 0.05), 0.16, body_color)
    _limb(rig, Vector3(0.4, 1.18, 0), Vector3(0.62, 0.82, 0.05), 0.16, body_color)
    _limb(rig, Vector3(-0.17, 0.62, 0), Vector3(-0.2, 0.12, 0), 0.19, body_color)
    _limb(rig, Vector3(0.17, 0.62, 0), Vector3(0.2, 0.12, 0), 0.19, body_color)
    if is_boss:
        _box(rig, Vector3(0, 1.05, 0), Vector3(1.2, 0.2, 0.72), Color("3e4543"), "Stone shoulder mantle")
        _sphere(rig, Vector3(0, 1.0, 0.34), 0.16, Color("e58c45"), "Core")
    enemies.append(foe)
    return foe

func _update_enemies(delta: float) -> void:
    var living_regular := 0
    for foe in enemies:
        if not is_instance_valid(foe) or not foe.visible:
            continue
        var is_boss: bool = foe.get_meta("boss", false)
        if is_boss and not boss_active:
            continue
        if float(foe.get_meta("hp", 0.0)) <= 0:
            continue
        if not is_boss:
            living_regular += 1
        var to_hero := hero.global_position - foe.global_position
        var distance := Vector2(to_hero.x, to_hero.z).length()
        var speed := 1.65 if is_boss else ENEMY_SPEED
        if distance > (2.1 if is_boss else 1.55):
            var dir := Vector3(to_hero.x, 0, to_hero.z).normalized()
            foe.velocity.x = dir.x * speed
            foe.velocity.z = dir.z * speed
            foe.rotation.y = atan2(dir.x, dir.z)
        else:
            foe.velocity.x = move_toward(foe.velocity.x, 0, 10 * delta)
            foe.velocity.z = move_toward(foe.velocity.z, 0, 10 * delta)
            var cd := float(foe.get_meta("attack_cd", 1.0)) - delta
            if cd <= 0:
                if not touch_flags.block and not Input.is_action_pressed("block"):
                    hero_hp = maxf(0.0, hero_hp - (11.0 if is_boss else 7.0))
                    hurt_flash = 0.18
                cd = (1.55 if is_boss else 1.9) + randf_range(0.0, 0.35)
                if is_boss:
                    _say("WARDEN STRIKE!", 0.7)
                foe.set_meta("attack_cd", cd)
            else:
                foe.set_meta("attack_cd", cd)
        foe.velocity.y -= 20.0 * delta
        foe.move_and_slide()
    if not boss_active and living_regular == 0:
        boss_active = true
        boss.visible = true
        boss.set_meta("active", true)
        _say("THE STONEBACK WARDEN AWAKENS", 3.0)

func _hero_attack(special: bool) -> void:
    if special:
        if skill_cd > 0:
            return
        skill_cd = 3.0
    elif attack_cd > 0:
        return
    else:
        attack_cd = 0.42
    attack_anim = 1.0 if not special else 1.7
    var best: Node3D
    var best_distance := 3.3 if special else 2.35
    for foe in enemies:
        if not is_instance_valid(foe) or not foe.visible or float(foe.get_meta("hp", 0.0)) <= 0:
            continue
        if foe.get_meta("boss", false) and not boss_active:
            continue
        var delta_pos := foe.global_position - hero.global_position
        var dist := Vector2(delta_pos.x, delta_pos.z).length()
        var forward := hero.global_basis.z.dot(delta_pos.normalized())
        if dist < best_distance and forward > -0.25:
            best = foe
            best_distance = dist
    if is_instance_valid(best):
        var damage := (24.0 if special else 10.0)
        var remaining := maxf(0.0, float(best.get_meta("hp")) - damage)
        best.set_meta("hp", remaining)
        if remaining <= 0:
            _defeat_foe(best)
        else:
            _say("HIT  •  %d" % int(damage), 0.45)
    else:
        _say("KARATE!", 0.35)

func _defeat_foe(foe: Node3D) -> void:
    var is_boss: bool = foe.get_meta("boss", false)
    coins += 10 if is_boss else 5
    foe.visible = false
    foe.set_physics_process(false)
    if is_boss:
        boss_defeated = true
        _say("WARDEN DEFEATED  •  THUNDER PALM UNLOCKED", 4.0)
    else:
        _say("RAIDER DOWN  •  +5 COINS", 1.1)

func _animate_hero() -> void:
    if not is_instance_valid(hero_parts.get("rig")):
        return
    var moving := Vector2(hero.velocity.x, hero.velocity.z).length() > 0.5
    var swing := sin(hero_anim * (10.0 if moving else 2.0)) * (0.42 if moving else 0.05)
    var left: Node3D = hero_parts["left_leg"]
    var right: Node3D = hero_parts["right_leg"]
    left.rotation.x = swing
    right.rotation.x = -swing
    var arm_l: Node3D = hero_parts["left_arm"]
    var arm_r: Node3D = hero_parts["right_arm"]
    arm_l.rotation.x = -0.28 - attack_anim * 0.5
    arm_r.rotation.x = -0.28 + attack_anim * 0.9
    arm_r.rotation.z = -attack_anim * 0.55
    var rig: Node3D = hero_parts["rig"]
    rig.position.y = absf(sin(hero_anim * 10.0)) * (0.07 if moving else 0.015)
    rig.rotation.z = sin(hero_anim * 5.0) * 0.025

func _build_camera() -> void:
    camera_rig = Node3D.new()
    add_child(camera_rig)
    camera = Camera3D.new()
    camera.position = Vector3(0, 5.2, 9.8)
    camera.rotation_degrees = Vector3(-18, 0, 0)
    camera.fov = 67
    camera.current = true
    camera_rig.add_child(camera)
    camera_rig.global_position = hero.global_position

func _update_camera(delta: float) -> void:
    var target := hero.global_position + Vector3(0, 1.5, 0)
    camera_rig.global_position = camera_rig.global_position.lerp(target, 1.0 - exp(-4.5 * delta))
    var look_target := hero.global_position + Vector3(0, 1.15, -3.0)
    camera.look_at(look_target, Vector3.UP)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.add_child(root)
    var title := Label.new()
    title.text = "THANKAPPAN  /  THE UNBEATABLE"
    title.position = Vector2(28, 18)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color("fff0d2"))
    root.add_child(title)
    var stage := Label.new()
    stage.text = "01   THE WESTERN GHATS"
    stage.position = Vector2(30, 48)
    stage.add_theme_font_size_override("font_size", 14)
    stage.add_theme_color_override("font_color", Color("d9c6a1"))
    root.add_child(stage)
    hp_bar = ProgressBar.new()
    hp_bar.position = Vector2(28, 78)
    hp_bar.size = Vector2(240, 18)
    hp_bar.max_value = HERO_MAX_HP
    hp_bar.value = HERO_MAX_HP
    hp_bar.show_percentage = false
    root.add_child(hp_bar)
    var hp_text := Label.new()
    hp_text.text = "HERO VITALITY"
    hp_text.position = Vector2(30, 98)
    hp_text.add_theme_font_size_override("font_size", 11)
    root.add_child(hp_text)
    foe_label = Label.new()
    foe_label.position = Vector2(0, 18)
    foe_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
    foe_label.add_theme_font_size_override("font_size", 17)
    foe_label.add_theme_color_override("font_color", Color("ffe0a2"))
    foe_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(foe_label)
    foe_bar = ProgressBar.new()
    foe_bar.position = Vector2(-145, 48)
    foe_bar.size = Vector2(290, 14)
    foe_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
    foe_bar.show_percentage = false
    root.add_child(foe_bar)
    message_label = Label.new()
    message_label.position = Vector2(0, 125)
    message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
    message_label.add_theme_font_size_override("font_size", 20)
    message_label.add_theme_color_override("font_color", Color("ffe6b7"))
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(message_label)
    coins_label = Label.new()
    coins_label.text = "◈  000"
    coins_label.position = Vector2(-110, 22)
    coins_label.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
    coins_label.add_theme_font_size_override("font_size", 18)
    coins_label.add_theme_color_override("font_color", Color("ffda76"))
    root.add_child(coins_label)
    _make_touch_controls(root)

func _make_touch_controls(root: Control) -> void:
    var left := _ui_button(root, "◀", Vector2(28, -112), Vector2(76, 76), Control.PRESET_BOTTOM_LEFT)
    var right := _ui_button(root, "▶", Vector2(116, -112), Vector2(76, 76), Control.PRESET_BOTTOM_LEFT)
    left.button_down.connect(func(): move_axis.x = -1.0)
    left.button_up.connect(func():
        if move_axis.x < 0:
            move_axis.x = 0.0
    )
    right.button_down.connect(func(): move_axis.x = 1.0)
    right.button_up.connect(func():
        if move_axis.x > 0:
            move_axis.x = 0.0
    )
    var forward := _ui_button(root, "▲", Vector2(72, -200), Vector2(76, 76), Control.PRESET_BOTTOM_LEFT)
    forward.button_down.connect(func(): move_axis.y = -1.0)
    forward.button_up.connect(func():
        if move_axis.y < 0:
            move_axis.y = 0.0
    )
    var back := _ui_button(root, "▼", Vector2(72, -112), Vector2(76, 76), Control.PRESET_BOTTOM_LEFT)
    back.button_down.connect(func(): move_axis.y = 1.0)
    back.button_up.connect(func():
        if move_axis.y > 0:
            move_axis.y = 0.0
    )
    var attack := _ui_button(root, "KICK", Vector2(-190, -112), Vector2(92, 82), Control.PRESET_BOTTOM_RIGHT)
    attack.button_down.connect(func(): touch_flags.attack = true)
    var block := _ui_button(root, "GUARD", Vector2(-292, -88), Vector2(82, 68), Control.PRESET_BOTTOM_RIGHT)
    block.button_down.connect(func(): touch_flags.block = true)
    block.button_up.connect(func(): touch_flags.block = false)
    var skill := _ui_button(root, "SKILL", Vector2(-190, -208), Vector2(92, 82), Control.PRESET_BOTTOM_RIGHT)
    skill.button_down.connect(func(): touch_flags.skill = true)
    var jump := _ui_button(root, "JUMP", Vector2(-292, -180), Vector2(82, 68), Control.PRESET_BOTTOM_RIGHT)
    jump.button_down.connect(func(): touch_flags.jump = true)

func _ui_button(root: Control, caption: String, offset: Vector2, dimensions: Vector2, preset: int) -> Button:
    var b := Button.new()
    b.text = caption
    b.set_anchors_preset(preset)
    b.position = offset
    b.size = dimensions
    b.add_theme_font_size_override("font_size", 16)
    b.add_theme_color_override("font_color", Color("fff0d5"))
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.10, 0.16, 0.15, 0.76)
    normal.border_color = Color(0.88, 0.68, 0.38, 0.9)
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(18)
    b.add_theme_stylebox_override("normal", normal)
    var pressed := StyleBoxFlat.new()
    pressed.bg_color = Color(0.45, 0.22, 0.12, 0.92)
    pressed.border_color = normal.border_color
    pressed.set_border_width_all(2)
    pressed.set_corner_radius_all(18)
    b.add_theme_stylebox_override("pressed", pressed)
    root.add_child(b)
    return b

func _update_hud() -> void:
    if hp_bar:
        hp_bar.value = hero_hp
    if coins_label:
        coins_label.text = "◈  %03d" % coins
    if foe_bar and foe_label:
        var target: Node3D
        if boss_active and not boss_defeated:
            target = boss
        else:
            for e in enemies:
                if is_instance_valid(e) and e.visible and not e.get_meta("boss", false):
                    target = e
                    break
        if is_instance_valid(target):
            foe_bar.visible = true
            foe_label.visible = true
            foe_label.text = "STONEBACK WARDEN" if target.get_meta("boss", false) else "JUNGLE RAIDER"
            foe_bar.max_value = float(target.get_meta("max_hp"))
            foe_bar.value = float(target.get_meta("hp"))
        else:
            foe_bar.visible = false
            foe_label.visible = false

func _say(text: String, duration: float) -> void:
    if not is_instance_valid(message_label):
        return
    message_label.text = text
    var tween := create_tween()
    tween.tween_interval(duration)
    tween.tween_callback(func():
        if is_instance_valid(message_label) and message_label.text == text:
            message_label.text = ""
    )

func _mat(color: Color, roughness := 0.88, metallic := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    m.metallic = metallic
    return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, label: String) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    n.mesh = mesh
    n.position = pos
    n.material_override = _mat(color)
    n.name = label
    parent.add_child(n)
    return n

func _sphere(parent: Node3D, pos: Vector3, radius: float, color: Color, label: String) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 12
    mesh.rings = 8
    n.mesh = mesh
    n.position = pos
    n.material_override = _mat(color)
    n.name = label
    parent.add_child(n)
    return n

func _cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, label: String) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius * 0.86
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = 12
    n.mesh = mesh
    n.position = pos
    n.material_override = _mat(color)
    n.name = label
    parent.add_child(n)
    return n

func _limb(parent: Node3D, start: Vector3, finish: Vector3, radius: float, color: Color) -> Node3D:
    var pivot := Node3D.new()
    pivot.position = (start + finish) * 0.5
    parent.add_child(pivot)
    var mesh_node := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = start.distance_to(finish) + radius * 2.0
    mesh.radial_segments = 10
    mesh_node.mesh = mesh
    mesh_node.material_override = _mat(color)
    mesh_node.position = Vector3.ZERO
    mesh_node.rotation.x = 0.0
    pivot.add_child(mesh_node)
    return pivot

func _rock(pos: Vector3, scale_value: float, color: Color) -> void:
    var rock := _sphere(self, pos, scale_value, color, "Mossy boulder")
    rock.scale = Vector3(1.3, 0.7, 1.0)
    rock.rotation_degrees = Vector3(randf_range(-15, 15), randf_range(0, 180), randf_range(-12, 12))

func _tree(pos: Vector3, scale_value: float) -> void:
    var trunk := _cylinder(self, pos + Vector3(0, 2.2 * scale_value, 0), 0.32 * scale_value, 4.4 * scale_value, Color("594537"), "Rainforest tree")
    trunk.rotation_degrees.z = randf_range(-5, 5)
    for i in range(4):
        var crown_pos := pos + Vector3(randf_range(-0.8, 0.8), (3.6 + i * 0.48) * scale_value, randf_range(-0.5, 0.5))
        var crown_color: Color = [Color("244b39"), Color("315b40"), Color("3c6846"), Color("496f49")][i]
        var crown := _sphere(self, crown_pos, (1.55 - i * 0.12) * scale_value, crown_color, "Jungle canopy")
        crown.scale = Vector3(1.25, 0.72, 1.0)
    for v in range(2):
        var vine := _cylinder(self, pos + Vector3(randf_range(-0.7, 0.7), 2.7 * scale_value, randf_range(-0.3, 0.3)), 0.035, 2.6 * scale_value, Color("47633b"), "Hanging vine")
        vine.rotation_degrees.z = randf_range(-18, 18)
