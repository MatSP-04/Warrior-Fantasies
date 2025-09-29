extends CharacterBody2D

const SPEED = 600.0
const JUMP_VELOCITY = -600.0
var jump_count = 0

@onready var anim = get_node("AnimationPlayer")
@onready var winLabel = $Camera2D/Label
@onready var timer = $Camera2D/Timer

var finished = false
	
func _physics_process(delta:float) -> void:
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jump_count = 0
		 	
	if Input.is_action_just_pressed("ui_accept") and jump_count < 2:
		jump_count += 1
		velocity.y = JUMP_VELOCITY
		anim.play("jump")		
	
	var direction := Input.get_axis("ui_left", "ui_right")
	
	if direction == -1:
		get_node("AnimatedSprite2D").flip_h = true
	elif direction == 1:
		get_node("AnimatedSprite2D").flip_h = false
	
	if direction:
		velocity.x = direction * SPEED
		if velocity.y ==0:
			anim.play("walking")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if velocity.y == 0:
			anim.play("idle")
	if velocity.y > 0:
		anim.play("fall")
		
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	if finished and timer.is_stopped():
		self.get_parent().queue_free()
		get_tree().change_scene_to_file(("res://GodotCredits.tscn"))	
	
	move_and_slide()
	
func _on_area_2d_2_body_entered(body: Node2D) -> void:
		print("Something entered:", body)
		if body is CharacterBody2D:
			get_tree().change_scene_to_file("res://GodotCredits.tscn")
			winLabel.visible = true
			finished = true
