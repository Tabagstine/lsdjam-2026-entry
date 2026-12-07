extends Node2D
class_name WorldTransporation
@export var destination: StringName = "test_zone"
@onready var interactable_component: InteractableComponent = $InteractableComponent

var selected: bool = false
var time_since_transition_complete: float
var mouth_state: String = "closed"

func _ready() -> void:
	var loaded_material=load("res://interactables/world_transportation/materials/color_to_"+destination+".tres")
	$Sprite.material=loaded_material
func _process(delta: float) -> void:
	match mouth_state:
		"closing":
			$Sprite.play("close_mouth")
		"closed":
			$Sprite.play("idle_closed")
		"opening":
			$Sprite.play("open_mouth")
		"opened":
			$Sprite.play("idle_open")
	
	if interactable_component.can_interact:
		if mouth_state=="closed":
			mouth_state="opening"
	else:
		if mouth_state=="opened":
			mouth_state="closing"

	if selected and Globals.screen_transition_state_complete:
		time_since_transition_complete+=delta*60
		if time_since_transition_complete>5:
			Globals.send_player_to_zone(destination)
	
	interactable_component.interacted=Input.is_action_just_pressed("interact")
	interactable_component.tick()
func interacted():
	Globals.screen_transition_state="fade_in"
	selected=true

func _on_sprite_animation_finished() -> void:
	match $Sprite.animation:
		"close_mouth":
			mouth_state="closed"
		"open_mouth":
			mouth_state="opened"
