extends Node
class_name EventRewardManager


# ==================================================
# Reward Generation
# ==================================================

func generate_rewards(
	reward_pool: EventRewardPool
) -> Array[Dictionary]:

	var generated_rewards: Array[Dictionary] = []

	if reward_pool == null:
		push_warning(
			"EventRewardManager: Reward pool is missing."
		)
		return generated_rewards

	for group in reward_pool.reward_groups:

		if group == null or group.rewards.is_empty():
			continue

		var selected_entries: Array[EventRewardEntry] = []

		match group.selection_mode:

			EventRewardGroup.SelectionMode.ALL:
				selected_entries.append_array(
					group.rewards
				)

			EventRewardGroup.SelectionMode.RANDOM:
				selected_entries = _select_random_entries(
					group
				)

		for entry in selected_entries:

			if entry == null:
				continue

			var reward: Dictionary = {
				"reward_type": entry.reward_type,
				"reward_resource": entry.reward_resource,
				"amount": 0
			}

			if entry.reward_type == EventRewardEntry.RewardType.GOLD:
				reward["amount"] = randi_range(
					entry.minimum_amount,
					entry.maximum_amount
				)

			generated_rewards.append(reward)

	return generated_rewards


# ==================================================
# Weighted Random Selection
# ==================================================

func _select_random_entries(
	group: EventRewardGroup
) -> Array[EventRewardEntry]:

	var selected: Array[EventRewardEntry] = []
	var available: Array[EventRewardEntry] = []

	available.append_array(group.rewards)

	var selection_count: int = mini(
		group.selection_count,
		available.size()
	)

	for i in range(selection_count):

		var selected_entry := _pick_weighted_entry(
			available
		)

		if selected_entry == null:
			break

		selected.append(selected_entry)
		available.erase(selected_entry)

	return selected


# ==================================================
# Weighted Pick
# ==================================================

func _pick_weighted_entry(
		entries: Array[EventRewardEntry]
) -> EventRewardEntry:

	var total_weight: int = 0

	for entry in entries:

		if entry == null:
			continue

		total_weight += maxi(entry.weight, 0)

	if total_weight <= 0:
		return null

	var roll: int = randi_range(
		1,
		total_weight
	)

	var cumulative_weight: int = 0

	for entry in entries:

		if entry == null:
			continue

		cumulative_weight += maxi(entry.weight, 0)

		if roll <= cumulative_weight:
			return entry

	return null
