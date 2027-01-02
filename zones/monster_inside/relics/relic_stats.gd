extends Resource
class_name RelicStats

##The name of the relic. Used for player inventory.
@export var relic_name: StringName
##How much time will be added when entering a new zone.
@export var time_change: float
##How much is added to the player's speed multiplier.
@export var max_speed_multiplier: float
##How much is added to the player's max speed. Player's max speed starts at 400.
@export var max_speed_increase: float
##How much faster the player accelerates and decelerates. Player's base speed is 120.
@export var speed_increase: float
