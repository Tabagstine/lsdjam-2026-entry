extends Node
class_name HealthComponent

@export var body: Node
@export var max_health: float 

@onready var health: float =max_health

func _physics_process(delta: float) -> void:
	if health<=0: death()
	
func hurt(damage):
	health-=damage
func death():
	body.queue_free()
