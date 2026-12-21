extends Node2D

const WORLD_WIDTH := 2600.0
const FLOOR_Y := 620.0
const HeroScript = preload("res://scripts/player_controller.gd")
const EnemyScript = preload("res://scripts/enemy_controller.gd")
const CoinScript = preload("res://scripts/coin_pickup.gd")

var world_root: Node2D
var hero: PrototypeHero
var enemies: Array[PrototypeEnemy] = []
var hud: CanvasLayer
var stage_label: Label
var health_label: Label
var coin_label: Label
var status_label: Label
var action_message: Label
var overlay_buttons: Array[Button] = []
var stage_complete := false
var game_over := false
var boss_spawned := false
var stage_number := 1

func _ready() -> void:
    _ensure_input_actions()
    world_root = Node2D.new()
    world_root.name = "World"
    add_child(world_root)
    stage_number = GameState.current_stage
    _build_stage(stage_number)
    _build_hud()
    GameState.stats_changed.connect(_refresh_hud)
    _refresh_hud()

func _process(_delta: float) -> void:
    if is_instance_valid(hero) and not stage_complete and not game_over:
        if GameState.health <= 0.0:
            _show_game_over()
        elif not boss_spawned and hero.global_position.x > 1450.0 and _regular_enemies_cleared():
            _spawn_boss()
    if Input.is_action_just_pressed("medicine") and not stage_complete and not game_over:
        _use_medicine()

func _ensure_input_actions() -> void:
    var keys := {
        "move_left": [KEY_A, KEY_LEFT],
        "move_right": [KEY_D, KEY_RIGHT],
        "jump": [KEY_SPACE, KEY_W, KEY_UP],
        "attack": [KEY_J, KEY_Z],
        "block": [KEY_K, KEY_X],
        "medicine": [KEY_H],
        "skill": [KEY_L]
    }
    for action in keys:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        for keycode in keys[action]:
            var event := InputEventKey.new()
            event.physical_keycode = keycode
            if not InputMap.action_has_event(action, event):
                InputMap.action_add_event(action, event)

func _build_stage(number: int) -> void:
    for child in world_root.get_children():
        child.queue_free()
    for old_button in overlay_buttons:
        if is_instance_valid(old_button):
            old_button.queue_free()
    overlay_buttons.clear()
    enemies.clear()
    stage_complete = false
    game_over = false
    boss_spawned = false
    stage_number = clampi(number, 1, 2)
    GameState.begin_stage(stage_number)

    _create_platform(Vector2(WORLD_WIDTH * 0.5, FLOOR_Y + 35.0), Vector2(WORLD_WIDTH, 70.0))
    _create_boundary(Vector2(-20, 300))
    _create_boundary(Vector2(WORLD_WIDTH + 20, 300))
    if stage_number == 1:
        _create_platform(Vector2(540, 520), Vector2(220, 24))
        _create_platform(Vector2(900, 480), Vector2(220, 24))
        _create_platform(Vector2(1240, 530), Vector2(240, 24))
        _create_platform(Vector2(1640, 490), Vector2(220, 24))
        _create_platform(Vector2(2030, 540), Vector2(260, 24))
    else:
        _create_platform(Vector2(430, 520), Vector2(200, 24))
        _create_platform(Vector2(760, 490), Vector2(200, 24))
        _create_platform(Vector2(1080, 530), Vector2(220, 24))
        _create_platform(Vector2(1420, 480), Vector2(230, 24))
        _create_platform(Vector2(1770, 520), Vector2(240, 24))
        _create_platform(Vector2(2100, 490), Vector2(220, 24))

    hero = HeroScript.new()
    hero.name = "Thankappan"
    hero.position = Vector2(150, FLOOR_Y)
    hero.attack_requested.connect(_on_hero_attack)
    hero.skill_requested.connect(_on_hero_skill)
    hero.add_to_group("hero")
    var hero_shape := CollisionShape2D.new()
    var hero_capsule := CapsuleShape2D.new()
    hero_capsule.radius = 14.0
    hero_capsule.height = 58.0
    hero_shape.shape = hero_capsule
    hero_shape.position = Vector2(0, -29)
    hero.add_child(hero_shape)
    world_root.add_child(hero)

    var camera := Camera2D.new()
    camera.position = Vector2(0, -170)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    camera.enabled = true
    camera.limit_left = 0
    camera.limit_right = int(WORLD_WIDTH)
    camera.limit_top = 0
    camera.limit_bottom = 720
    hero.add_child(camera)

    if stage_number == 1:
        _spawn_enemy(700, false)
        _spawn_enemy(1120, false)
        _spawn_enemy(1740, false)
        _spawn_coin(460, 475)
        _spawn_coin(980, 435)
        _spawn_coin(1500, 445)
        _spawn_coin(1990, 495)
    else:
        _spawn_enemy(650, false)
        _spawn_enemy(1010, false)
        _spawn_enemy(1550, false)
        _spawn_enemy(1920, false)
        _spawn_coin(360, 475)
        _spawn_coin(850, 445)
        _spawn_coin(1330, 435)
        _spawn_coin(1850, 475)
        _spawn_coin(2180, 445)
    queue_redraw()

