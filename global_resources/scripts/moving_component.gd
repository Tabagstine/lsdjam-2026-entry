extends Node
##Used for giving character body 2Ds basic motion. Does not control behavior.
class_name MovingComponent

@export_category("Node Information")
@export var body: CharacterBody2D
@export_category("Movement Information")
@export var max_speed: float
@export var move_speed: float
@export var acceleration: float
@export var deceleration: float
var max_speed_multiplier: float = 1
var move_direction: Vector2

func tick(delta):
	var velocity_lerp: float
	if move_direction==Vector2(0,0):
		velocity_lerp=move_speed*deceleration
	else:
		velocity_lerp=move_speed*acceleration
	body.velocity=body.velocity.move_toward(max_speed*max_speed_multiplier*move_direction,velocity_lerp*delta)
	body.move_and_slide()
