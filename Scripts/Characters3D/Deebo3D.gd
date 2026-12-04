extends Character3D

@export var target: CharacterBody3D
@export var follow_distance: float = 1.5
@export var move_speed: float = 4.0


# --------------------------------------------------
# Health
# --------------------------------------------------

#signal health_changed(current_health: float, max_health: float)
#signal died
#
#@export var max_health: float = 100.0
#
#var current_health: float = -1.0
#var is_dead: bool = false
#var combat_disabled: bool = false

var protect_timer: float = 0.0
var protect_reduction: float = 0.6


# --------------------------------------------------
# Basic Attack
# --------------------------------------------------

@export var attack_damage: float = 10.0
@export var attack_range: float = 2.0
@export var attack_cooldown: float = 0.8

var can_attack: bool = true

# --------------------------------------------------
# Build Stats
# --------------------------------------------------

var base_build_attack: float = 8.0
var build_attack: float = 8.0
var build_defense: float = 0.0
var base_build_hp: float = 100.0
var mutagen_hp_bonus: float = 0.0
var combat_speed: float = 10.0
var mutagen_attack_bonus: float = 0.0
var mutagen_defense_bonus: float = 0.0
var mutagen_speed_bonus: float = 0.0
var mutagen_manager: RunMutagenManager = null
var mutagen_cooldown_reduction: float = 0.0
var mutagen_crit_bonus: float = 0.0
var mutagen_evasion_bonus: float = 0.0

var duo_attack_bonus: float = 0.0
var duo_defense_bonus: float = 0.0
var duo_hp_bonus: float = 0.0
var duo_speed_bonus: float = 0.0
var duo_crit_bonus: float = 0.0
var duo_evasion_bonus: float = 0.0

const DEFENSE_SCALING: float = 100.0


func configure_build(build: AnimalBuildResource) -> void:

		if build == null:
				push_warning("DEEBO: Cannot configure with a null build.")
				return

		build.calculate_stats()

		base_build_hp = float(build.final_hp)

		max_health = base_build_hp + mutagen_hp_bonus
		current_health = max_health

		base_build_attack = float(build.animal.base_attack)
		build_attack = float(build.final_attack)
		build_defense = float(build.final_defense)
		combat_speed = float(build.final_speed)

		health_changed.emit(current_health, max_health)

		print(
				"DEEBO BUILD CONFIGURED | HP: ",
				max_health,
				" | Attack: ",
				build_attack,
				" | Defense: ",
				build_defense,
				" | Combat Speed: ",
				combat_speed
		)


func configure_mutagens(mutagen_manager: RunMutagenManager) -> void:

	mutagen_attack_bonus = 0.0
	mutagen_defense_bonus = 0.0
	mutagen_hp_bonus = 0.0
	mutagen_speed_bonus = 0.0
	mutagen_cooldown_reduction = 0.0
	mutagen_crit_bonus = 0.0
	mutagen_evasion_bonus = 0.0

	duo_attack_bonus = 0.0
	duo_defense_bonus = 0.0
	duo_hp_bonus = 0.0
	duo_speed_bonus = 0.0
	duo_crit_bonus = 0.0
	duo_evasion_bonus = 0.0

	if mutagen_manager == null:
		push_warning("DEEBO: Cannot configure mutagens — manager is null.")
		return

	for mutagen in mutagen_manager.get_equipped_mutagens():
		if mutagen == null:
			continue

		mutagen_attack_bonus += float(mutagen.attack_bonus)
		mutagen_defense_bonus += float(mutagen.defense_bonus)
		mutagen_hp_bonus += float(mutagen.hp_bonus)
		mutagen_speed_bonus += float(mutagen.speed_bonus)
		mutagen_cooldown_reduction += float(mutagen.cooldown_reduction)
		mutagen_crit_bonus += float(mutagen.crit_bonus)
		mutagen_evasion_bonus += float(mutagen.evasion_bonus)

		# Apply duo bonuses only when requirements are met.
		if mutagen_manager.has_duo_partner(mutagen):

			duo_attack_bonus += float(mutagen.duo_attack_bonus)
			duo_defense_bonus += float(mutagen.duo_defense_bonus)
			duo_hp_bonus += float(mutagen.duo_hp_bonus)
			duo_speed_bonus += float(mutagen.duo_speed_bonus)
			duo_crit_bonus += float(mutagen.duo_crit_bonus)
			duo_evasion_bonus += float(mutagen.duo_evasion_bonus)

		mutagen_attack_bonus += duo_attack_bonus
		mutagen_defense_bonus += duo_defense_bonus
		mutagen_hp_bonus += duo_hp_bonus
		mutagen_speed_bonus += duo_speed_bonus
		mutagen_crit_bonus += duo_crit_bonus
		mutagen_evasion_bonus += duo_evasion_bonus

	_refresh_max_health_from_mutagens()

	print(
		"DEEBO MUTAGENS CONFIGURED | Attack Bonus: ",
		mutagen_attack_bonus,
		" | Defense Bonus: ",
		mutagen_defense_bonus,
		" | HP Bonus: ",
		mutagen_hp_bonus,
		" | Speed Bonus: ",
		mutagen_speed_bonus,
		" | Cooldown Reduction: ",
		mutagen_cooldown_reduction * 100.0,
		"%",
		" | Crit Bonus: ",
		mutagen_crit_bonus,
		"%",
		" | Evasion Bonus: ",
		mutagen_evasion_bonus,
		"%"
	)


