extends Resource
class_name EventRewardPool


# ==================================================
# Pool Settings
# ==================================================

@export var pool_name: String = ""

# Reward groups belonging to this pool.
@export var reward_groups: Array[EventRewardGroup] = []
