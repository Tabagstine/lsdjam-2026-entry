extends RigidBody2D
var selected: bool = false

func _ready() -> void:
	apply_force(Vector2(0,100))
func _physics_process(delta: float) -> void:
	if $GrabDetection.is_hovered() and !selected:
		modulate=lerp(modulate,Color(4.416, 4.416, 4.416, 1.0),delta*40)
	else:
		modulate=lerp(modulate,Color(1.0, 1.0, 1.0, 1.0),delta*40)
	
	if selected:
		apply_force((get_global_mouse_position()-global_position)*delta*10000,Vector2(0,0))
		linear_velocity*=0.8
	if !Input.is_action_pressed("minigame_input"):
		selected=false
func _on_grab_detection_pressed() -> void:
	selected=true
func _on_blending_detection_area_entered(area: Area2D) -> void:
	if area.name=="BlendingZone":
		queue_free()
