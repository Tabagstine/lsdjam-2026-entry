extends Node2D
var recipe: Recipe
var active: bool = false
@export var item_display: PackedScene
@onready var input_grid: GridContainer = $InputGrid
@onready var output_grid: GridContainer = $OutputGrid


func _process(_delta: float) -> void:
	if active:
		modulate=lerp(modulate,Color(1.0, 1.0, 1.0, 1.0),0.2)
	else:
		modulate=lerp(modulate,Color(1.0, 1.0, 1.0, 0.0),0.15)
func _on_update_recipe_timer_timeout() -> void:
	for i in recipe.ingredients.size():
		var new_item_display_input:RequestBubbleRecipeItem=item_display.instantiate()
		new_item_display_input.count=recipe.ingredients.values()[i]
		new_item_display_input.texture=recipe.ingredient_textures.values()[i]
		input_grid.add_child(new_item_display_input)
	var new_item_display_output:RequestBubbleRecipeItem=item_display.instantiate()
	new_item_display_output.count=1
	new_item_display_output.texture=recipe.result_texture
	output_grid.add_child(new_item_display_output)
