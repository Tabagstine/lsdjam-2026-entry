extends Node2D
class_name Zone

@export_group("Global Information")
##What the world will be named
@export var zone_name: StringName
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
var greatest_elevation_info:={"value":-999,"position":Vector2(0,0)} ##The position and value of the tile with the greatest elevation
var lowest_elevation_info:={"value":999,"position":Vector2(0,0)} ##The position and value of the tile with the greatest elevation
var random_tile_position:= Vector2(0,0)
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
	#Reset greatest/lowest elevation values
	greatest_elevation_info={"value":-999,"position":Vector2(0,0)}
	lowest_elevation_info={"value":999,"position":Vector2(0,0)}
	random_tile_position=Vector2(0,0)
	
	for i in items_to_be_generated: #Begin generation
		var random_tile_gotten:=false
		var current_item=i ##The iterated generated item
		if current_item.use_noise_generation:
			current_item.noise_generation.seed=randi()	
		for x: int in map_size.x:
			for y: int in map_size.y:
				var elevation=noises["elevation"].get_noise_2d(x,y) ##Elevation of the iterated tile
				if current_item.force_spawn: #Get fallback values
					if !random_tile_gotten:
						var tile_position=Vector2(randi_range(0,int(map_size.x)),randi_range(0,int(map_size.y))) ##Used to select a random tile
						if check_if_tile_requirement_met(current_item,tile_position.x,tile_position.y) and get_boundary_passed(current_item,tile_position.x,tile_position.y,current_item.boundary_type=="Inverted"):
							random_tile_gotten=true
							random_tile_position=Vector2(tile_position.x,tile_position.y)
					if check_if_tile_requirement_met(current_item,x,y) and get_boundary_passed(current_item,x,y,current_item.boundary_type=="Inverted"):
						if greatest_elevation_info["value"]<elevation: #Greatest elevation tile
							greatest_elevation_info["position"]=Vector2(x,y)
							greatest_elevation_info["value"]=elevation
						if lowest_elevation_info["value"]>elevation: #Lowest elevation tile
							lowest_elevation_info["position"]=Vector2(x,y)
							lowest_elevation_info["value"]=elevation
							
				#Regular spawning checks and spawning if passed
				var item_spawn_passed:=true ##Whether or not the generated item passed regular spawn checks
				var elevation_requirement_call=Callable(Globals,current_item.elevation_requirement)
				if current_item.use_noise_generation: #Noise check
					item_spawn_passed=current_item.noise_generation.get_noise_2d(x,y)>current_item.noise_requirement
				if !randf_range(0,99.9)<current_item.spawn_chance: #Spawn chance check
					if current_item.spawn_chance!=100: item_spawn_passed=false
				if !check_if_tile_requirement_met(current_item,x,y): #Tile type and biome check
					item_spawn_passed=false
				if current_item.boundary_type!="Ignore": #In bounds check
					if !get_boundary_passed(current_item,x,y,current_item.boundary_type=="Inverted"):
						item_spawn_passed=false
				if generated_items.count(current_item)>=current_item.maximum_amount: #Item amount check
					item_spawn_passed=false
				if !elevation_requirement_call.call(elevation,current_item.elevation_value): #Elevation check
					item_spawn_passed=false
				if item_spawn_passed: #Regular spawning success
					generated_items.append(current_item)
					var new_item=current_item.scene.instantiate()
					new_item.position=Vector2(x,y)*32
					add_child(new_item)
	
	#Force spawning when regular spawning has failed
		if generated_items.count(current_item)<1 and current_item.force_spawn:
			print("regular spawn failed | name: ",current_item.display_name)
			var new_item=current_item.scene.instantiate()
			generated_items.append(current_item)
			match current_item.fallback:
				"greatest_number": new_item.position=greatest_elevation_info["position"]*32
				"smallest_number": new_item.position=lowest_elevation_info["position"]*32
				"random_tile": new_item.position=random_tile_position*32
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
	var wanted_tiles=current_item.tile_types
	var wanted_biomes=current_item.biomes
	if terrain_tiles.get_cell_tile_data(Vector2(x,y))!=null:
		#Check if tile type is correct
		if !wanted_tiles.has(terrain_tiles.get_cell_tile_data(Vector2(x,y)).get_custom_data("Tile Type")): 
			if !wanted_tiles.has("Any"): req_met=false
		#Check if biome is correct
		if !wanted_biomes.has(get_cell_biome(x,y)): 
			if !wanted_biomes.has("Any"): req_met=false
	else:
		req_met=false
	return req_met
func get_boundary_passed(item:GeneratedItem,x,y,inverted:bool=false):
	var boundary_passed:=true
	var bounds=item.spawning_boundaries
	if (x<bounds.x or y<bounds.y) or (x>bounds.z or y>bounds.w):
		boundary_passed=false
	if inverted:
		boundary_passed=!boundary_passed
	return boundary_passed
