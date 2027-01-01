extends CanvasLayer
class_name ActionBattleUI


signal event_potion_dropped(potion: PotionResource)


# ==================================================
# References
# ==================================================

var player: CharacterBody3D
var deebo: CharacterBody3D

var combat_controller: ActionCombatController3D


# ==================================================
# UI
# ==================================================

@onready var deebo_hp: ProgressBar = $UI/DeeboHP
@onready var player_hp: ProgressBar = $UI/PlayerHP

@onready var move_1_name: Label = $UI/Move1/MarginContainer/VBoxContainer/Name
@onready var move_2_name: Label = $UI/Move2/MarginContainer/VBoxContainer/Name
@onready var move_3_name: Label = $UI/Move3/MarginContainer/VBoxContainer/Name

@onready var move_1_cooldown: Label = $UI/Move1/MarginContainer/VBoxContainer/Cooldown
@onready var move_2_cooldown: Label = $UI/Move2/MarginContainer/VBoxContainer/Cooldown
@onready var move_3_cooldown: Label = $UI/Move3/MarginContainer/VBoxContainer/Cooldown

@onready var inventory_button: Button = $UI/InventoryButton

var run_manager: RunManager

var inventory_panel: PanelContainer
var potion_list: VBoxContainer
var target_container: HBoxContainer
var inventory_status_label: Label

var selected_potion_slot: int = -1
var event_potion_drop_mode: bool = false


# ==================================================
# Setup
# ==================================================

func setup(
	player_ref: CharacterBody3D,
	deebo_ref: CharacterBody3D,
	controller_ref: ActionCombatController3D = null
) -> void:

	player = player_ref
	deebo = deebo_ref
	combat_controller = controller_ref

	if player == null:
		push_error("ActionBattleUI: Player reference is missing.")
		return

	if deebo == null:
		push_error("ActionBattleUI: Deebo reference is missing.")
		return

	# Player health
	if player.has_signal("health_changed"):
		if not player.health_changed.is_connected(_on_player_health_changed):
			player.health_changed.connect(_on_player_health_changed)

	# Deebo health
	if deebo.has_signal("health_changed"):
		if not deebo.health_changed.is_connected(_on_deebo_health_changed):
			deebo.health_changed.connect(_on_deebo_health_changed)

	# Player potion messages
	var player_character := player as Character3D

	if player_character != null:
		if not player_character.potion_message.is_connected(_on_potion_message):
			player_character.potion_message.connect(_on_potion_message)

	# Deebo potion messages
	var deebo_character := deebo as Character3D

	if deebo_character != null:
		if not deebo_character.potion_message.is_connected(_on_potion_message):
			deebo_character.potion_message.connect(_on_potion_message)

	_refresh_health_bars()
	call_deferred("_refresh_health_bars")

	print(
		"ACTION UI SETUP | Player: ",
		player.current_health, "/", player.max_health,
		" | Player bar: ", player_hp.value,
		" | Deebo: ", deebo.current_health, "/", deebo.max_health,
		" | Deebo bar: ", deebo_hp.value
	)

	print(
		"HEALTH BARS INITIALIZED | ",
		"Player: ", player_hp.value,
		"/", player_hp.max_value,
		" | Deebo: ", deebo_hp.value,
		"/", deebo_hp.max_value
	)


# ==================================================
# Health Connections
# ==================================================

func _ready() -> void:

	print("ACTION UI READY | Path: ", get_path())

	run_manager = get_node_or_null(
		"/root/Main/Managers/RunManager"
	) as RunManager

	if run_manager == null:
		push_error(
			"ActionBattleUI: RunManager not found."
		)
		return

	inventory_button.pressed.connect(
		_toggle_inventory
	)

	_build_inventory_panel()


func update_move_names() -> void:

	if not is_instance_valid(combat_controller):
		push_warning(
			"ActionBattleUI: Cannot update move names "
			+ "without a combat controller."
		)
		return

	var moves: Array[MoveResource] = [
		combat_controller.default_move,
		null,
		combat_controller.gene_move
	]

	var name_labels: Array[Label] = [
		move_1_name,
		move_2_name,
		move_3_name
	]

	for index in range(name_labels.size()):
		var move: MoveResource = moves[index]

		if move == null:
			name_labels[index].text = ""
			name_labels[index].visible = false
		else:
			name_labels[index].text = move.move_name
			name_labels[index].visible = true


func _process(_delta: float) -> void:

	if combat_controller == null:
		return

	_update_cooldown_label(move_1_cooldown, &"default_move")
	_update_cooldown_label(move_3_cooldown, &"gene_move")


