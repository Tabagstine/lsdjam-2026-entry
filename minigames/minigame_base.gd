extends Polygon2D
class_name MinigameBase

##What happens when you run out of time.
@export var time_out_penalties: Array[String] = ["nothing"]
##How long the minigame lasts. If set to 0 the minigame doesn't have a timer.
@export var minigame_duration: float

@onready var minigame_timer: Timer = $MinigameTimer
@onready var time_progress_bar: ProgressBar = $TimeProgressBar
@onready var food_label: Label = $FoodLabel

var food_result: String

func _ready() -> void:
	if minigame_duration>0:
		minigame_timer.wait_time=minigame_duration
		minigame_timer.start()
	else:
		time_progress_bar.visible=false 
func _process(_delta: float) -> void:
	PhysicsServer2D.set_active(true)
	food_label.text=str(food_result).capitalize()
	time_progress_bar.value=minigame_timer.time_left/minigame_timer.wait_time
	if minigame_timer.time_left<=0 and minigame_duration>0:
		queue_free()
func minigame_complete(completion_quality:float=1):
	queue_free()
	for i in Globals.player.get_food_stack_array().size():
		Globals.player.stack.remove_child(Globals.player.stack.get_child(0))
	Globals.add_food_to_stack(food_result,completion_quality)
