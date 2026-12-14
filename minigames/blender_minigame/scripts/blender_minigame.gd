extends MinigameBase

func _process(delta: float) -> void:
	super(delta)
	if get_tree().get_nodes_in_group("blender_items").size()==0:
		minigame_complete(min(($MinigameTimer.time_left/minigame_duration)*1.5,1))
