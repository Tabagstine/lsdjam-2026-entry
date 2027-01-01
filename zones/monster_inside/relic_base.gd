extends StaticBody2D
@export var relic_texture: Texture2D
@export var relic_type: String = "random"
@onready var interactable_component: InteractableComponent = $InteractableComponent
@onready var relic: Sprite2D = $Relic
@onready var relic_start_position: Vector2 = relic.position

var life_tick: float = randf_range(0,1000)


func _process(delta: float) -> void:
	life_tick+=delta
	relic.position.y=relic_start_position.y+sin(life_tick*3)*8
	interactable_component.tick()
