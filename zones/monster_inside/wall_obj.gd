extends AnimatedSprite2D
@export var object_name: StringName
@onready var animation_tick: float = randf_range(80,300)
func _ready() -> void:
	if object_name!="blinking_eye":
		play("default")
func _process(delta: float) -> void:
	if object_name=="blinking_eye":
		animation_tick-=delta*60
		if animation_tick<=0:
			animation_tick=randf_range(80,300)
			play("default")
