extends CharacterBody2D

@export var engine_sound: AudioStream
@export var shoot_sound: AudioStream

@onready var sprite: Sprite2D = $Sprite2D
const SPEED = 350.0
const in_round_bonus = 150
var health = 100
@onready var left: Marker2D = $left
@onready var right: Marker2D = $right
@export var bullet: PackedScene
@onready var main := get_tree().get_first_node_in_group("main_window")
@onready var flame_back: Sprite2D = $flame_back
@onready var audio: AudioStreamPlayer2D = $audio

var moving_to_shop = false
var shooting_speed = 0.5
var can_shoot = true
var allowed_to_move = true
var at_shop = true

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if Input.is_action_pressed("x") and can_shoot:
		shoot()
	
	if moving_to_shop and global_position.y < main.player_2.global_position.y:
		global_position.y += SPEED * delta
		update_audio(false)
		if not audio.playing:
			audio.play()

func rotate_player() -> void:
	rotation = PI

func move_to_shop() -> void:
	allowed_to_move = false
	can_shoot = false
	await get_tree().create_timer(2).timeout
	flame_back.visible = true
	rotate_player()
	global_position = main.player_1.global_position
	moving_to_shop = true

func _physics_process(delta: float) -> void:
	if allowed_to_move:
		var xDirection = 0
		var yDirection = 0
		
		var y_min = 0 if main.in_round else 720
		var y_max = 720 if main.in_round else 1440
		if main.in_round:
			if (Input.is_action_pressed("a") or Input.is_action_pressed("ui_left")) and position.x - sprite.get_rect().size.x > 0:
				xDirection = -1
			if (Input.is_action_pressed("d") or Input.is_action_pressed("ui_right")) and position.x + sprite.get_rect().size.x < 1280:
				xDirection = 1
			
			velocity = Vector2(xDirection, yDirection).normalized() * (SPEED + in_round_bonus)
			move_and_slide()
			flame_back.visible = false
		elif at_shop:
			if (Input.is_action_pressed("w") or Input.is_action_pressed("ui_up")):
				yDirection = -1
			if (Input.is_action_pressed("a") or Input.is_action_pressed("ui_left")) and position.x - sprite.get_rect().size.x > 0:
				xDirection = -1
			if (Input.is_action_pressed("s") or Input.is_action_pressed("ui_down")):
				yDirection = 1
			if (Input.is_action_pressed("d") or Input.is_action_pressed("ui_right")) and position.x + sprite.get_rect().size.x < 1280:
				xDirection = 1
			
			velocity = Vector2(xDirection, yDirection).normalized() * SPEED
			move_and_slide()
			
			if velocity != Vector2.ZERO:
				# If 'W' makes him turn left, your sprite faces UP by default. 
				# We add PI/2 (90 degrees) to compensate.
				var target_angle = velocity.angle() + (PI / 2)
				rotation = lerp_angle(rotation, target_angle, 0.2)
				flame_back.visible = true
				update_audio(false)
				if not audio.playing:
					audio.play()
			else:
				audio.stop()
				flame_back.visible = false
		

func take_damage() -> void:
	health -= 20
	if health <= 0:
		print("game over")
		queue_free()

func shoot() -> void:
	var left_bullet = bullet.instantiate()
	var right_bullet = bullet.instantiate()
	
	left_bullet.global_position = left.global_position
	right_bullet.global_position = right.global_position
	
	left_bullet.direction = Vector2.UP.rotated(rotation)
	right_bullet.direction = Vector2.UP.rotated(rotation)
	
	var root_scene = get_tree().current_scene
	root_scene.add_child(left_bullet)
	root_scene.add_child(right_bullet)
	update_audio(true)
	audio.play()
	
	can_shoot = false
	start_shoot_timer()

func start_shoot_timer():
	await get_tree().create_timer(shooting_speed).timeout
	can_shoot = true

func update_audio(shoot) -> void:
	var target_sound = shoot_sound if shoot else engine_sound
	
	# Only swap if the sound is actually different to avoid restarts
	if audio.stream != target_sound:
		audio.stream = target_sound
		if velocity != Vector2.ZERO:
			audio.play()

func _on_box_area_entered(area: Area2D) -> void:
	if area.name == "shop":
		moving_to_shop = false
		can_shoot = false
		allowed_to_move = true
		at_shop = true
		main.start_round_area.monitoring = true
