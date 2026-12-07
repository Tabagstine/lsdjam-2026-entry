extends Node2D
class_name Zone

@export_group("Global Information")
##If disabled, the zone will be pre-made and NOT generated.
@export var use_world_generation: bool = true
##Whether the world will use its own camera or not.
@export var use_custom_camera: bool = false
@export_group("World Generation")
##How large the map will be in width and height
@export var map_size:=Vector2(64,64)
##How much of the map will be sea
@export_range(-0.5,1) var sea_level: float = 0
@export_range(0,1) var sand_amount: float =0.04
##Noise patterns for elevation, temperature, and humidity
@export var noises: Dictionary [StringName,FastNoiseLite] ={"elevation":preload("res://zones/default_noise.tres"),"temperature":preload("res://zones/default_noise.tres")}
@export var biomes: Array[Biome]
@export var defualt_biome: StringName
##Changes the priorty for biomes. Items higher up override lower biomes.
@export_group("Item Generation")
@export var items_to_be_generated: Array[GeneratedItem]

@onready var terrain_tiles: TileMapLayer = $TerrainTiles
##Items that have been generated get added to the array
var generated_items: Array
var greatest_elevation_info:={"value":-999,"position":Vector2(0,0)}
var lowest_elevation_info:={"value":999,"position":Vector2(0,0)}
var target_camera_zoom

func _ready() -> void:
	Globals.screen_transition_state="fade_out"
	if has_node("Camera"):
		var camera: Camera2D=get_node("Camera")
		target_camera_zoom=camera.zoom
		camera.zoom=Vector2(2,2)

	if use_world_generation:
		generate_terrain()
		generate_post_terrain_items()
func _process(_delta: float) -> void:
	if has_node("Camera"):
		var camera: Camera2D=get_node("Camera")
		camera.zoom=lerp(camera.zoom,target_camera_zoom,0.12)
	
	if use_world_generation:
		var local_to_map=terrain_tiles.local_to_map(Globals.player.position)
		var tile_moisture=noises.moisture.get_noise_2d(local_to_map.x,local_to_map.y)
		var tile_temperature=noises.temperature.get_noise_2d(local_to_map.x,local_to_map.y)
	#print("Moisture: "+str(tile_moisture)+" | Temperature: "+str(tile_temperature)+" | Biome: "+str(get_cell_biome(local_to_map.x,local_to_map.y)))
func generate_terrain():
	terrain_tiles.z_index=-4096
	for i in noises.keys().size():
		noises.get(noises.keys()[i]).seed=randi()
	
	for x:int in map_size.x:
		for y:int in map_size.y:
			var elevation=noises.elevation.get_noise_2d(x,y)
			if elevation>sea_level:
				#Land generation
				match get_cell_biome(x,y):
					"Forest": terrain_tiles.set_cell(Vector2i(x,y),0,Vector2i(0,0))
					"Desert": terrain_tiles.set_cell(Vector2i(x,y),0,Vector2i(2,0))
					_:terrain_tiles.set_cell(Vector2i(x,y),0,Vector2i(1,0))
				if elevation<sea_level+sand_amount:
					terrain_tiles.set_cell(Vector2i(x,y),0,Vector2i(2,0))
			else:
				#Water generation
					terrain_tiles.set_cell(Vector2i(x,y),0,Vector2i(3,0))
