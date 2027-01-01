extends Resource
class_name Recipe

@export var minigame:PackedScene
@export var recipe_name: String = "recipe_name"
@export var ingredients: Dictionary[String,int]
@export var ingredient_textures: Dictionary[String,Texture2D]
@export var result_texture: Texture2D
