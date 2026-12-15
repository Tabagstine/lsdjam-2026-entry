extends Node2D
class_name HarvestedItem
@export var product: StringName
@export var randomise_flip_h: bool = true

func _ready() -> void:
	if randomise_flip_h:
		$Sprite.flip_h=randi_range(0,1)