func generate_post_terrain_items():
	greatest_elevation_info={"value":-99999,"position":Vector2(0,0)}
	lowest_elevation_info={"value":99999,"position":Vector2(0,0)}
	
	for i in items_to_be_generated:
		var current_item=i
		if current_item.use_noise_generation:
			current_item.noise_generation.seed=randi()
		for x: int in map_size.x:
			for y: int in map_size.y:
				var iterated_tile=terrain_tiles.get_cell_tile_data(Vector2i(x,y))
				var elevation=noises["elevation"].get_noise_2d(x,y)
				
				if current_item.force_spawn:
					if check_if_tile_requirement_met(current_item,x,y):
						if greatest_elevation_info["value"]<elevation: #Greatest elevation tile
							greatest_elevation_info["position"]=Vector2(x,y)
							greatest_elevation_info["value"]=elevation
						if lowest_elevation_info["value"]>elevation: #Lowest elevation tile
							lowest_elevation_info["position"]=Vector2(x,y)
							lowest_elevation_info["value"]=elevation
				
				var item_spawn_passed:=true
				if current_item.use_noise_generation:
					item_spawn_passed=current_item.noise_generation.get_noise_2d(x,y)>current_item.noise_requirement
				if randi_range(0,current_item.not_spawn_chance)!=0:
					item_spawn_passed=false
				if !check_if_tile_requirement_met(current_item,x,y): 
					item_spawn_passed=false
				if current_item.boundary_type!="Ignore":
					if !get_boundary_passed(current_item,x,y,current_item.boundary_type=="Inverted"):
						item_spawn_passed=false
				if item_spawn_passed:
					var elevation_requirement_call=Callable(Globals,current_item.elevation_requirement)
					if elevation_requirement_call.call(elevation,current_item.elevation_value):
						if generated_items.count(current_item)<current_item.maximum_amount:
							generated_items.append(current_item)
							var new_item=current_item.scene.instantiate()
							new_item.position=Vector2(x,y)*32
							add_child(new_item)
		
		if generated_items.count(current_item)<1 and current_item.force_spawn:
			print("regular spawn failed")
			if current_item.force_spawn:
				var new_item=current_item.scene.instantiate()
				generated_items.append(current_item)
				match current_item.fallback:
					"greatest_number": new_item.position=greatest_elevation_info["position"]*32
					"smallest_number": new_item.position=lowest_elevation_info["position"]*32
				add_child(new_item)
func spawn_food(food,spawn_position):
	var new_food:Food=load("res://food/foods/"+str(food)+".tscn").instantiate()
	new_food.position=spawn_position
	add_child(new_food)
func get_cell_biome(cell_x,cell_y):
	var biome_gotten: String = defualt_biome
	if noises.elevation.get_noise_2d(cell_x,cell_y)<sea_level:
		biome_gotten="Plains Ocean"
	for i in biomes.size():
		if see_if_biome_requirement_met(i,cell_x,cell_y):
			biome_gotten=biomes[i].biome_name
			if noises.elevation.get_noise_2d(cell_x,cell_y)<sea_level:
				biome_gotten=biome_gotten+" Ocean"
			return biome_gotten
	return biome_gotten
func see_if_biome_requirement_met(biome_number:int,cell_x:int,cell_y:int):
	var requirments_met: Array[String]
	var given_biome=biomes[biome_number]
	var requirement=Callable(Globals,given_biome.temperature_requirement)
	if requirement.call(noises.temperature.get_noise_2d(cell_x,cell_y),given_biome.temperature_value):
		requirments_met.append("temperature")
	requirement=Callable(Globals,given_biome.moisture_requirement)
	if requirement.call(noises.moisture.get_noise_2d(cell_x,cell_y),given_biome.moisture_value):
		requirments_met.append("moisture")
	return requirments_met.has("temperature") and requirments_met.has("moisture")
func check_if_tile_requirement_met(current_item:GeneratedItem,x,y):
	var req_met=true
	var wanted_tile=current_item.tile_type
	var wanted_biome=current_item.biome

	if terrain_tiles.get_cell_tile_data(Vector2(x,y)).get_custom_data("Tile Type")!=wanted_tile: 
		if wanted_tile!="Any": req_met=false
	if get_cell_biome(x,y)!=wanted_biome: 
		if wanted_biome!="Any": req_met=false
	return req_met
func get_boundary_passed(item:GeneratedItem,x,y,inverted:bool=false):
	var boundary_passed:=true
	var bounds=item.spawning_boundaries
	if (x<bounds.x or y<bounds.y) or (x>bounds.z or y>bounds.w):
		boundary_passed=false
	if inverted:
		boundary_passed=!boundary_passed
	return boundary_passed
