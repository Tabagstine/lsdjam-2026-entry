extends TextureRect
class_name RequestBubbleRecipeItem
var count: int = 1
@export var count_label: Label

func _ready() -> void:
	count_label.visible=count>1
	count_label.text=str(count)
