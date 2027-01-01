extends StaticBody2D
class_name RelicBase
@export var relic_type: String = "random"
@export var relic_position_offset:= Vector2(0,0)
@export var relic_stats: RelicStats
@onready var interactable_component: InteractableComponent = $InteractableComponent
@onready var relic: Sprite2D = $Relic

var life_tick: float = randf_range(0,1000)

func _process(delta: float) -> void:
	life_tick+=delta
	relic.position.x=relic_position_offset.x
	relic.position.y=-185+relic_position_offset.y+sin(life_tick*3)*8
	interactable_component.tick()
