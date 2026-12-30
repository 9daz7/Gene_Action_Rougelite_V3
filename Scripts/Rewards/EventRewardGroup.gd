extends Resource
class_name EventRewardGroup


# ==================================================
# Selection Mode
# ==================================================

enum SelectionMode {
	ALL,
	RANDOM
}


# ==================================================
# Group Settings
# ==================================================

@export var group_name: String = ""

@export var selection_mode: SelectionMode = SelectionMode.RANDOM

# Number of entries selected when using RANDOM
@export_range(1, 20, 1) var selection_count: int = 1

# Available rewards in this group
@export var rewards: Array[EventRewardEntry] = []
