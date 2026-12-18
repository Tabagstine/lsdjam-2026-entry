extends Node2D
@export var random_flip: bool = true
@export var scale_min: float = 1
@export var scale_max: float = 1
@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	give_random_scale()
	sprite.flip_h=randi_range(0,1)
func give_random_scale():
	var chosen_scale: float =randf_range(scale_min,scale_max)
	apply_scale(Vector2(chosen_scale,chosen_scale))
