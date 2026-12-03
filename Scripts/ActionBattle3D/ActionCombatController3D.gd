extends Node
class_name ActionCombatController3D


# ==================================================
# Combatants
# ==================================================

@export var player_character: CharacterBody3D
@export var deebo: CharacterBody3D


# ==================================================
# Combat Position
# ==================================================

enum CombatPosition {
	FRONT,
	BACK
}

var player_position: CombatPosition = CombatPosition.FRONT
var deebo_position: CombatPosition = CombatPosition.BACK


# ==================================================
# Combat
# ==================================================

const MOVE_HITBOX_SCENE: PackedScene = preload(
	"res://Scenes/Battle/MoveHitbox3D.tscn"
)

@export_group("Deebo Moves")
var default_move: MoveResource
var gene_move: MoveResource


func configure_build(build: AnimalBuildResource) -> void:

	if build == null:
		push_warning("ACTION COMBAT: Cannot configure moves — build is null.")
		return

	default_move = build.selected_default_move
	gene_move = null

	if build.moves.size() > 0:
		gene_move = build.moves[0]

	print("DEEBO MOVE CONFIGURATION")
	print(
		"Move 1: ",
		default_move.move_name if default_move != null else "MISSING"
	)
	print(
		"Move 3: ",
		gene_move.move_name if gene_move != null else "NONE SELECTED"
	)


@export_group("Bite")
@export var bite_lunge_distance: float = 1.2
@export var bite_lunge_duration: float = 0.12
@export var bite_return_duration: float = 0.12


@export_group("Protect")
@export var protect_duration: float = 2.0
@export var protect_cooldown: float = 5.0
@export_range(0.0, 1.0, 0.05)
var protect_damage_reduction: float = 0.6


# ==================================================
# Move Cooldowns
# ==================================================

var is_deebo_animating: bool = false

var move_cooldowns: Dictionary = {
	&"default_move": 0.0,
	&"gene_move": 0.0
}


func _process(delta: float) -> void:
	for move_name in move_cooldowns.keys():
		move_cooldowns[move_name] = maxf(
			float(move_cooldowns[move_name]) - delta,
			0.0
		)


func get_move_cooldown_remaining(move_name: StringName) -> float:
	return float(move_cooldowns.get(move_name, 0.0))


func is_move_on_cooldown(move_name: StringName) -> bool:
	return get_move_cooldown_remaining(move_name) > 0.0


func start_move_cooldown(move_name: StringName, duration: float) -> void:

	var reduction: float = 0.0

	if is_instance_valid(deebo):
		reduction = clampf(
			deebo.mutagen_cooldown_reduction,
			0.0,
			0.30
		)

	var adjusted_duration := duration * (1.0 - reduction)

	move_cooldowns[move_name] = maxf(adjusted_duration, 0.0)

	print(
		"MOVE COOLDOWN | ",
		move_name,
		" | Base: ",
		duration,
		" | Reduction: ",
		reduction * 100.0,
		"% | Final: ",
		adjusted_duration
	)


# ==================================================
# Formation
# ==================================================

@export var formation_distance: float = 2.0
@export var back_left_offset: float = 0.4

@export var formation_follow_speed: float = 8.0


# ==================================================
# Swap
# ==================================================

@export var swap_speed: float = 8.0

var is_swapping: bool = false
var deebo_swap_target: Vector3


# --------------------------------------------------
# Shared Action Lock
# --------------------------------------------------

var is_action_locked: bool = false
var current_action: StringName = &""


# ==================================================
# Move Hitboxes
# ==================================================

