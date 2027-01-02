extends Node2D
class_name RelicBaseManager

func _ready() -> void:
	var erased_relics: Array
	for i: RelicBase in get_children():
		if i.relic_type=="random":
			for erase_i: String in erased_relics:
				i.possible_relics.erase(erase_i)
			var selected_relic: String =i.possible_relics[randi_range(0,i.possible_relics.size()-1)]
			erased_relics.append(selected_relic)
			i.relic_type=selected_relic
			i.update_relic()
