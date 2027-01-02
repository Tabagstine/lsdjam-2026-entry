extends CharacterBody2D
class_name Player

@onready var bowl: Node2D = $Bowl
@onready var stack: Node2D = $Bowl/Stack
@onready var bowl_start_pos: Vector2 = $Bowl.position
@onready var camera: Camera2D = $Camera
@onready var moving_component: MovingComponent = $MovingComponent

@onready var terrain:TileMapLayer=get_tree().get_first_node_in_group("zone").find_child("TerrainTiles")
@onready var zone: Zone = get_tree().get_first_node_in_group("zone")

var move_direction: Vector2
var interactables_in_range: Array[Node2D]
var water_depth: float = 0.1
var status: StringName = "idle"
var last_move_direction:=Vector2(1,0)
var direction_changed: bool = false
var camera_target_zoom:=0.8
var camera_bounds:=Vector2(0.5,1)

func _ready() -> void:
	$Sprite.play("idle")
	camera.limit_left=0
	camera.limit_right=Globals.map_size.x*32
	camera.limit_top=50
	camera.limit_bottom=Globals.map_size.y*32	
func _physics_process(delta: float) -> void:
	manage_camera()
	moving_component.move_speed=Globals.player_stats["max_speed"]
	
	if Input.is_action_just_pressed("debug_action"):
		position=get_tree().get_first_node_in_group("monster").position
	
	$Label.text=str(get_stepped_tile_type())
	moving_component.max_speed_multiplier=1
	if get_stepped_tile_type()=="Water":
		moving_component.max_speed_multiplier=0.7
		water_depth=lerpf(water_depth,0.25,0.5)
	else:
		water_depth=lerpf(water_depth,0,0.5)
	moving_component.max_speed_multiplier*=Globals.player_stats["max_speed_multiplier"]
	var shader_material=preload("res://player/water_shader_material.tres")
	shader_material.set_shader_parameter("water_depth",water_depth)
	$Sprite.material=shader_material
	bowl.position.x=lerpf(bowl.position.x,signf(last_move_direction.x)*35,delta*10)
	bowl.position.y=lerpf(bowl.position.y,bowl_start_pos.y,delta*15)
	bowl.rotation=lerpf(bowl.rotation,signf(move_direction.x)/8,delta*10)
	for i in $BackArm.get_children():
		i.set_point_position(1,bowl.position/Vector2(1.2,1))
	
	if Input.is_action_just_pressed("delete_recent_food"):
		if !get_stacked_ingredients().is_empty():
			$SoundPlayer.pitch_scale=randf_range(0.8,1.2)
			$SoundPlayer.play()
			get_stacked_ingredients()[0].remove()
			bowl.position.y+=4
	
	direction_changed=false
	move_direction=Input.get_vector("move_left","move_right","move_up","move_down")
	if move_direction.x!=0 and last_move_direction.x!=0:
		if sign(last_move_direction.x)!=sign(move_direction.x):
			direction_changed=true
		last_move_direction=move_direction
		
	moving_component.move_direction=move_direction
	moving_component.tick(delta)
	
	set_status()
	set_visuals()
func set_status():
	var sprite=$Sprite
	status="idle"
	if velocity.length()>10:
		status="walking"
	if sprite.animation=="turn" and sprite.frame!=2.0:
		status="turning"
	if direction_changed:
		status="turning"
func set_visuals():
	var sprite=$Sprite
	if status!="turning":
		sprite.flip_h=sign(last_move_direction.x)==-1
	match status:
		"idle": sprite.play("idle")
		"walking": sprite.play("walk")
		"turning": sprite.play("turn")
func get_food_stack_dictionary():
	var food_stack_dictionary: Dictionary
	for i in stack.get_children():
		if i.is_in_group("stacked_ingredient"):
			var current_name=i.food_name
			if food_stack_dictionary.has(current_name):
				food_stack_dictionary[current_name]+=1
			else:
				food_stack_dictionary[current_name]=1
	return food_stack_dictionary
func get_food_stack_array():
	var food_stack: Array
	for i in stack.get_children():
		if i.is_in_group("stacked_ingredient"):
			food_stack.append(i.food_name)
	return food_stack
func get_stacked_ingredients():
	var stacked_ingredients: Array[StackedIngredient]
	for i in stack.get_child_count():
		if stack.get_child(i).is_in_group("stacked_ingredient"):
			var iterated_child: StackedIngredient = stack.get_child(i)
			stacked_ingredients.insert(0,iterated_child)
	return stacked_ingredients
func get_closest_interactable():
	if interactables_in_range.size()>0:
		var closest_item=interactables_in_range[0]
		for i in interactables_in_range.size():
			if interactables_in_range[i].position.distance_to(position)<closest_item.position.distance_to(position):
				closest_item=interactables_in_range[i]
		return closest_item
	else:
		return
func get_stepped_tile_type():
	if terrain.get_cell_tile_data(terrain.local_to_map(position))!=null:
		return terrain.get_cell_tile_data(terrain.local_to_map(position)).get_custom_data("Tile Type")
	else:
		return "Water"
func manage_camera():
	if Input.is_action_just_released("zoom_in"):
		camera_target_zoom+=0.1
	if Input.is_action_just_released("zoom_out"):
		camera_target_zoom-=0.1
	camera_target_zoom=clampf(camera_target_zoom,camera_bounds.x,camera_bounds.y)
	camera.zoom=lerp(camera.zoom,Vector2(camera_target_zoom,camera_target_zoom),0.4)
	camera.enabled=!zone.use_custom_camera
	
