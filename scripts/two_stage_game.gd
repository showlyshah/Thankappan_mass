extends Node2D

const WORLD_WIDTH := 2600.0
const FLOOR_Y := 620.0
const HeroScript = preload("res://scripts/player_controller.gd")
const EnemyScript = preload("res://scripts/enemy_controller.gd")

var world_root: Node2D\nvar hero: PrototypeHero
var enemies: Array[PrototypeEnemy] = []
var hud: CanvasLayer
var status_label: Label
var health_label: Label
var coin_label: Label
var stage_label: Label
var action_message: Label
var stage_complete: bool = false
var game_over: bool = false
var boss_spawned: bool = false
var stage_number: int = 1
var world_offset: float = 0.0

func _ready() -> void:
    _ensure_input_actions()
    stage_number = GameState.current_stage
    _build_stage(stage_number)
    _build_hud()
    GameState.stats_changed.connect(_refresh_hud)
    _refresh_hud()

func _process(_delta: float) -> void:
    if is_instance_valid(hero):
        world_offset = clampf(hero.global_position.x - 420.0, 0.0, WORLD_WIDTH - 1280.0)
        queue_redraw()
    if not stage_complete and not game_over:
        if GameState.health <= 0.0:
            _show_game_over()
        elif not boss_spawned and hero.global_position.x > 1450.0:
            _spawn_boss()
    if Input.is_action_just_pressed("medicine") and not stage_complete and not game_over:
        if GameState.heal_with_medicine():
            _show_message("Medicine used")
        else:
            _show_message("No medicine available / health is full")

func _ensure_input_actions() -> void:
    var keys := {
        "move_left": [KEY_A, KEY_LEFT],
        "move_right": [KEY_D, KEY_RIGHT],
        "jump": [KEY_SPACE, KEY_W, KEY_UP],
        "attack": [KEY_J, KEY_Z],
        "block": [KEY_K, KEY_X],
        "medicine": [KEY_H]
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
    for child in get_children():
        child.queue_free()
    enemies.clear()
    stage_complete = false
    game_over = false
    boss_spawned = false
    stage_number = number
    GameState.begin_stage(number)
    _create_platform(Vector2(WORLD_WIDTH * 0.5, FLOOR_Y + 35.0), Vector2(WORLD_WIDTH, 70.0))
    if number == 1:
        _create_platform(Vector2(540, 500), Vector2(220, 24))
        _create_platform(Vector2(900, 420), Vector2(220, 24))
        _create_platform(Vector2(1240, 510), Vector2(240, 24))
        _create_platform(Vector2(1640, 440), Vector2(220, 24))
        _create_platform(Vector2(2030, 520), Vector2(260, 24))
        _spawn_enemy(700, false)
        _spawn_enemy(1120, false)
        _spawn_enemy(1740, false)
    else:
        _create_platform(Vector2(430, 510), Vector2(200, 24))
        _create_platform(Vector2(760, 400), Vector2(200, 24))
        _create_platform(Vector2(1080, 500), Vector2(220, 24))
        _create_platform(Vector2(1420, 380), Vector2(230, 24))
        _create_platform(Vector2(1770, 500), Vector2(240, 24))
        _create_platform(Vector2(2100, 420), Vector2(220, 24))
        _spawn_enemy(650, false)
        _spawn_enemy(1010, false)
        _spawn_enemy(1550, false)
        _spawn_enemy(1920, false)
    hero = HeroScript.new()
    hero.position = Vector2(150, FLOOR_Y)
    hero.attack_requested.connect(_on_hero_attack)
    add_child(hero)
    var camera := Camera2D.new()
    camera.position = Vector2(0, -170)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    hero.add_child(camera)
    camera.enabled = true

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
        Vector2(-size.x / 2, -size.y / 2), Vector2(size.x / 2, -size.y / 2),
        Vector2(size.x / 2, size.y / 2), Vector2(-size.x / 2, size.y / 2)
    ])
    visual.color = Color("#426348") if stage_number == 1 else Color("#426c75")
    body.add_child(visual)
    add_child(body)

func _spawn_enemy(x: float, boss: bool) -> void:
    var enemy: PrototypeEnemy = EnemyScript.new()
    enemy.position = Vector2(x, FLOOR_Y)
    enemy.setup(boss, stage_number, hero if is_instance_valid(hero) else null)
    enemy.defeated.connect(_on_enemy_defeated)
    add_child(enemy)
    enemies.append(enemy)
    if boss:
        boss_spawned = true
        _show_message(enemy.boss_name + " challenges you!")

func _spawn_boss() -> void:
    _spawn_enemy(2210.0, true)