func _update_cooldown_label(
	label: Label,
	move_name: StringName
) -> void:

	var remaining := combat_controller.get_move_cooldown_remaining(
		move_name
	)

	label.visible = remaining > 0.0
	label.text = "%.1f" % remaining if remaining > 0.0 else ""


# ==================================================
# Health Updates
# ==================================================

func _refresh_health_bars() -> void:

	if not is_instance_valid(player) or not is_instance_valid(deebo):
		return

	player_hp.min_value = 0.0
	player_hp.max_value = player.max_health
	player_hp.value = player.current_health

	deebo_hp.min_value = 0.0
	deebo_hp.max_value = deebo.max_health
	deebo_hp.value = deebo.current_health

	print(
		"HEALTH BAR REFRESH | Player: ",
		player_hp.value, "/", player_hp.max_value,
		" | Deebo: ", deebo_hp.value, "/", deebo_hp.max_value
	)


func _on_player_health_changed(
	current_health: float,
	maximum_health: float
) -> void:

	print("PLAYER BAR UPDATE: ", current_health, "/", maximum_health)

	player_hp.max_value = maximum_health
	player_hp.value = current_health


func _on_deebo_health_changed(
	current_health: float,
	maximum_health: float
) -> void:

	print("DEEBO BAR UPDATE: ", current_health, "/", maximum_health)

	deebo_hp.max_value = maximum_health
	deebo_hp.value = current_health


func _on_potion_message(message: String) -> void:

	inventory_status_label.text = message


# ==================================================
# Combat Inventory
# ==================================================

func _build_inventory_panel() -> void:

	inventory_panel = PanelContainer.new()

	inventory_panel.position = Vector2(500, 580)
	inventory_panel.custom_minimum_size = Vector2(420, 380)
	inventory_panel.size = Vector2(420, 380)

	$UI.add_child(inventory_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	inventory_panel.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)

	margin.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)

	var title := Label.new()
	title.text = "Combat Inventory"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_button := Button.new()
	close_button.text = "X"
	close_button.pressed.connect(
		func():
			inventory_panel.hide()
	)
	header.add_child(close_button)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 180)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	layout.add_child(scroll)

	potion_list = VBoxContainer.new()
	potion_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	scroll.add_child(potion_list)

	target_container = HBoxContainer.new()
	layout.add_child(target_container)

	inventory_status_label = Label.new()
	inventory_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(inventory_status_label)

	inventory_panel.hide()


func _toggle_inventory() -> void:

	if inventory_panel.visible:
		inventory_panel.hide()
		target_container.hide()
		selected_potion_slot = -1
		return

	selected_potion_slot = -1
	target_container.hide()
	inventory_status_label.text = ""

	_refresh_inventory()

	inventory_panel.show()


func _refresh_inventory() -> void:

	if run_manager == null:
		return

	for child in potion_list.get_children():
		child.queue_free()

	var potions := run_manager.get_run_potions()

	for index in range(potions.size()):

		var potion: PotionResource = potions[index]

		if potion == null:
			continue

		var potion_button := Button.new()

		potion_button.text = (
			"Slot "
			+ str(index + 1)
			+ " - "
			+ potion.potion_name
			+ "\n"
			+ potion.description
		)

		potion_button.custom_minimum_size = Vector2(0, 65)
		potion_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		potion_button.pressed.connect(
			_select_potion.bind(index)
		)

		potion_list.add_child(potion_button)

	if potion_list.get_child_count() == 0:

		var empty_label := Label.new()
		empty_label.text = "No potions in your inventory."
		potion_list.add_child(empty_label)


# ==================================================
# Event Reward Potion Drop Mode
# ==================================================

func begin_event_potion_drop() -> void:

	event_potion_drop_mode = true

	selected_potion_slot = -1
	target_container.hide()

	inventory_status_label.text = (
		"Your run pocket is full. "
		+ "Select a potion to drop for the event reward."
	)


func cancel_event_potion_drop() -> void:

	event_potion_drop_mode = false
	selected_potion_slot = -1
	target_container.hide()

	inventory_status_label.text = ""


func _show_drop_confirmation() -> void:

	for child in target_container.get_children():
		child.queue_free()

	target_container.show()

	var prompt := Label.new()
	prompt.text = "Drop this potion?"
	target_container.add_child(prompt)

	var drop_button := Button.new()
	drop_button.text = "Drop Potion"
	drop_button.pressed.connect(
			_confirm_event_potion_drop
	)
	target_container.add_child(drop_button)

	var cancel_button := Button.new()
	cancel_button.text = "Back"
	cancel_button.pressed.connect(
			_cancel_drop_selection
	)
	target_container.add_child(cancel_button)


