extends RigidBody2D
var selected: bool = false

func _ready() -> void:
	apply_force(Vector2(0,100))
func _physics_process(delta: float) -> void:
	$Label.text=str(selected)
	if selected:
		apply_force((get_global_mouse_position()-global_position)*delta*10000,Vector2(0,0))
		linear_velocity*=0.8
	if !Input.is_action_pressed("minigame_input"):
		selected=false
func _on_grab_detection_pressed() -> void:
	selected=true
