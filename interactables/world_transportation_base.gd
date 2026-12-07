extends Node2D
class_name WorldTransporation
@export var destination: StringName
@onready var interactable_component: InteractableComponent = $InteractableComponent

var selected: bool = false
var time_since_transition_complete: float

func _ready() -> void:
	$Sprite.material=load("res://interactables/world_transportation/color_to_"+destination+".tres")
func _process(delta: float) -> void:
	if selected and Globals.screen_transition_state_complete:
		time_since_transition_complete+=delta*60
		if time_since_transition_complete>5:
			Globals.send_player_to_zone(destination)
	
	interactable_component.interacted=Input.is_action_just_pressed("interact")
	interactable_component.tick()
func interacted():
	Globals.screen_transition_state="fade_in"
	selected=true
