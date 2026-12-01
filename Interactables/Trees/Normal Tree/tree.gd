extends Node3D
class_name NormalTree

@export var diseased: bool = false

var marked: bool = false
var inventory: PlayerInventory

@onready var interactor: Interactable = $StaticBody3D
@onready var markers: Node3D = $markers
@onready var player: PlayerController

func _ready():
	player = get_tree().get_first_node_in_group("player")
	inventory = player.get_node("Neck/Head/Items")

func _process(delta):
	markers.visible = marked
	if inventory.current_item() is TreeMarker:
		interactor.prompt_message = "Mark tree" if not marked else "Unmark tree"
	else:
		interactor.prompt_message = ""

func toggle_tree_marked():
	marked = not marked
	(inventory.current_item() as TreeMarker).tree_marked()

func _on_static_body_3d_interacted(body: PlayerController):
	print("Interacted with tree. diseased: ", diseased)
	if inventory.current_item() is TreeMarker:
		toggle_tree_marked()
