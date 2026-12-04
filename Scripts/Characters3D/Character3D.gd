extends CharacterBody3D
class_name Character3D


# --------------------------------------------------
# Health
# --------------------------------------------------

signal health_changed(current_health: float, max_health: float)
signal died
signal potion_message(message: String)

@export var max_health: float = 100.0

var current_health: float = -1.0
var is_dead: bool = false
var combat_disabled: bool = false

# --------------------------------------------------
# Temporary Potion Effects
# --------------------------------------------------

var active_potion_effects: Array[Dictionary] = []

var potion_attack_bonus: float = 0.0
var potion_defense_bonus: float = 0.0
var potion_speed_bonus: float = 0.0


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


# ==================================================
# Potion Effects
# ==================================================

func _process(delta: float) -> void:

	var effects_changed := false

	for index in range(active_potion_effects.size() - 1, -1, -1):
		active_potion_effects[index]["time_left"] -= delta

		if active_potion_effects[index]["time_left"] <= 0.0:
			var expired_potion: PotionResource = (
				active_potion_effects[index]["potion"]
			)

			print(
				name,
				" POTION EXPIRED: ",
				expired_potion.potion_name
			)

			active_potion_effects.remove_at(index)
			effects_changed = true

	if effects_changed:
		_refresh_potion_bonuses()


func use_potion(potion: PotionResource) -> bool:

	if potion == null or is_dead:
		return false

  # Healing takes effect immediately.
	if potion.potion_type == PotionResource.PotionType.HEAL:

		var previous_health := current_health
		heal(float(potion.heal_amount))

		if current_health <= previous_health:
			potion_message.emit(
				potion.potion_name
				+ " was used but had no effect."
			)
			return false

		potion_message.emit(
			potion.potion_name
			+ " used on "
			+ name
			+ "."
		)

		return true

	# Do not allow the same stat potion to stack on this character.
	for effect in active_potion_effects:

		var active_potion: PotionResource = effect["potion"]

		if active_potion == potion:

			potion_message.emit(
				potion.potion_name
				+ " was used but had no effect."
			)

			return false

	# A stat potion must have an effect and a valid duration.
	if (
		potion.duration <= 0
		or (
			potion.attack_bonus == 0
			and potion.defense_bonus == 0
			and potion.speed_bonus == 0
		)
	):
		potion_message.emit(
			potion.potion_name
			+ " was used but had no effect."
		)
		return false

	active_potion_effects.append({
		"potion": potion,
		"time_left": float(potion.duration)
	})

	_refresh_potion_bonuses()

	potion_message.emit(
		potion.potion_name
		+ " used on "
		+ name
		+ "."
	)

	print(
		name,
		" POTION APPLIED: ",
		potion.potion_name,
		" | Duration: ",
		potion.duration
	)

	return true


func _refresh_potion_bonuses() -> void:

	potion_attack_bonus = 0.0
	potion_defense_bonus = 0.0
	potion_speed_bonus = 0.0

	for effect in active_potion_effects:

		var potion: PotionResource = effect["potion"]

		potion_attack_bonus += float(potion.attack_bonus)
		potion_defense_bonus += float(potion.defense_bonus)
		potion_speed_bonus += float(potion.speed_bonus)

	print(
		name,
		" POTION BONUSES | Attack: ",
		potion_attack_bonus,
		" | Defense: ",
		potion_defense_bonus,
		" | Speed: ",
		potion_speed_bonus
	)
