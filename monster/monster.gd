extends CharacterBody2D
@onready var interactable_component: InteractableComponent = $InteractableComponent

var requested_food: String = "baby_berry_juice"
var anger: float = 0
var fed: bool = false


func _ready() -> void:
	$RequestBubble.recipe=load("res://recipes/"+requested_food+".tres")
	$Sprite.play("default")
func _process(_delta: float) -> void:
	$RequestBubble.active=interactable_component.can_interact
	
	if fed and Globals.screen_transition_state_complete:
		Globals.send_player_to_zone("monster_inside")
		queue_free()
	
	interactable_component.interacted=Input.is_action_just_pressed("interact")
	interactable_component.tick()
func interacted():
	if Globals.player.get_food_stack_array().has(requested_food):
		for i in Globals.player.get_stacked_ingredients().size():
			if Globals.player.get_stacked_ingredients()[i].food_name==requested_food:
				if Globals.player.get_stacked_ingredients()[i].food_quality>=0.4:
					food_given()
				Globals.remove_specific_food_from_stack(requested_food)
				break
func food_given():
	Globals.screen_transition_state="fade_in"
	fed=true
