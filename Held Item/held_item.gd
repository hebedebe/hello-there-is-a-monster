extends Node3D
class_name HeldItem

@export var texture: Texture2D
@export var item_name: String

var equipped = false

@onready var player: Node

func _ready():
	player = get_tree().get_first_node_in_group("player")
		
func on_ready():
	pass

func get_ui() -> TextureRect:
	return player.get_node("UI/EquippedObject")

func equip():
	equipped = true
	get_ui().texture = texture
	on_equip()
	print(name, " equipped")
	
func on_equip():
	pass
	
func unequip():
	equipped = false
	get_ui().texture = null
	on_unequip()
	print(name, " unequipped")
	
func on_unequip():
	pass