func _create_platform(at: Vector2, size: Vector2) -> void:
    var body := StaticBody2D.new()
    body.position = at
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    var visual := Polygon2D.new()
    visual.polygon = PackedVector2Array([
        Vector2(-size.x / 2, -size.y / 2),
        Vector2(size.x / 2, -size.y / 2),
        Vector2(size.x / 2, size.y / 2),
        Vector2(-size.x / 2, size.y / 2)
    ])
    visual.color = Color("#426348") if stage_number == 1 else Color("#426c75")
    body.add_child(visual)
    world_root.add_child(body)

func _create_boundary(at: Vector2) -> void:
    var wall := StaticBody2D.new()
    wall.position = at
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(40, 1200)
    collision.shape = shape
    wall.add_child(collision)
    world_root.add_child(wall)

func _spawn_enemy(x: float, boss: bool) -> void:
    var enemy: PrototypeEnemy = EnemyScript.new()
    enemy.position = Vector2(x, FLOOR_Y)
    enemy.setup(boss, stage_number, hero)
    enemy.defeated.connect(_on_enemy_defeated)
    var enemy_shape := CollisionShape2D.new()
    var enemy_capsule := CapsuleShape2D.new()
    enemy_capsule.radius = 15.0 if not boss else 24.0
    enemy_capsule.height = 44.0 if not boss else 66.0
    enemy_shape.shape = enemy_capsule
    enemy_shape.position = Vector2(0, -enemy_capsule.height / 2.0)
    enemy.add_child(enemy_shape)
    world_root.add_child(enemy)
    enemies.append(enemy)
    if boss:
        boss_spawned = true
        _show_message(enemy.boss_name + " challenges you!")

func _spawn_coin(x: float, y: float) -> void:
    var coin: Area2D = CoinScript.new()
    coin.position = Vector2(x, y)
    var coin_shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 15.0
    coin_shape.shape = circle
    coin.add_child(coin_shape)
    world_root.add_child(coin)

func _regular_enemies_cleared() -> bool:
    for enemy in enemies:
        if is_instance_valid(enemy) and not enemy.is_boss:
            return false
    return true

func _spawn_boss() -> void:
    _spawn_enemy(2210.0, true)

func _on_hero_attack() -> void:
    _hit_enemies(GameState.karate_power, 105.0, 92.0)

func _on_hero_skill() -> void:
    if GameState.unlocked_techniques.is_empty():
        _show_message("Defeat the first boss to learn a special technique.")
        return
    _hit_enemies(GameState.karate_power * 1.6, 150.0, 135.0)
    _show_message("Karate technique unleashed!")

func _hit_enemies(damage: float, boss_range: float, normal_range: float) -> void:
    for enemy in enemies.duplicate():
        if not is_instance_valid(enemy):
            continue
        var delta_x: float = enemy.global_position.x - hero.global_position.x
        var range_limit := boss_range if enemy.is_boss else normal_range
        var in_front := signf(delta_x) == float(hero.facing)
        if absf(delta_x) <= range_limit and in_front and absf(enemy.global_position.y - hero.global_position.y) < 100.0:
            enemy.take_hit(damage)

func _on_enemy_defeated(enemy: PrototypeEnemy) -> void:
    enemies.erase(enemy)
    GameState.add_coins(10 if enemy.is_boss else 5)
    if enemy.is_boss:
        var technique := "Monsoon Breaker" if stage_number == 1 else "Thunder Palm"
        GameState.award_technique(technique)
        GameState.complete_current_stage()
        stage_complete = true
        if is_instance_valid(hero):
            hero.set_physics_process(false)
        for remaining_enemy in enemies:
            if is_instance_valid(remaining_enemy):
                remaining_enemy.set_physics_process(false)
        if stage_number == 1:
            _show_message("Stage 1 clear! Skill learned: " + technique)
            _show_stage_end_buttons()
        else:
            _show_message("Both prototype stages cleared! Skill learned: " + technique)
            _show_final_buttons()

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 14)
    panel.custom_minimum_size = Vector2(390, 112)
    hud.add_child(panel)
    var stack := VBoxContainer.new()
    panel.add_child(stack)
    stage_label = Label.new()
    health_label = Label.new()
    coin_label = Label.new()
    status_label = Label.new()
    stack.add_child(stage_label)
    stack.add_child(health_label)
    stack.add_child(coin_label)
    stack.add_child(status_label)
    action_message = Label.new()
    action_message.position = Vector2(410, 24)
    action_message.add_theme_font_size_override("font_size", 22)
    hud.add_child(action_message)
    _add_action_button("◀", "move_left", Vector2(20, 590), Vector2(76, 76))
    _add_action_button("▶", "move_right", Vector2(104, 590), Vector2(76, 76))
    _add_action_button("JUMP", "jump", Vector2(1000, 590), Vector2(90, 76))
    _add_action_button("HIT", "attack", Vector2(1100, 590), Vector2(90, 76))
    _add_action_button("SKILL", "skill", Vector2(1180, 500), Vector2(90, 66))
    _add_action_button("GUARD", "block", Vector2(1080, 500), Vector2(90, 66))
    _add_action_button("MED", "medicine", Vector2(980, 500), Vector2(90, 66), true)