func _cancel_drop_selection() -> void:

	selected_potion_slot = -1
	target_container.hide()

	inventory_status_label.text = (
		"Select a potion to drop for the event reward."
	)


func _confirm_event_potion_drop() -> void:

	if not event_potion_drop_mode:
		return

	if selected_potion_slot < 0:
		return

	var potion := run_manager.remove_potion_from_run(
		selected_potion_slot
	)

	if potion == null:
		inventory_status_label.text = (
			"Potion is no longer available."
		)
		selected_potion_slot = -1
		target_container.hide()
		_refresh_inventory()
		return

	event_potion_drop_mode = false
	selected_potion_slot = -1
	target_container.hide()

	_refresh_inventory()

	inventory_status_label.text = (
		"Dropped "
		+ potion.potion_name
		+ ". Event reward received."
	)

	event_potion_dropped.emit(potion)


#func _select_potion(slot_index: int) -> void:
#
	#selected_potion_slot = slot_index
#
	#if event_potion_drop_mode:
#
		#var potions := run_manager.get_run_potions()
#
		#if slot_index < 0 or slot_index >= potions.size():
			#return
#
		#if potions[slot_index] == null:
			#return
#
		#inventory_status_label.text = (
			#"Selected: "
			#+ potions[slot_index].potion_name
		#)
#
		#_show_drop_confirmation()
		#return
#
	#for child in target_container.get_children():
		#child.queue_free()
#
	#target_container.show()
#
	#var prompt := Label.new()
	#prompt.text = "Use on:"
	#target_container.add_child(prompt)
#
	#var player_button := Button.new()
	#player_button.text = "Player"
	#player_button.pressed.connect(
		#_use_selected_potion.bind(player)
	#)
	#target_container.add_child(player_button)
#
	#var deebo_button := Button.new()
	#deebo_button.text = "Deebo"
	#deebo_button.pressed.connect(
		#_use_selected_potion.bind(deebo)
	#)
	#target_container.add_child(deebo_button)
#
	#inventory_status_label.text = (
		#"Selected: "
		#+ run_manager.get_run_potions()[slot_index].potion_name
	#)
func _select_potion(slot_index: int) -> void:

	var potions := run_manager.get_run_potions()

	if slot_index < 0 or slot_index >= potions.size():
		return

	if potions[slot_index] == null:
		return

	selected_potion_slot = slot_index

	if event_potion_drop_mode:

		inventory_status_label.text = (
			"Selected: "
			+ potions[slot_index].potion_name
		)

		_show_drop_confirmation()
		return

	for child in target_container.get_children():
		child.queue_free()

	target_container.show()

	var prompt := Label.new()
	prompt.text = "Use on:"
	target_container.add_child(prompt)

	var player_button := Button.new()
	player_button.text = "Player"
	player_button.pressed.connect(
		_use_selected_potion.bind(player)
	)
	target_container.add_child(player_button)

	var deebo_button := Button.new()
	deebo_button.text = "Deebo"
	deebo_button.pressed.connect(
		_use_selected_potion.bind(deebo)
	)
	target_container.add_child(deebo_button)

	inventory_status_label.text = (
		"Selected: "
		+ potions[slot_index].potion_name
	)


func _use_selected_potion(target: CharacterBody3D) -> void:

	if selected_potion_slot < 0:
		return

	if not is_instance_valid(target):
		inventory_status_label.text = "Invalid target."
		return

	var character := target as Character3D

	if character == null:
		inventory_status_label.text = "Invalid potion target."
		return

	var potions := run_manager.get_run_potions()

	if selected_potion_slot >= potions.size():
		inventory_status_label.text = "Invalid potion slot."
		return

	if potions[selected_potion_slot] == null:
		inventory_status_label.text = "Potion is no longer available."
		_refresh_inventory()
		return

	var potion := run_manager.remove_potion_from_run(
		selected_potion_slot
	)

	if potion == null:
		inventory_status_label.text = "Potion is no longer available."
		_refresh_inventory()
		return

	# Consume the potion even if it has no effect.
	character.use_potion(potion)

	selected_potion_slot = -1
	target_container.hide()

	_refresh_inventory()


func _input(event: InputEvent) -> void:

	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_I:
				_toggle_inventory()
				get_viewport().set_input_as_handled()
