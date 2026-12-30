extends Resource
class_name EventRewardEntry


# ==================================================
# Reward Type
# ==================================================

enum RewardType {
	GOLD,
	POTION,
	MUTAGEN,
	ITEM
}


# ==================================================
# Reward Data
# ==================================================

@export var reward_type: RewardType = RewardType.GOLD

# Resource reference for Potion, Mutagen, or future Item.
@export var reward_resource: Resource = null

# Gold amount range
@export var minimum_amount: int = 0
@export var maximum_amount: int = 0

# Selection weight within a randomized group
@export_range(1, 1000, 1) var weight: int = 1