func _add_action_button(caption: String, action: String, at: Vector2, size: Vector2, just_pressed: bool = false) -> void:
    var button := Button.new()
    button.text = caption
    button.position = at
    button.size = size
    button.add_theme_font_size_override("font_size", 16)
    hud.add_child(button)
    if just_pressed:
        button.pressed.connect(_use_medicine)
    else:
        button.button_down.connect(func(): Input.action_press(action))
        button.button_up.connect(func(): Input.action_release(action))

func _refresh_hud() -> void:
    if not is_instance_valid(stage_label):
        return
    stage_label.text = "STAGE " + str(stage_number) + "  |  " + ("CRYSTAL CAVERN" if stage_number == 1 else "MONSOON CLIFFS")
    health_label.text = "HEALTH  " + str(roundi(GameState.health)) + " / " + str(roundi(GameState.max_health))
    coin_label.text = "COINS  " + str(GameState.coins) + "     MEDICINE  " + str(GameState.medicine_count)
    var skills_text := "Basic"
    if not GameState.unlocked_techniques.is_empty():
        skills_text = ""
        for skill_name in GameState.unlocked_techniques:
            if skills_text != "":
                skills_text += ", "
            skills_text += skill_name
    status_label.text = "KARATE  " + str(roundi(GameState.karate_power)) + "     SKILLS  " + skills_text

func _use_medicine() -> void:
    if stage_complete or game_over:
        return
    if GameState.heal_with_medicine():
        _show_message("Medicine used")
    else:
        _show_message("No medicine available / health is full")

func _show_message(message: String) -> void:
    if is_instance_valid(action_message):
        action_message.text = message

func _show_game_over() -> void:
    game_over = true
    if is_instance_valid(hero):
        hero.set_physics_process(false)
    for enemy in enemies:
        if is_instance_valid(enemy):
            enemy.set_physics_process(false)
    _show_message("Thankappan needs a breather. Restart the stage.")
    _add_overlay_button("RETRY STAGE", func(): _build_stage(stage_number))

func _show_stage_end_buttons() -> void:
    _add_overlay_button("PLAY STAGE 2", func(): _build_stage(2))
    _add_overlay_button("REPLAY STAGE 1", func(): _build_stage(1))

func _show_final_buttons() -> void:
    _add_overlay_button("REPLAY STAGE 1", func(): _build_stage(1))
    _add_overlay_button("REPLAY STAGE 2", func(): _build_stage(2))

func _add_overlay_button(caption: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.position = Vector2(500, 330 + float(overlay_buttons.size()) * 66.0)
    button.size = Vector2(280, 54)
    button.add_theme_font_size_override("font_size", 21)
    hud.add_child(button)
    button.pressed.connect(callback)
    overlay_buttons.append(button)

func _draw() -> void:
    if stage_number == 1:
        draw_rect(Rect2(0, 0, WORLD_WIDTH, 620), Color("#1b4140"))
        for i in range(9):
            var x := float(i) * 330.0
            var peak := 170.0 + float((i * 43) % 120)
            draw_colored_polygon(PackedVector2Array([
                Vector2(x, 500), Vector2(x + 130, peak), Vector2(x + 280, 500)
            ]), Color("#315b4b"))
        draw_rect(Rect2(0, 580, WORLD_WIDTH, 80), Color("#365b3d"))
        for i in range(12):
            draw_circle(Vector2(160 + i * 210, 260 + float((i * 31) % 120)), 8.0, Color("#72c7c0"))
    else:
        draw_rect(Rect2(0, 0, WORLD_WIDTH, 620), Color("#243c4b"))
        for i in range(8):
            var x := float(i) * 360.0
            draw_colored_polygon(PackedVector2Array([
                Vector2(x, 500), Vector2(x + 110, 180 + float((i * 29) % 130)),
                Vector2(x + 270, 500)
            ]), Color("#385e69"))
        draw_rect(Rect2(0, 580, WORLD_WIDTH, 80), Color("#31505a"))
        for i in range(10):
            draw_line(Vector2(i * 280, 0), Vector2(i * 280 + 90, 620), Color("#547b86"), 3.0)
