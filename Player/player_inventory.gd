extends Node
class_name PlayerInventory

@export var inventory: Array

const MAX_ITEMS = 2 # starts at 0, and the last index is empty hands

var index: int = 0
var has_empty_hands = false;

func get_item(i) -> HeldItem:
	return get_node(inventory[i])

func current_item() -> HeldItem:
	return get_item(index)

func _manage_default_item() -> void:
	current_item().equip()

func _ready():
	call_deferred("_manage_default_item")

func _process(_delta):
	var last_index = index
	var swapped_item = false
	if Input.is_action_just_pressed("next_item"):
		index+=1
		swapped_item = true
	elif Input.is_action_just_pressed("previous_item"):
		index-=1
		swapped_item = true
	
	if index < 0:
		index = MAX_ITEMS
	elif index > MAX_ITEMS:
		index = 0
		
	var text = ""
	for i in range(inventory.size()):
		var item = get_item(i)
		if current_item() == item:
			text += ">"
		text += item.item_name + "\n"
	$"../../../UI/HeldItem".text = text
		
	if swapped_item:
		$SwapItem.play()
		get_item(last_index).unequip()
		current_item().equip()
