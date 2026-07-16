extends CharacterBody2D

# defining vars
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var direction = 1

# movement vars
@export var walk_speed = 100.0
@export var reg_speed = 175.0
@export_range(0, 1) var deceleration = 0.1
@export_range(0, 1) var acceleration = 0.1
@onready var animated_sprite = $AnimatedSprite2D

# jump vars
@export var jump_velocity = -400.0
@export_range(0, 1) var variable_jump_deceleration = 0.347

# editor dash vars
@export var unlocked_dash = true
@export var dash_speed = 665.0
@export var dash_max_distance = 100.0
@export var dash_curve : Curve
@export var dash_cooldown = 1.5

# private dash vars
var is_dashing = false
var dash_start_position = 0
var dash_direction = 0
var dash_timer = 0
var was_on_floor = true

# player state vars
var is_dead = false

# main function called every frame
func _physics_process(delta):
	# does nothing if dead (might not actually need this)
	if is_dead: pass
	
	# gets direction for horizontal movement and dash
	direction = Input.get_axis("left_move", "right_move")
	
	
	# Handles jump
	jump(delta)

	# Handles movement
	horizontal(direction)
	
	# handles dash
	dash(delta, direction)

	# applies all movement
	move_and_slide()
	
	#landing animation info
	if is_on_floor() and not was_on_floor:
		animated_sprite.play("Land")
	
	was_on_floor = is_on_floor()

	#Handles sprite animation
	update_animation(direction)

# handles jumping and jump gravity
func jump(delta):
	if is_dashing == true:
		return
	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	# decelerates when jump is released, only happens when velocity is upwards
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= variable_jump_deceleration


# handles left and right movement including slow walking
func horizontal(direction):
	var speed = walk_speed if Input.is_action_pressed("slow_walk") else reg_speed
	
	if direction:
		if direction != 0:
			$AnimatedSprite2D.flip_h = direction > 0
		velocity.x = move_toward(velocity.x, direction * speed, speed * acceleration)
	else:
		velocity.x = move_toward(velocity.x, 0, reg_speed * deceleration)


func dash(delta, direction):
	if unlocked_dash and Input.is_action_just_pressed("dash") and not is_dashing and dash_timer <= 0 and not direction == 0:
		is_dashing = true 
		animated_sprite.play("Dash")
		dash_start_position = position.x
		dash_direction = direction
		dash_timer = dash_cooldown
	
	if is_dashing:
		var current_pos = abs(position.x - dash_start_position)
		
		if current_pos >= dash_max_distance or is_on_wall():
			is_dashing = false
		else:
			velocity.x = dash_direction * dash_speed * dash_curve.sample(current_pos / dash_max_distance)
			velocity.y = 0
	
	if dash_timer > 0:
		dash_timer -= delta

func update_animation(direction):
	if is_dashing == true:
		return
	if not is_on_floor():
		if velocity.y < 0:
			if animated_sprite.animation != "Jump":
				animated_sprite.play("Jump")
		else:
			if animated_sprite.animation != "Fall":
				animated_sprite.play("Fall")
	elif direction != 0:
		animated_sprite.flip_h = direction > 0
		if animated_sprite.animation != "Run":
			animated_sprite.play("Run")
	else:
		if animated_sprite.animation != "Idle":
			animated_sprite.play("Idle")

#func collision():
	

func death():
	is_dead = true
	get_tree().change_scene_to_file("res://scenes/death_screen.tscn")
