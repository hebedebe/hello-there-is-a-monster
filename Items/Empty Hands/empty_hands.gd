extends HeldItem
class_name EmptyHands

var wood_prefab = preload("res://Interactables/Firewood/firewood.tscn")

@export var drop_distance: float = 2.0
@export var wood_texture: Texture2D
@export var hand_reach: Texture2D
@export var hand_grab: Texture2D

const WOOD_DROP_VEL = 3

var holding_wood: bool = false
var hover_tex: Texture2D
var interact_tex: Texture2D

@onready var drop_ray = $DropRay

func drop_wood():
	holding_wood = false
	var dropped_wood = wood_prefab.instantiate() as Firewood
	var wood_rigidbody = dropped_wood.get_node("RigidBody3D") as RigidBody3D
	#add_child(dropped_wood)
	var wood_pos = global_transform.origin
	if not drop_ray.is_colliding():
		wood_pos = global_transform.origin - drop_ray.global_basis.z
	dropped_wood.global_transform.origin = wood_pos
	wood_rigidbody.set_axis_velocity(- drop_ray.global_basis.z * WOOD_DROP_VEL)
	get_tree().root.get_child(0).add_child(dropped_wood)
	$DropWood.play()

func _physics_process(_delta):
	if Input.is_action_just_pressed("drop") and holding_wood and equipped:
		drop_wood()

func _process(_delta):
	if equipped:
		var interactor = player.get_node("Neck/Head/InteractRay") as InteractRay
		var wood_node: Control = player.get_node("UI/Wood")
		if holding_wood:
			get_ui().texture = null
			wood_node.visible = true
			interactor.can_interact = false
		else:
			interactor.can_interact = true
			wood_node.visible = false
			if interactor.interacting and interactor.target.enabled:
				if interactor.target.interact_texture:
					interact_tex = interactor.target.interact_texture
				else:
					interact_tex = hand_grab
				get_ui().texture = interact_tex
			elif interactor.hovering and interactor.target.enabled:
				if interactor.target.hover_texture:
					hover_tex = interactor.target.hover_texture
				else:
					hover_tex = hand_reach
				get_ui().texture = hover_tex
			else:
				get_ui().texture = texture

func on_unequip():
	var interactor = player.get_node("Neck/Head/InteractRay") as InteractRay
	interactor.can_interact = true
	if holding_wood:
		var wood_node: TextureRect = player.get_node("UI/Wood")
		wood_node.visible = false
		drop_wood()
