extends CanvasLayer

@onready var screen_transition: ColorRect = $Transition/ScreenTransition
@onready var time_display: Label = $PermanentDisplays/TimeDisplay

func _ready() -> void:
	$Transition/ScreenTransition.visible=true
func _process(_delta: float) -> void:
	time_display.visible=Globals.timer_active
	var seconds=fmod(Globals.time_left,60)
	var minutes=Globals.time_left/60
	var final_time := "%01d:%02d"%[minutes,seconds]
	time_display.text=final_time
	
	match Globals.screen_transition_state:
		"fade_in":
			transition_fade_color(Color(0.0, 0.0, 0.0, 1.0),0.1)
		"fade_out": 
			transition_fade_color(Color(0.0, 0.0, 0.0, 0.0),0.1)
func transition_fade_color(target_color:Color,delta):
	var color_alpha_distance=abs((screen_transition.color.a-target_color.a))
	Globals.screen_transition_state_complete=color_alpha_distance<0.05
	
	if !Globals.screen_transition_state_complete:
		screen_transition.color=screen_transition.color.lerp(target_color,delta)
	else:
		screen_transition.color=target_color
