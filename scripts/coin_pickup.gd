extends Area2D

@export var value: int = 5

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    queue_redraw()

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("hero"):
        GameState.add_coins(value)
        queue_free()

func _draw() -> void:
    draw_circle(Vector2.ZERO, 12.0, Color("#f3c84f"))
    draw_circle(Vector2.ZERO, 7.0, Color("#fff0a8"))
    draw_line(Vector2(-3, -7), Vector2(-3, 7), Color("#b17b28"), 2.0)
