extends Control
class_name MerchantRoom_UI


# ==================================================
# Signals
# ==================================================

signal merchant_finished


# ==================================================
# Onready Variables
# ==================================================

@onready var gold_label = $CenterContainer/VBoxContainer/GoldLabel
@onready var item_container = $CenterContainer/VBoxContainer/ItemContainer
@onready var continue_button = $CenterContainer/VBoxContainer/ContinueButton


# ==================================================
# Constants
# ==================================================

const SHOP_BUTTON = preload("res://Scenes/UI/RewardButton.tscn")

const SHOP_ITEMS = [
	preload("res://Data/Shop/BoarSkinShop.tres"),
	preload("res://Data/Shop/HealShop.tres"),
	preload("res://Data/Shop/MutagenShop.tres")
]


# ==================================================
# Member Variables
# ==================================================

var run_manager: RunManager

var player_character: Character3D = null
var deebo_character: Character3D = null

var selected_item: ShopItem = null


# ==================================================
# Initialization
# ==================================================


func _ready():

	continue_button.pressed.connect(
		_on_continue_pressed
	)

	GameEvents.gold_changed.connect(
		_update_gold_from_event
	)


# ==================================================
# Public Functions
# ==================================================


func open(
		manager: RunManager,
		player: Character3D,
		deebo: Character3D
) -> void:

		run_manager = manager
		player_character = player
		deebo_character = deebo

		show()
		update_gold()
		create_shop_items()


func close():

	hide()


# ==================================================
# Shop Setup
# ==================================================


func update_gold():

	gold_label.text = "Gold: " + str(
		run_manager.gold
	)


func create_shop_items():

	for child in item_container.get_children():
		child.queue_free()


	for item in SHOP_ITEMS:

		var button = SHOP_BUTTON.instantiate()

		button.custom_minimum_size = Vector2(
			300,
			60
		)

		if item.item_type == ShopItem.ItemType.GENE:

			if run_manager.owns_gene(item.gene):

				button.text = (item.item_name + " - OWNED")
				
				button.disabled = true
				
			else:
				
				button.text = (
					item.item_name 
					+ " - "
					+ str(item.cost)
					+ " Gold"
				)
				
		else:
			button.text = (
				item.item_name
				+ " - "
				+ str(item.cost)
				+ " Gold"
			)

		button.pressed.connect(
			func():
				buy_item(item, button)
		)

		item_container.add_child(button)


# ==================================================
# Purchasing
# ==================================================


func buy_item(item:ShopItem, button:Button):

	if item.item_type == ShopItem.ItemType.GENE:
		
		if run_manager.owns_gene(item.gene):
			
			print("Already owned:", item.item_name)
			
			return

	print("Trying to buy:", item.item_name)
	
	if not run_manager.spend_gold(item.cost):
		
		print("Cannot afford:", item.item_name)
		
		return

	print("Bought:", item.item_name)

	selected_item = item
	
	apply_item(item)
	
	if item.item_type == ShopItem.ItemType.GENE:
		
		button.text = (item.item_name + " - OWNED")
		
		button.disabled = true

	else:
		
		button.queue_free()


func apply_item(item:ShopItem):

	match item.item_type:

		ShopItem.ItemType.ITEM:

			if is_instance_valid(player_character):
				player_character.heal(25)
			else:
				push_error("MerchantRoom_UI: Player character is missing.")

			if is_instance_valid(deebo_character):
				deebo_character.heal(25)
			else:
				push_error("MerchantRoom_UI: Deebo character is missing.")

		ShopItem.ItemType.GENE:
			run_manager.unlock_gene(item.gene)
			#GameEvents.gene_unlocked.emit(item.gene)

		ShopItem.ItemType.MUTAGEN:
			print("Mutagen purchased")


# ==================================================
# Private Functions
# ==================================================


func _on_continue_pressed():

	merchant_finished.emit()
	
	queue_free()


func _update_gold_from_event(amount:int):

	gold_label.text = "Gold: " + str(amount)


func _exit_tree():

	if GameEvents.gold_changed.is_connected(
		_update_gold_from_event
	):

		GameEvents.gold_changed.disconnect(
			_update_gold_from_event
		)