func _on_hero_attack() -> void:
    for enemy in enemies:
        if not is_instance_valid(enemy):
            continue
        var delta_x := enemy.global_position.x - hero.global_position.x
        var close_enough := absf(delta_x) <= (112.0 if enemy.is_boss else 92.0)
        var in_front := signf(delta_x) == float(hero.facing)
        if close_enough and in_front and absf(enemy.global_position.y - hero.global_position.y) < 95.0:
            enemy.take_hit(GameState.karate_power)
            if is_instance_valid(enemy) and enemy.is_boss:
                _show_message("Boss hit! Keep your guard up.")

func _on_enemy_defeated(enemy: PrototypeEnemy) -> void:
    enemies.erase(enemy)
    GameState.add_coins(10 if enemy.is_boss else 5)
    if enemy.is_boss:
        var technique := "Monsoon Breaker" if stage_number == 1 else "Thunder Palm"
        GameState.award_technique(technique)
        GameState.complete_current_stage()
        stage_complete = true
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
    action_message.position = Vector2(400, 24)
    action_message.add_theme_font_size_override("font_size", 24)
    hud.add_child(action_message)
    _add_action_button("◀", "move_left", Vector2(20, 590), Vector2(76, 76))
    _add_action_button("▶", "move_right", Vector2(104, 590), Vector2(76, 76))
    _add_action_button("JUMP", "jump", Vector2(1040, 590), Vector2(90, 76))
    _add_action_button("HIT", "attack", Vector2(1140, 590), Vector2(90, 76))
    _add_action_button("GUARD", "block", Vector2(1140, 500), Vector2(90, 66))
    _add_action_button("MED", "medicine", Vector2(1040, 500), Vector2(90, 66), true)

func _add_action_button(caption: String, action: String, at: Vector2, size: Vector2, just_pressed: bool = false) -> void:
    var button := Button.new()
    button.text = caption
    button.position = at
    button.size = size
    button.add_theme_font_size_override("font_size", 17)
    hud.add_child(button)
    if just_pressed:
        button.pressed.connect(func(): Input.action_press(action); Input.action_release(action))
    else:
        button.button_down.connect(func(): Input.action_press(action))
        button.button_up.connect(func(): Input.action_release(action))

func _refresh_hud() -> void:
    if not is_instance_valid(stage_label):
        return
    stage_label.text = "STAGE " + str(stage_number) + "  |  " + ("CRYSTAL CAVERN" if stage_number == 1 else "MONSOON CLIFFS")
    health_label.text = "HEALTH  " + str(roundi(GameState.health)) + " / " + str(roundi(GameState.max_health))
    coin_label.text = "COINS  " + str(GameState.coins) + "     MEDICINE  " + str(GameState.medicine_count)
    var skills := ", ".join(GameState.unlocked_techniques)
    status_label.text = "KARATE  " + str(roundi(GameState.karate_power)) + "     SKILLS  " + (skills if skills != "" else "Basic")

func _use_medicine() -> void:\n    if stage_complete or game_over:\n        return\n    if GameState.heal_with_medicine():\n        _show_message("Medicine used")\n    else:\n        _show_message("No medicine available / health is full")\n\nfunc _show_message(message: String) -> void:
    if is_instance_valid(action_message):
        action_message.text = message

func _show_game_over() -> void:
    game_over = true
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
    button.position = Vector2(500, 340 + float(hud.get_child_count() % 3) * 64)
    button.size = Vector2(280, 54)
    button.add_theme_font_size_override("font_size", 22)
    hud.add_child(button)
    button.pressed.connect(callback)

func _draw() -> void:
    var view := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, Vector2(WORLD_WIDTH, view.y + 800)), Color("#132b35"))
    if stage_number == 1:
        draw_rect(Rect2(0, 0, WORLD_WIDTH, 620), Color("#1b4140"))
        for i in range(9):
            var x := float(i) * 330.0
            var peak := 170.0 + float((i * 43) % 120)
            draw_colored_polygon(PackedVector2Array([
                Vector2(x, 500), Vector2(x + 130, peak), Vector2(x + 280, 500)
            ]), Color("#315b4b"))
        draw_rect(Rect2(0, 580, WORLD_WIDTH, 80), Color("#365b3d"))
    else:
        draw_rect(Rect2(0, 0, WORLD_WIDTH, 620), Color("#243c4b"))
        for i in range(8):
            var x := float(i) * 360.0
            draw_colored_polygon(PackedVector2Array([
                Vector2(x, 500), Vector2(x + 110, 180 + float((i * 29) % 130)),
                Vector2(x + 270, 500)
            ]), Color("#385e69"))
        draw_rect(Rect2(0, 580, WORLD_WIDTH, 80), Color("#31505a"))
