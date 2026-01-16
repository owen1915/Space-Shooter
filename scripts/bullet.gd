extends Node2D

const bullet_speed = 600
@onready var main := get_tree().get_first_node_in_group("main_window")

var direction : Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += direction * bullet_speed * delta
	
	if position.length() > 5000:
		queue_free()

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("Destroy"):
		area.destroy()
		queue_free()