func _spawn_move_hitbox(
	move: MoveResource,
	hitbox_owner: Node3D,
	direction: Vector3
) -> void:

	if move == null or hitbox_owner == null:
		return

	var scene := get_tree().current_scene

	if scene == null:
		return

	var hitbox := MOVE_HITBOX_SCENE.instantiate() as MoveHitbox3D

	if hitbox == null:
		push_error("COMBAT: Failed to create MoveHitbox3D.")
		return

	scene.add_child(hitbox)

	hitbox.configure(move, hitbox_owner)

	if hitbox.collision_shape.shape == null:
		hitbox.queue_free()
		return

	# Keep the attack direction horizontal.
	var attack_direction := direction
	attack_direction.y = 0.0

	if attack_direction.length_squared() < 0.001:
		attack_direction = Vector3.FORWARD
	else:
		attack_direction = attack_direction.normalized()

	# Position the hitbox in front of the attacker.
	hitbox.global_position = (
		hitbox_owner.global_position
		+ attack_direction * (move.hitbox_offset / 100.0)
	)

	hitbox.activate()


func begin_action(action_name: StringName) -> bool:

	if is_action_locked:
		return false

	if is_swapping:
		return false

	var scene := get_tree().current_scene

	if scene == null or scene.get("run_failed") == true:
		return false

	if (
		not is_instance_valid(player_character)
		or not is_instance_valid(deebo)
	):
		return false

	if player_character.get("is_dead") == true:
		return false

	if deebo.get("is_dead") == true:
		return false

	is_action_locked = true
	current_action = action_name

	print("ACTION START: ", current_action)

	return true


func finish_action(action_name: StringName) -> void:

	if not is_action_locked or current_action != action_name:
		return

	is_action_locked = false
	current_action = &""

	print("ACTION COMPLETE")


# ==================================================
# Setup
# ==================================================

#func setup(
	#player: CharacterBody3D,
	#deebo_character: CharacterBody3D
#) -> void:
#
	#player_character = player
	#deebo = deebo_character
#
	#print("3D ACTION COMBAT CONTROLLER READY")


func reset_formation() -> void:

	if not is_instance_valid(player_character):
		return

	if not is_instance_valid(deebo):
		return

	# Reset combat positioning for the new room.
	player_position = CombatPosition.FRONT
	deebo_position = CombatPosition.BACK

	is_swapping = false
	is_action_locked = false
	current_action = &""
	is_deebo_animating = false

	# Place Deebo behind the Player using the current formation rules.
	deebo.global_position = _get_formation_position()

	print("FORMATION RESET")
	print("Player: ", player_character.global_position)
	print("Deebo: ", deebo.global_position)


# ==================================================
# Physics
# ==================================================

func _physics_process(delta: float) -> void:

	if player_character == null or deebo == null:
		return

	if is_swapping:
		_update_swap(delta)
		return

	_update_formation(delta)


# ==================================================
# Input
# ==================================================

func _unhandled_input(event: InputEvent) -> void:

	var scene := get_tree().current_scene
	if scene == null or scene.get("run_failed") == true:
		return

	if not event is InputEventKey:
		return

	if not event.pressed:
		return

	if event.echo:
		return

	if event.keycode == KEY_B:
		_start_swap()

	if event.is_action_pressed("select_move_1"):
		_try_deebo_move(&"default_move")
	#elif event.is_action_pressed("select_move_2"):
		#_try_deebo_move(&"protect")
	elif event.is_action_pressed("select_move_3"):
		_try_deebo_move(&"gene_move")


func _try_deebo_move(action_name: StringName) -> void:

	# Each move has its own independent cooldown.
	if is_move_on_cooldown(action_name):
		return

	# Prevent Deebo moves from overlapping.
	if is_deebo_animating:
		return

	# Prevent Deebo from starting a move during player melee.
	if is_instance_valid(player_character):
		if player_character.get("is_melee_attacking") == true:
			return

	match action_name:

		&"default_move":
			if default_move == null:
				push_error("Default Deebo move is not assigned.")
				return

			is_deebo_animating = true

			match default_move.effect_type:
				MoveResource.MoveEffectType.DAMAGE:
					_perform_bite()

				MoveResource.MoveEffectType.PROTECT:
					_perform_protect()

				_:
					push_warning(
						"Unsupported default move: "
						+ default_move.move_name
					)
					_finish_deebo_move()

		&"gene_move":
			if gene_move == null:
				push_error("Gene move resource is not assigned.")
				return

			is_deebo_animating = true
			_perform_gene_move()


