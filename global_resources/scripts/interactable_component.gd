extends Node
class_name InteractableComponent

@export var body: Node2D
@export var interact_audio_player: AudioStreamPlayer2D
@export var interaction_range: float
@export var interaction_visual: Node

##Whether or not the conditions for interaction have been met.
var can_interact: bool = false
##Whether or not an interaction request has been made.
var interacted: bool = false
##Whether or not the body is close enough to interact with the target.
var in_range: bool = false
##Whether or not interaction has been disabled.
var interaction_locked: bool = false

func _ready() -> void:
	Globals.connect("update_interactables_in_range",add_to_interactables_in_range)
func tick():
	var target=null
	if is_inside_tree():
		target=get_tree().get_first_node_in_group("player")
	if target!=null:
		if interaction_visual!=null:
			var closest: bool = target.get_closest_interactable()==body
			in_range = body.global_position.distance_to(target.global_position)<interaction_range
			if closest and in_range and !interaction_locked:
				can_interact=true
			else:
				can_interact=false
		interaction_visual.visible=can_interact
		if can_interact and interacted:
			if body.has_method("interacted"):
				if interact_audio_player!=null:
					interact_audio_player.pitch_scale=randf_range(0.85,1.15)
					interact_audio_player.stream=load("res://sound_effects/item_pickup"+str(randi_range(1,2))+".wav")
					interact_audio_player.play()
				body.interacted()
		pass
func add_to_interactables_in_range():
	if in_range:
		var target=get_tree().get_first_node_in_group("player")
		target.interactables_in_range.insert(0,body)
