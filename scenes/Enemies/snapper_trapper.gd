extends CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D
@onready var detection_area = $DetectionArea
@onready var collision_shape = $CollisionShape2D


var player_in_range = false
var player_ref = null

var is_lunging = false
var home_position: Vector2
var lunge_distance = 40.0   # how far forward it snaps, in pixels
var lunge_out_time = 0.15   # how fast it lunges forward
var lunge_back_time = 0.3   # how fast it returns
var cooldown = 1.0          # pause before it can lunge again

func _ready():
	home_position = position
	detection_area.body_entered.connect(_on_detection_area_body_entered)
	detection_area.body_exited.connect(_on_detection_area_body_exited)
	animated_sprite.play("Idle")

func _on_detection_area_body_entered(body):
	print("enemy spotted")
	if body.is_in_group("Player"):
		print("come to papa")
		player_in_range = true
		player_ref = body
		if not is_lunging:
			lunge()

func _on_detection_area_body_exited(body):
	if body.is_in_group("Player"):
		player_in_range = false
		player_ref = null

func _physics_process(delta):
	# Nothing needed here for now since the lunge is handled by
	# the tween + signals above, but this is where you'd add
	# anything that needs to run every frame later (e.g. facing
	# direction toward the player before lunging).
	pass

func lunge():
	is_lunging = true
	animated_sprite.play("Attack")
	
	var hitbox_home = collision_shape.position
	var tween = create_tween()
	tween.tween_property(collision_shape, "position", hitbox_home + Vector2(0, lunge_distance), lunge_out_time)
	tween.tween_property(collision_shape, "position", hitbox_home, lunge_back_time)
	
	
	await tween.finished
	animated_sprite.play("Idle")
	
	await get_tree().create_timer(cooldown).timeout
	is_lunging = false
	
	if player_in_range:
		lunge()
#func lunge():
	#is_lunging = true
	#animated_sprite.play("Attack")
	#
	#var tween = create_tween()
	#tween.tween_property(self, "position", home_position + Vector2(0, lunge_distance), lunge_out_time)
	#tween.tween_property(self, "position", home_position, lunge_back_time)
	#
	#await tween.finished
	#animated_sprite.play("Idle")
	#
	#await get_tree().create_timer(cooldown).timeout
	#is_lunging = false
	#
	## If the player is still hanging around after cooldown, lunge again
	#if player_in_range:
		#lunge()