func _perform_bite() -> void:

	if not is_instance_valid(deebo) or default_move == null:
		_finish_deebo_move()
		return

	# Start Bite's cooldown independently from its animation.
	start_move_cooldown(&"default_move", default_move.cooldown)

	# Bring Deebo to the front before attacking.
	if deebo_position == CombatPosition.BACK:
		var direction := _get_player_direction()
		var target_position := (
			player_character.global_position
			+ direction * formation_distance
		)

		target_position.y = deebo.global_position.y

		deebo_swap_target = target_position
		is_swapping = true

		while is_swapping:
			await get_tree().process_frame

		if not is_instance_valid(player_character) \
		or not is_instance_valid(deebo):
			_finish_deebo_move()
			return

		if deebo.get("is_dead") == true:
			_finish_deebo_move()
			return

	var player_position_3d: Vector3 = player_character.global_position
	var bite_start_position: Vector3 = deebo.global_position

	# Aim toward the player's current aim direction.
	var aim_direction: Vector3 = player_character.get_mouse_aim_direction()

	# Fall back to forward if the aim direction is invalid.
	aim_direction.y = 0.0
	if aim_direction.length_squared() < 0.001:
		aim_direction = Vector3.FORWARD
	else:
		aim_direction = aim_direction.normalized()

	# Lunge forward.
	var lunge_target: Vector3 = (
		bite_start_position + aim_direction * bite_lunge_distance
	)

	var lunge_tween: Tween = create_tween()
	lunge_tween.tween_property(
		deebo,
		"global_position",
		lunge_target,
		bite_lunge_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	await lunge_tween.finished

	if not is_instance_valid(player_character) \
	or not is_instance_valid(deebo):
		_finish_deebo_move()
		return

	if deebo.get("is_dead") == true:
		_finish_deebo_move()
		return

	# Find the closest enemy in front of Deebo.
	var closest_enemy: CharacterBody3D = null
	var closest_distance: float = INF

	for enemy_node in get_tree().get_nodes_in_group("enemies_3d"):
		if not is_instance_valid(enemy_node):
			continue

		var enemy: Node = enemy_node.get_parent()
		if not is_instance_valid(enemy):
			continue

		if not enemy is CharacterBody3D:
			continue

		if not enemy.has_method("take_damage"):
			continue

		var enemy_body: CharacterBody3D = enemy as CharacterBody3D
		var to_enemy: Vector3 = (
			enemy_body.global_position - deebo.global_position
		)
		var distance: float = to_enemy.length()

		if distance > deebo.attack_range:
			continue

		if distance > 0.001:
			var direction_to_enemy: Vector3 = to_enemy.normalized()
			if aim_direction.dot(direction_to_enemy) < 0.5:
				continue

		if distance < closest_distance:
			closest_distance = distance
			closest_enemy = enemy_body

	# Apply Bite damage if an enemy was found.
	if is_instance_valid(closest_enemy):
		var damage: float = float(
			deebo.call(
				"get_modified_attack_damage",
				default_move.power
			)
		)
		closest_enemy.take_damage(damage)

		print(
				"DEEBO BITE: ",
				damage,
				" damage."
		)

	# Return Deebo to the starting position.
	if is_instance_valid(deebo):
		var return_tween: Tween = create_tween()
		return_tween.tween_property(
			deebo,
			"global_position",
			bite_start_position,
			bite_return_duration
		).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

		await return_tween.finished

	# Brief recovery is part of the animation lock, not the cooldown.
	await get_tree().create_timer(
		default_move.hitbox_duration + default_move.action_recovery_duration
	).timeout

	_finish_deebo_move()


func _perform_protect() -> void:

	if not is_instance_valid(player_character) \
	or not is_instance_valid(deebo):
		_finish_deebo_move()
		return

	if default_move == null:
		_finish_deebo_move()
		return


	var cooldown := maxf(
		5.0,
		maxf(protect_cooldown, default_move.cooldown)
	)

	start_move_cooldown(&"default_move", cooldown)

	# Protect Deebo unconditionally.
	deebo.set("protect_timer", protect_duration)
	deebo.set("protect_reduction", protect_damage_reduction)

	# Player damage reduction still requires Deebo to screen the attacker.
	player_character.set("protect_timer", protect_duration)
	player_character.set("protect_reduction", protect_damage_reduction)

	print("PROTECT ACTIVATED")
	print("Duration: ", protect_duration)
	print("Damage reduction: ", protect_damage_reduction * 100.0, "%")

	_finish_deebo_move()


func _perform_gene_move() -> void:

	var move: MoveResource = gene_move

	if move == null:
		_finish_deebo_move()
		return

	# Start the Gene Move cooldown independently.
	start_move_cooldown(&"gene_move", move.cooldown)

	if not is_instance_valid(deebo):
		_finish_deebo_move()
		return

	var start_position: Vector3 = deebo.global_position
	var aim_direction: Vector3 = player_character.get_mouse_aim_direction()

	aim_direction.y = 0.0
	if aim_direction.length_squared() < 0.001:
		aim_direction = Vector3.FORWARD
	else:
		aim_direction = aim_direction.normalized()

	# Perform the lunge.
	var lunge_distance: float = move.action_lunge_distance / 100.0
	var target_position: Vector3 = (
		start_position + aim_direction * lunge_distance
	)

	var lunge_tween: Tween = create_tween()
	lunge_tween.tween_property(
		deebo,
		"global_position",
		target_position,
		bite_lunge_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	await lunge_tween.finished

	if not is_instance_valid(deebo):
		_finish_deebo_move()
		return

	# Spawn the configured move hitbox.
	_spawn_move_hitbox(
		move,
		deebo,
		aim_direction
	)

	# Return Deebo to his starting position.
	if is_instance_valid(deebo):
		var return_tween: Tween = create_tween()
		return_tween.tween_property(
			deebo,
			"global_position",
			start_position,
			bite_return_duration
		).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

		await return_tween.finished

	# Recovery blocks other Deebo moves, not player movement.
	await get_tree().create_timer(
		move.action_recovery_duration
	).timeout

	_finish_deebo_move()


func _finish_deebo_move() -> void:

	is_deebo_animating = false


# ==================================================
# Formation
# ==================================================

func _update_formation(delta: float) -> void:

	var target_position := _get_formation_position()

	deebo.global_position = deebo.global_position.lerp(
		target_position,
		min(formation_follow_speed * delta, 1.0)
	)

	#print(
		#"Player: ", player_character.global_position,
		#" | Deebo: ", deebo.global_position,
		#" | Position: ", CombatPosition.keys()[deebo_position]
	#)


func _get_formation_position() -> Vector3:

	var direction := _get_player_direction()
	var target_position := player_character.global_position

	# Player's left relative to their current facing direction.
	var left := Vector3(
		direction.z,
		0.0,
		-direction.x
	)

	if deebo_position == CombatPosition.FRONT:

		# Directly in front of the player.
		target_position += direction * formation_distance

	else:

		# Behind the player.
		target_position -= direction * formation_distance

		# Slightly to the player's left.
		target_position += left * back_left_offset

	target_position.y = deebo.global_position.y

	return target_position


# ==================================================
# Player Direction
# ==================================================

func _get_player_direction() -> Vector3:

	if player_character.has_method("get_facing_direction"):
		return player_character.get_facing_direction()

	return Vector3.FORWARD


# ==================================================
# Start Swap
# ==================================================

func _start_swap() -> void:

	if not begin_action(&"swap"):
		return

	var direction := _get_player_direction()
	var target_position := player_character.global_position

	# Player's left relative to their current facing direction.
	var left := Vector3(
		direction.z,
		0.0,
		-direction.x
	)

	if deebo_position == CombatPosition.FRONT:

		# FRONT → BACK
		target_position -= direction * formation_distance
		target_position += left * back_left_offset

	else:

		# BACK → FRONT
		target_position += direction * formation_distance

	target_position.y = deebo.global_position.y

	deebo_swap_target = target_position
	is_swapping = true

	print("3D COMBAT SWAP START")


func start_slam_swap() -> void:

	if is_swapping:
		return

	var direction := _get_player_direction()
	var target_position := player_character.global_position
	var left := Vector3(direction.z, 0.0, -direction.x)

	# Deebo is currently in FRONT, so move him behind the player.
	target_position -= direction * formation_distance
	target_position += left * back_left_offset
	target_position.y = deebo.global_position.y

	deebo_swap_target = target_position
	is_swapping = true


func _try_deebo_attack() -> void:

	if is_swapping:
		return

	if deebo.is_dead or not deebo.can_attack:
		return

	var scene := get_tree().current_scene

	if scene == null or scene.get("run_failed") == true:
		return

	var aim_direction: Vector3 = player_character.get_mouse_aim_direction()

	var closest_enemy: CharacterBody3D = null
	var closest_distance := INF

	for enemy_node in get_tree().get_nodes_in_group("enemies_3d"):
		var enemy_controller := enemy_node as Node

		if enemy_controller == null:
			continue

		var enemy_body := enemy_controller.get_parent() as CharacterBody3D

		if enemy_body == null or not enemy_body.has_method("take_damage"):
			continue

		var offset: Vector3 = enemy_body.global_position - deebo.global_position
		offset.y = 0.0

		var distance := offset.length()

		if distance > deebo.attack_range or distance <= 0.001:
			continue

		if aim_direction.dot(offset.normalized()) < 0.5:
			continue

		if distance < closest_distance:
			closest_distance = distance
			closest_enemy = enemy_body

	if closest_enemy == null:
		print("DEEBO ATTACK: No enemy in range and aim direction.")
		return

	deebo.can_attack = false

	var damage: float = float(
		deebo.call(
			"get_modified_attack_damage",
			deebo.attack_damage
		)
	)
	closest_enemy.take_damage(damage)

	print("DEEBO BASIC ATTACK: ", damage, " damage.")

	_reset_deebo_attack_cooldown()


func _reset_deebo_attack_cooldown() -> void:

	await get_tree().create_timer(deebo.attack_cooldown).timeout

	if is_instance_valid(deebo) and not deebo.is_dead:
		deebo.can_attack = true


# ==================================================
# Update Swap
# ==================================================

func _update_swap(delta: float) -> void:

	var scene := get_tree().current_scene
	if scene == null or scene.get("run_failed") == true:
		is_swapping = false
		return

	var direction := (
		deebo_swap_target
		- deebo.global_position
	)

	direction.y = 0.0

	var distance := direction.length()

	if distance <= 0.05:

		deebo.global_position = deebo_swap_target

		_finish_swap()

		return

	deebo.global_position += (
		direction.normalized()
		* swap_speed
		* delta
	)


# ==================================================
# Finish Swap
# ==================================================

func _finish_swap() -> void:

	deebo.global_position = deebo_swap_target

	var old_player_position := player_position

	player_position = deebo_position
	deebo_position = old_player_position

	is_swapping = false

	print("3D COMBAT SWAP COMPLETE")

	print(
		"Player position: ",
		CombatPosition.keys()[player_position]
	)

	print(
		"Deebo position: ",
		CombatPosition.keys()[deebo_position]
	)

	if current_action == &"swap":
		finish_action(&"swap")