#func get_speed_adjusted_cooldown(base_duration: float) -> float:
#
	#var effective_speed := combat_speed + mutagen_speed_bonus
#
	#var cooldown_reduction := clampf(
		#effective_speed * 0.01,
		#0.0,
		#0.30
	#)
#
	#return base_duration * (1.0 - cooldown_reduction)


func _refresh_max_health_from_mutagens() -> void:

		# Preserve the amount of health currently missing.
		var missing_health := 0.0

		if current_health >= 0.0:
				missing_health = maxf(0.0, max_health - current_health)

		max_health = base_build_hp + mutagen_hp_bonus

		if current_health < 0.0:
				current_health = max_health
		else:
				current_health = maxf(
						0.0,
						max_health - missing_health
				)

		health_changed.emit(current_health, max_health)

		print(
				"DEEBO HP UPDATED | Base: ", base_build_hp,
				" | Mutagen Bonus: ", mutagen_hp_bonus,
				" | Maximum HP: ", max_health,
				" | Current HP: ", current_health
		)


func configure_mutagen_manager(manager: RunMutagenManager) -> void:

		# Disconnect from any previous manager.
		if mutagen_manager != null:
				var callback := Callable(self, "_on_mutagens_changed")

				if mutagen_manager.mutagens_changed.is_connected(callback):
						mutagen_manager.mutagens_changed.disconnect(callback)

		mutagen_manager = manager

		if mutagen_manager == null:
			mutagen_attack_bonus = 0.0
			mutagen_defense_bonus = 0.0
			mutagen_hp_bonus = 0.0
			mutagen_speed_bonus = 0.0
			mutagen_cooldown_reduction = 0.0
			mutagen_crit_bonus = 0.0
			mutagen_evasion_bonus = 0.0
			_refresh_max_health_from_mutagens()
			push_warning("DEEBO: Mutagen manager is null.")
			return

		# Listen for rewards, replacements, and lab loadout changes.
		var callback := Callable(self, "_on_mutagens_changed")

		if not mutagen_manager.mutagens_changed.is_connected(callback):
				mutagen_manager.mutagens_changed.connect(callback)

		# Apply the current equipped mutagens immediately.
		configure_mutagens(mutagen_manager)


func _on_mutagens_changed() -> void:

		configure_mutagens(mutagen_manager)


func get_modified_attack_damage(base_damage: float) -> float:

	var attack_bonus: float = build_attack - base_build_attack

	var final_damage: float = maxf(
			0.0,
			base_damage + attack_bonus + mutagen_attack_bonus
	)

	var critical_chance := clampf(
			mutagen_crit_bonus,
			0.0,
			50.0
	)

	var is_critical := randf() * 100.0 < critical_chance

	if is_critical:
			final_damage *= 1.5

	print(
		"DEEBO DAMAGE CALC | Base: ",
		base_damage,
		" | Build Bonus: ",
		attack_bonus,
		" | Mutagen Attack: ",
		mutagen_attack_bonus,
		" | Crit Chance: ",
		critical_chance,
		"% | Critical: ",
		is_critical,
		" | Final: ",
		final_damage
	)

	return final_damage


