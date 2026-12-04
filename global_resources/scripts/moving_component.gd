extends Node
##Used for giving character body 2Ds basic motion. Does not control behavior.
class_name MovingComponent

@export_category("Node Information")
@export var body: CharacterBody2D
@export_category("Movement Information")
@export var move_speed: float
@export var acceleration: float
var speed_multiplier: float = 1
var move_direction: Vector2

func tick(delta):
	body.velocity+=move_speed*speed_multiplier*delta*move_direction
	body.velocity*=acceleration
	body.move_and_slide()
