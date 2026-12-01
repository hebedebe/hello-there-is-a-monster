extends Node3D
class_name Firewood

@onready var sfx = $Grab

func _on_rigid_body_3d_interacted(body):
	var player_inventory = body.get_node("Neck/Head/Items") as PlayerInventory
	var current_item = player_inventory.current_item()
	if current_item is EmptyHands:
		if current_item.holding_wood:
			return
		else:
			current_item.holding_wood = true
			sfx.play()
			remove_child(sfx)
			get_tree().root.add_child(sfx)
			queue_free()
