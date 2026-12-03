extends Character3D

@export var enemy_data: EnemyResource

const DAMAGE_NUMBER_SCENE: PackedScene = preload(
	"res://Scenes/Characters3D/DamageNumber.tscn"
)

var bleed_damage_per_tick: float = 0.0
var bleed_ticks_remaining: int = 0
var bleed_tick_timer: float = 0.0


func _ready() -> void:

	if enemy_data == null:
		push_error("Enemy data has not been assigned.")
		return

	max_health = enemy_data.base_hp
	current_health = max_health


func apply_bleed(power: int, duration: int) -> void:

	if is_dead or duration <= 0 or power <= 0:
		return

	bleed_damage_per_tick = float(power)
	bleed_ticks_remaining = duration
	bleed_tick_timer = 1.0

	print(
		"BLEED APPLIED | Enemy: ", enemy_data.enemy_name,
		" | Damage per tick: ", power,
		" | Ticks: ", duration
	)


func _process(delta: float) -> void:

	if is_dead or bleed_ticks_remaining <= 0:
		return

	bleed_tick_timer -= delta

	if bleed_tick_timer > 0.0:
		return

	bleed_tick_timer = 1.0
	bleed_ticks_remaining -= 1

	print(
		"BLEED TICK | Enemy: ", enemy_data.enemy_name,
		" | Damage: ", bleed_damage_per_tick,
		" | Ticks remaining: ", bleed_ticks_remaining
	)

	take_damage(bleed_damage_per_tick)


func take_damage(amount: float) -> void:

	if amount <= 0.0 or current_health <= 0.0 or is_dead:
		return

	var actual_damage := apply_damage(amount)

	if actual_damage <= 0.0:
		return

	show_damage_number(actual_damage)

	print(
		enemy_data.enemy_name,
		" health: ", current_health, " / ", max_health
	)

	if current_health <= 0.0:
		_die()


func show_damage_number(amount: float) -> void:

	var damage_number = DAMAGE_NUMBER_SCENE.instantiate()

	get_tree().current_scene.add_child(damage_number)

	damage_number.global_position = global_position + Vector3.UP * 1.0
	damage_number.set_damage(amount)

	print(
		"DAMAGE NUMBER CREATED: ",
		damage_number.global_position,
		" | Amount: ",
		amount
	)


func _die() -> void:

	is_dead = true
	died.emit()
	queue_free()
