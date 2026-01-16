extends Area2D
class_name Asteroid

@onready var main_window: Window = get_window()
@onready var main := get_tree().get_first_node_in_group("main_window")

var falling_speed : int
var size: Vector2i
var dead = false
@onready var sprite_2d: Sprite2D = $Sprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	size = main_window.size


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if position.y < size.y + 100:
		position.y += delta * (falling_speed)
	else:
		queue_free()

func destroy() -> void:
	if dead:
		return
	
	dead = true
	queue_free()

func _on_area_2d_body_entered(body: Node2D) -> void:
	body.take_damage()