func _ready() -> void:

	if current_health < 0.0:
		current_health = max_health

	health_changed.emit(current_health, max_health)


func _physics_process(delta: float) -> void:

	if protect_timer > 0.0:
		protect_timer = maxf(protect_timer - delta, 0.0)

	if is_dead:
		velocity = Vector3.ZERO

#func _physics_process(_delta: float) -> void:
#
	#if is_dead:
		#velocity = Vector3.ZERO
		#move_and_slide()
		#return
#
	#if target == null:
		#return
#
	#var offset := target.global_position - global_position
	#offset.y = 0.0
#
	#var distance := offset.length()
#
	#if distance > follow_distance:
		#var direction := offset.normalized()
#
		#velocity.x = direction.x * move_speed
		#velocity.z = direction.z * move_speed
	#else:
		#velocity.x = 0.0
		#velocity.z = 0.0
#
	#move_and_slide()

#
#func heal(amount: float) -> void:
#
	#if is_dead or amount <= 0.0:
		#return
#
	#var previous_health := current_health
	#current_health = minf(current_health + amount, max_health)
#
	#if current_health != previous_health:
		#health_changed.emit(current_health, max_health)
		#print("DEEBO HEALED: ", current_health, "/", max_health)


func take_damage(amount: float, attacker: Node3D = null) -> void:

	if combat_disabled or is_dead or amount <= 0.0:
		return

	# Roll Deebo's equipped mutagen evasion chance.
	var evasion_chance := clampf(
		mutagen_evasion_bonus,
		0.0,
		50.0
	)

	var did_evade := randf() * 100.0 < evasion_chance

	if did_evade:
		print(
			"DEEBO EVADED HIT | Chance: ",
			evasion_chance,
			"% | Incoming Damage: ",
			amount
		)
		return

	# Combine permanent build defense and equipped mutagen defense.
	var total_defense := maxf(
		0.0,
		build_defense + mutagen_defense_bonus
	)

	# Convert defense into percentage-based damage mitigation.
	var defense_multiplier := DEFENSE_SCALING / (
		DEFENSE_SCALING + total_defense
	)

	var final_damage := amount * defense_multiplier

	# Check whether Deebo was protecting when hit.
	var was_protecting := protect_timer > 0.0

	# Protect remains a separate multiplicative reduction.
	if was_protecting:
		final_damage *= (1.0 - protect_reduction)

	var actual_damage := apply_damage(final_damage)

	# Trigger equipped defensive mutagen effects.
	if was_protecting and actual_damage > 0.0:
		_trigger_protect_mutagen_effects(attacker)

	print(
		"DEEBO DAMAGE TAKEN | Incoming: ", amount,
		" | Defense: ", total_defense,
		" | Defense Reduction: ",
		(1.0 - defense_multiplier) * 100.0, "%",
		" | Final Damage: ", actual_damage,
		" | Health: ", current_health, "/", max_health
	)

	if current_health <= 0.0:
		_die()


func _trigger_protect_mutagen_effects(attacker: Node3D) -> void:

	if not is_instance_valid(attacker):
		return

	if mutagen_manager == null:
		return

	if not attacker.has_method("apply_bleed"):
		return

	for mutagen in mutagen_manager.get_equipped_mutagens():

		if mutagen == null:
			continue

		if not mutagen.triggers_on_physical_hit_while_protected:
			continue

		for effect in mutagen.added_effects:

			if effect == null:
				continue

			if effect.type != StatusEffect.Type.BLEED:
				continue

			attacker.apply_bleed(
				effect.power,
				effect.duration
			)


func _die() -> void:

	if is_dead:
		return

	is_dead = true
	velocity = Vector3.ZERO
	died.emit()

	print("Deebo has been defeated.")
