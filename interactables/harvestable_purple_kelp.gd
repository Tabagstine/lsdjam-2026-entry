extends HarvestableItem
@onready var starting_harvest_number=$Items.get_child_count()
@onready var staring_kelp_size: float =starting_harvest_number*78
@onready var target_kelp_length:=staring_kelp_size

func _ready() -> void:
	$KelpFrames.scale.y*=randf_range(0.8,1.2)
func _process(delta: float) -> void:
	super(delta)
	update_kelp_length()
	$Interact.position.y=(-$KelpFrames/Frame1.size.y)-30
	if $Sprite.frame==0:
		$KelpFrames/Frame1.visible=true
		$KelpFrames/Frame2.visible=false
	else:
		$KelpFrames/Frame1.visible=false
		$KelpFrames/Frame2.visible=true
func interacted():
	target_kelp_length-=staring_kelp_size/starting_harvest_number
	super()
func update_kelp_length():
	for i in $KelpFrames.get_children():
		var current_frame: NinePatchRect = i
		current_frame.size.y=lerpf(current_frame.size.y,target_kelp_length,0.2)
