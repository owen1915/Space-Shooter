extends Node2D

@onready var shooting: Marker2D = $shooting
@onready var shop: Marker2D = $shop
@onready var player_1: Marker2D = $player_1
@onready var player_2: Marker2D = $player_2
@onready var player: CharacterBody2D = $Player
@onready var start_round_area: Area2D = $start_round_area
@onready var upgrade_speed: Button = $CanvasLayer/UpgradeSpeed

var count = 0
var spawn_rate = 60
@export var asteroid: PackedScene
var asteroids_remaining = 0
@onready var cam: Camera2D = $cam

var in_round = true
var round_started = false
var curr_round = 1
var coins: int = 0

var round = {
	"a_count" : 3,
	"s_range" : [70, 150]
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_round()
	

func _process(delta: float) -> void:
	print(asteroids_remaining)
	pass
	
func start_round() -> void:
	if curr_round == 1:
		asteroids_remaining = round["a_count"]
	else:
		asteroids_remaining = round["a_count"] ** 2
		round["a_count"] = asteroids_remaining
	show_round_text(curr_round)
	
	start_spawn_timer()
	player.can_shoot = true
	in_round = true
	player.at_shop = false
	player.global_position = player_1.global_position
	player.global_rotation_degrees = 0
	cam.global_position = shooting.global_position
	print("Started Round ", curr_round)
	print(asteroids_remaining)

func start_spawn_timer():
	# Only wait and spawn if we actually have asteroids left to create
	if asteroids_remaining > 0:
		await get_tree().create_timer(randf_range(0.5, 1.0)).timeout
		spawn_asteroid()
		start_spawn_timer() # Loop only for spawning
	else:
		# If spawning is done, check every second if the screen is clear
		await get_tree().create_timer(1.0).timeout
		check_round_end()

func check_round_end():
	if get_tree().get_nodes_in_group("Destroy").is_empty():
		curr_round += 1
		in_round = false
		go_to_trader()
	else:
		# Wait and check again until screen is clear
		await get_tree().create_timer(0.5).timeout
		check_round_end()

func go_to_trader():
	coins += 3
	update_shop_ui()
	start_round_area.monitoring = false
	cam.global_position = shop.global_position
	player.move_to_shop()

func spawn_asteroid() -> void:
	var instance = asteroid.instantiate()
	instance.falling_speed = get_round_speed(curr_round)
	instance.global_position = Vector2(randi_range(0, 1280), -64)
	add_child(instance)
	asteroids_remaining -= 1
	print("spawned")

func get_round_speed(r) -> int:
	var min = round["s_range"][0]
	var max = round["s_range"][1]
	if r != 1:
		min = (min * 1.2)
		max = (max * 1.2)
	return randi_range(min, max)

@onready var round_label: Label = $CanvasLayer/Label

func show_round_text(num: int) -> void:
	round_label.text = "ROUND " + str(num)
	
	# Create a tween for the flashing effect
	var tween = create_tween()
	
	# 1. Fade In
	tween.tween_property(round_label, "modulate:a", 1.0, 0.3)
		# Make it grow slightly as it fades in
	round_label.scale = Vector2(0.8, 0.8)
	tween.parallel().tween_property(round_label, "scale", Vector2(1.2, 1.2), 0.3)
	# 2. Flash (Optional: quick on/off look)
	tween.tween_property(round_label, "modulate:a", 0.3, 0.1)
	tween.tween_property(round_label, "modulate:a", 1.0, 0.1)
	
	# 3. Stay on screen for a second
	tween.tween_interval(1.0)
	
	# 4. Fade Out
	tween.tween_property(round_label, "modulate:a", 0.0, 0.5)
	
func update_shop_ui():
	$CanvasLayer/CoinsDisplay.text = "Coins: " + str(coins)

func _on_upgrade_speed_pressed():
	var cost = 1
	if coins >= cost:
		coins -= cost
		player.shooting_speed -= 0.05 # Makes shooting faster
		player.shooting_speed = max(0.1, player.shooting_speed) # Cap for safety
		update_shop_ui()
