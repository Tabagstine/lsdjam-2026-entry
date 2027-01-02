extends StaticBody2D
class_name RelicBase
@export_enum("random","syringe","timer") var relic_type: String = "random"
@export var relic_position_offset:= Vector2(0,0)
@export var relic_stats: RelicStats
@onready var interactable_component: InteractableComponent = $InteractableComponent
@onready var relic: Sprite2D = $Relic

var life_tick: float = randf_range(0,1000)
var possible_relics = ["syringe","timer"]

func _ready() -> void:
	if relic_type=="random":
		relic_type=possible_relics[randi_range(0,possible_relics.size()-1)]
		
	var stats_path: String = "res://zones/monster_inside/relics/stats/"+relic_type+"_relic_stats.tres"
	if ResourceLoader.exists(stats_path):
		relic_stats=load(stats_path)
	else:
		relic_stats=preload("res://zones/monster_inside/relics/stats/default_stats.tres")
func _process(delta: float) -> void:
	life_tick+=delta
	interactable_component.interaction_locked=relic==null
	interactable_component.interacted=Input.is_action_just_pressed("interact")
	interactable_component.tick()
	relic=get_node_or_null("Relic")
	if relic!=null:
		relic.position.x=relic_position_offset.x
		relic.position.y=-185+relic_position_offset.y+sin(life_tick*3)*8
func interacted():
	distribute_initial_stats()
	for i: RelicBase in get_tree().get_nodes_in_group("relic_base"):
		i.relic.queue_free()
func distribute_initial_stats():
	Globals.starting_time+=relic_stats.time_change
	Globals.player_stats["speed_multiplier"]+=relic_stats.speed_multiplier
	Globals.player_stats["speed"]+=relic_stats.speed_increase
