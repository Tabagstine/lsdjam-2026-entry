@tool
extends Sprite2D

func _process(_delta: float) -> void:
	var base: RelicBase = get_parent()
	var type: String = base.relic_type
	var texture_path: String = "res://zones/monster_inside/relics/sprites/"+type+"_relic.png"
	if Engine.is_editor_hint():
		position=Vector2(0,-185)+base.relic_position_offset
	if ResourceLoader.exists(texture_path):
		texture=load(texture_path)
	else:
		texture=preload("res://zones/monster_inside/relics/sprites/error_relic.png")
