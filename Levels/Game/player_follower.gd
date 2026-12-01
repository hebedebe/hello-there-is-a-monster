extends Node3D

@onready var player = $"../../../Player"
@onready var player_neck = $"../../../Player/Neck"

func _physics_process(delta):
	#transform = player.transform
	global_position = player.global_position
	global_rotation = player_neck.global_rotation
