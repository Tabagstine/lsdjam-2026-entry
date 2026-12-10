extends RigidBody2D
var selected: bool = false


func _ready() -> void:
	apply_force(Vector2(0,100))	
func _physics_process(delta: float) -> void:
	$Label.text=str(selected)
	if selected and Input.is_action_pressed("minigame_input"):
		apply_force((position-get_viewport().get_mouse_position())*delta*600)
	if !Input.is_action_pressed("minigame_input"):
		selected=false
func _on_grab_detection_pressed() -> void:
	selected=true
