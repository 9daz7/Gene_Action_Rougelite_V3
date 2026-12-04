extends Node
class_name MutagenDatabase


# ==================================================
# All Mutagens
# ==================================================

var all_mutagens: Array[MutagenResource] = []


# ==================================================
# Initialization
# ==================================================

func _ready() -> void:

	print("MUTAGEN DATABASE READY")


func initialize() -> void:

	print("================================")
	print("INITIALIZING MUTAGEN DATABASE")
	print("================================")

	load_mutagens()


# ==================================================
# Load Mutagens
# ==================================================

func load_mutagens() -> void:

	all_mutagens.clear()

	# ==================================================
	# Carapace
	# ==================================================
# add back
	#_add_mutagen(
		#"res://Data/Mutagens/Carapace/SpikedShellI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Carapace/CarapaceI.tres"
	#)

	# ==================================================
	# Feral
	# ==================================================

	#_add_mutagen(
		#"res://Data/Mutagens/Feral/FerociousBiteI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Feral/MetallicaI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Feral/FeralI.tres"
	#)
#
	# ==================================================
	# Inferno
	# ==================================================
# add back 
	#_add_mutagen(
		#"res://Data/Mutagens/Inferno/100,000DegreeBazookaI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Inferno/100,000DegreeBazookaII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Inferno/100,000DegreeBazookaIII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Inferno/BurningFangsI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Inferno/BurningFangsII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Inferno/BurningFangsIII.tres"
	#)

	# ==================================================
	# Instinct
	# ==================================================

	#_add_mutagen(
		#"res://Data/Mutagens/Instinct/InstinctI.tres"
	#)
# add back
	#_add_mutagen(
		#"res://Data/Mutagens/Instinct/EvasionI.tres"
	#)

	#_add_mutagen(
		#"res://Data/Mutagens/Instinct/EvasionII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Instinct/EvasionIII.tres"
	#)

	# ==================================================
	# Predator
	# ==================================================

	#_add_mutagen(
		#"res://Data/Mutagens/Predator/CritI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Predator/AccuracyI.tres"
	#)
# add back
	#_add_mutagen(
		#"res://Data/Mutagens/Predator/EnhancedVisionI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Predator/EnhancedVisionII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Predator/EnhancedVisionIII.tres"
	#)

	#_add_mutagen(
		#"res://Data/Mutagens/Predator/PredatorsMarkI.tres"
	#)

	#_add_mutagen(
		#"res://Data/Mutagens/Predator/SogekinguI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Predator/SogekinguII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Predator/SogekinguIII.tres"
	#)

	# ==================================================
	# Storm
	# ==================================================
# add back
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/ElectricGuardI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/ElectricGuardII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/ElectricGuardIII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/GodSpeedI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/ThunderBiteI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/ThunderBiteII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/ThunderBiteIII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/ThunderThighsI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/ThunderThighsII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Storm/ThunderThighsIII.tres"
	#)

	# ==================================================
	# Vitality
	# ==================================================
# add back
	#_add_mutagen(
		#"res://Data/Mutagens/Vitality/VitalityI.tres"
	#)

	#_add_mutagen(
		#"res://Data/Mutagens/Vitality/GoldenExperience.tres"
	#)

	#_add_mutagen(
		#"res://Data/Mutagens/Vitality/HealingBoostI.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Vitality/HealingBoostII.tres"
	#)
#
	#_add_mutagen(
		#"res://Data/Mutagens/Vitality/HealingBoostIII.tres"
	#)

	print(
		"Total Mutagens:",
		all_mutagens.size()
	)


func _add_mutagen(
	path: String
) -> void:

	var mutagen := load(
		path
	) as MutagenResource

	if mutagen == null:

		push_error(
			"MutagenDatabase: Failed to load Mutagen: "
			+ path
		)

		return

	all_mutagens.append(
		mutagen
	)


	print(
		"--------------------------------"
	)

	print(
		"Loaded Mutagen:",
		mutagen.mutagen_name
	)

	print(
		"Family value:",
		mutagen.mutagen_family
	)

	print(
		"Family name:",
		mutagen.get_family_name()
	)

	print(
		"Tags:",
		mutagen.tags
	)

	print(
		"--------------------------------"
	)


# ==================================================
# Queries
# ==================================================

func get_mutagens_by_family(
	family: MutagenResource.MutagenFamily,
	world: int
) -> Array[MutagenResource]:

	var results: Array[MutagenResource] = []

	for mutagen in all_mutagens:

		if mutagen == null:
			continue

		if mutagen.mutagen_family != family:
			continue

		if not mutagen.is_available_in_world(world):
			continue

		results.append(
			mutagen
		)

	return results


func get_mutagens_for_world(
	world: int
) -> Array[MutagenResource]:

	var results: Array[MutagenResource] = []

	for mutagen in all_mutagens:

		if mutagen == null:
			continue

		if not mutagen.is_available_in_world(world):
			continue

		results.append(
			mutagen
		)

	return results
