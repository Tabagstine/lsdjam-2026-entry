extends Node2D
class_name WorldTransporation
@export var destination: StringName
@onready var interactable_component: InteractableComponent = $InteractableComponent



func _process(delta: float) -> void:
	interactable_component.interacted=Input.is_action_just_pressed("interact")
	interactable_component.tick()
func interacted():
	Globals.send_player_to_zone(destination)
	print(destination)
