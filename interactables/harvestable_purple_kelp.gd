extends HarvestableItem
@onready var staring_kelp_size: float =$KelpFrames/Frame1.size.y

func _process(delta: float) -> void:
	super(delta)
	$Interact.position.y=(-$KelpFrames/Frame1.size.y)-30
	if $Sprite.frame==0:
		$KelpFrames/Frame1.visible=true
		$KelpFrames/Frame2.visible=false
	else:
		$KelpFrames/Frame1.visible=false
		$KelpFrames/Frame2.visible=true
func interacted():
	if items.get_child_count()>0:
		for i in $KelpFrames.get_children():
			var current_frame: NinePatchRect = i
			current_frame.size.y-=staring_kelp_size/3
	super()
