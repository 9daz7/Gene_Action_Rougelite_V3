extends CharacterBody3D
class_name Character3D


# --------------------------------------------------
# Health
# --------------------------------------------------

signal health_changed(current_health: float, max_health: float)
signal died

@export var max_health: float = 100.0

var current_health: float = -1.0
var is_dead: bool = false
var combat_disabled: bool = false


func heal(amount: float) -> void:

	if is_dead or amount <= 0.0:
		return

	var previous_health := current_health
	current_health = minf(current_health + amount, max_health)

	if current_health != previous_health:
		health_changed.emit(current_health, max_health)


func apply_damage(amount: float) -> float:

	if is_dead or amount <= 0.0:
		return 0.0

	var previous_health := current_health
	current_health = maxf(current_health - amount, 0.0)

	var actual_damage := previous_health - current_health

	if actual_damage > 0.0:
		health_changed.emit(current_health, max_health)

	return actual_damage
