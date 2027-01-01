extends Resource
class_name RelicStats

##The name of the relic. Used for player inventory.
@export var relic_name: StringName
##How much time will be added when entering a new zone.
@export var time_change: float
##How much is added to the player's speed multiplier.
@export var speed_multiplier: float
##How much is added to the player's base speed. Player's speed starts at 3000.
@export var speed_increase: float
