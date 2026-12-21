extends Node2D

const FLOOR_Y := 610.0
const WORLD_WIDTH := 2400.0

func _ready() -> void:
    _create_platform(Vector2(WORLD_WIDTH * 0.5, FLOOR_Y + 35.0), Vector2(WORLD_WIDTH, 70.0))
    _create_platform(Vector2(570.0, 485.0), Vector2(210.0, 24.0))
    _create_platform(Vector2(900.0, 395.0), Vector2(190.0, 24.0))
    _create_platform(Vector2(1260.0, 500.0), Vector2(250.0, 24.0))
    _create_platform(Vector2(1650.0, 420.0), Vector2(220.0, 24.0))

func _create_platform(at: Vector2, size: Vector2) -> void:
    var body := StaticBody2D.new()
    body.position = at
    body.collision_layer = 1
    body.collision_mask = 1

    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)

    var visual := Polygon2D.new()
    visual.polygon = PackedVector2Array([
        Vector2(-size.x * 0.5, -size.y * 0.5),
        Vector2(size.x * 0.5, -size.y * 0.5),
        Vector2(size.x * 0.5, size.y * 0.5),
        Vector2(-size.x * 0.5, size.y * 0.5)
    ])
    visual.color = Color("#385947")
    body.add_child(visual)
    add_child(body)

func _draw() -> void:
    var view := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, Vector2(WORLD_WIDTH, view.y)), Color("#142d35"))
    draw_rect(Rect2(0, 0, WORLD_WIDTH, view.y * 0.62), Color("#244b4b"))
    # Distant Western Ghats silhouettes.
    for i in range(6):
        var x := float(i) * 260.0 - 30.0
        var peak := 150.0 + float((i * 37) % 90)
        var ridge := PackedVector2Array([
            Vector2(x, 430), Vector2(x + 95, peak),
            Vector2(x + 185, 430), Vector2(x + 260, 300),
            Vector2(x + 340, 430)
        ])
        draw_colored_polygon(ridge, Color("#315e50"))
    # Monsoon sky glow and a simple paddy-green ground band.
    draw_rect(Rect2(0, FLOOR_Y, WORLD_WIDTH, 150), Color("#294b38"))
