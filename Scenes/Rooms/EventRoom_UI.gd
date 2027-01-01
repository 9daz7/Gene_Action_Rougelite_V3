extends Control
class_name EventRoom_UI


# ==================================================
# Signals
# ==================================================

signal event_finished


# ==================================================
# UI References
# ==================================================

var title_label: Label
var reward_list: VBoxContainer
var status_label: Label
var receive_all_button: Button
var exit_button: Button


# ==================================================
# Member Variables
# ==================================================

var run_manager: RunManager = null
var generated_rewards: Array[Dictionary] = []

var event_completed: bool = false


# ==================================================
# Initialization
# ==================================================


func _ready() -> void:

	_build_reward_ui()


func _build_reward_ui() -> void:

	for child in get_children():
		child.queue_free()

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(500, 450)
	panel.position = Vector2(-250, -225)
	add_child(panel)

	var main_container := VBoxContainer.new()
	panel.add_child(main_container)

	title_label = Label.new()
	title_label.text = "EVENT REWARDS"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_container.add_child(title_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_container.add_child(scroll)

	reward_list = VBoxContainer.new()
	reward_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(reward_list)

	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	main_container.add_child(status_label)

	receive_all_button = Button.new()
	receive_all_button.text = "Receive All"
	receive_all_button.pressed.connect(_on_receive_all_pressed)
	main_container.add_child(receive_all_button)

	exit_button = Button.new()
	exit_button.text = "Exit"
	exit_button.pressed.connect(_on_exit_pressed)
	main_container.add_child(exit_button)


# ==================================================
# Public Functions
# ==================================================


func open(
	manager: RunManager,
	rewards: Array[Dictionary]
) -> void:

	run_manager = manager
	generated_rewards = rewards.duplicate(true)

	event_completed = false

	show()

	_refresh_reward_list()


func close() -> void:

	hide()


# ==================================================
# Reward Display
# ==================================================

func _refresh_reward_list() -> void:

	for child in reward_list.get_children():
		child.queue_free()

	for index in range(generated_rewards.size()):

		var reward: Dictionary = generated_rewards[index]

		var reward_type: int = reward.get("reward_type", -1)
		var amount: int = reward.get("amount", 0)
		var resource: Resource = reward.get("reward_resource")

		var reward_button := Button.new()

		match reward_type:

			EventRewardEntry.RewardType.GOLD:
				reward_button.text = "Gold: " + str(amount)

			EventRewardEntry.RewardType.POTION:
				if resource is PotionResource:
					reward_button.text = resource.potion_name
				else:
					reward_button.text = "Invalid Potion Reward"

			EventRewardEntry.RewardType.MUTAGEN:
				if resource is MutagenResource:
					reward_button.text = resource.mutagen_name
				else:
					reward_button.text = "Invalid Mutagen Reward"

			EventRewardEntry.RewardType.ITEM:
				reward_button.text = "Item Reward"

			_:
				reward_button.text = "Unknown Reward"

		reward_button.pressed.connect(
			_on_reward_selected.bind(index)
		)

		reward_list.add_child(reward_button)


# ==================================================
# Reward Selection
# ==================================================

func _on_reward_selected(index: int) -> void:

	if event_completed:
		return

	if index < 0 or index >= generated_rewards.size():
		return

	print("EVENT REWARD SELECTED: ", generated_rewards[index])


func _on_receive_all_pressed() -> void:

	if event_completed:
		return

	print("EVENT RECEIVE ALL PRESSED")


func _on_exit_pressed() -> void:

	if event_completed:
		return

	event_completed = true
	event_finished.emit()
