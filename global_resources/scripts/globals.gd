extends Node
var global_script=self
##The time the player starts with when entering a new zone.
var starting_time: float = 120
var timer_active: bool = true
var time_paused: bool = false
var possible_recipes: Array[Recipe]
var screen_transition_state: String = "fade_out"
var screen_transition_state_complete: bool = false
var player: Player
var current_zone: Zone
var player_stats: Dictionary = {"max_speed":400,"max_speed_multiplier":1.0,"move_speed":120}
var player_relics: Dictionary[String,int]
@onready var time_left: float = starting_time
@onready var hud=get_tree().get_first_node_in_group("hud")
@onready var map_size=get_tree().get_first_node_in_group("zone").map_size

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	add_recipe("failed"); add_recipe("fruit_salad"); add_recipe("kiwis");
	add_recipe("baby_berry_juice"); add_recipe("putrid_plum_puree");
	add_user_signal("update_interactables_in_range")
func _process(delta: float) -> void:
	timer_active=true
	if get_tree().get_first_node_in_group("player")!=null:
		player=get_tree().get_first_node_in_group("player")
		
	if get_tree().get_first_node_in_group("zone")!=null:
		current_zone=get_tree().get_first_node_in_group("zone")
		
	if current_zone.zone_name=="monster_inside":
		time_left=Globals.starting_time
		timer_active=false
	manage_pausing()
	update_interactable_in_range()
	if !get_tree().paused:
		if timer_active: time_left-=delta
func get_food_result():
	var food_result: Recipe = possible_recipes[0]
	var recipe_passed: bool = true
	for recipe_num in possible_recipes.size():
		recipe_passed=player.get_food_stack_dictionary()==possible_recipes[recipe_num].ingredients
		if recipe_passed:
			food_result=possible_recipes[recipe_num]
	print(food_result.recipe_name)
	return food_result
func remove_specific_food_from_stack(ingredient):
	for i in player.get_stacked_ingredients().size():
		if player.get_stacked_ingredients()[i].food_name==ingredient:
			player.stack.remove_child(player.get_stacked_ingredients()[i])
			break
func add_food_to_stack(food,quality:float=1):
	var stacked_ingredient=preload("res://food/food_stack/stacked_ingredient.tscn")
	var ingredient_stack=player.bowl.find_child("Stack")
	var food_type: Food = load("res://food/foods/"+str(food)+".tscn").instantiate()
	
	var new_stacked_ingredient: StackedIngredient =stacked_ingredient.instantiate()
	ingredient_stack.add_child(new_stacked_ingredient)
	
	new_stacked_ingredient.stack_number=ingredient_stack.get_child_count()
	new_stacked_ingredient.height=food_type.stack_sprite.texture.get_height()*food_type.stack_sprite.scale.y
	new_stacked_ingredient.food_quality=quality
	new_stacked_ingredient.food_name=food
	food_type.stack_sprite.reparent(new_stacked_ingredient)
	food_type.stack_sprite.position=Vector2(0,-(food_type.stack_sprite.texture.get_height()*food_type.stack_sprite.scale.y)/2)
	food_type.stack_sprite.rotation=0
func add_recipe(recipe: String):
	possible_recipes.insert(possible_recipes.size(),load("res://recipes/"+recipe+".tres"))
func add_time(seconds,minutes):
	time_left+=seconds+(minutes*60)
func update_interactable_in_range():
	if get_tree().get_node_count_in_group("player")>0:
		player.interactables_in_range=[]
		emit_signal("update_interactables_in_range")
func get_food(food):
	var gotten_food: Food = load("res://food/foods/"+str(food)+".tscn").instantiate()
	return gotten_food
func manage_pausing():
	var inventory = hud.find_child("Inventory")
	get_tree().paused=false
	if inventory.inventory_shown:
		get_tree().paused=true
	for i in hud.get_child_count():
		if hud.get_child(i).is_in_group("minigame"):
			get_tree().paused=true
func number_is_less_than(x,y):
	return x<y
func number_is_greater_than(x,y):
	return x>y
func number_is_equal_to(x,y):
	return x==y
func send_player_to_zone(destination:StringName):
	var zone_file_string="res://zones/zone_scenes/"+str(destination)+".tscn"
	var new_zone=load(zone_file_string)
	if new_zone!=null:
		get_tree().change_scene_to_file(zone_file_string)
