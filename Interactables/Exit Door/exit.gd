extends Node3D

var can_leave: bool = false

func _physics_process(delta):
	can_leave = $"../../../../TreeManager".check_diseased_trees()
	$StaticBody3D.prompt_message = "I can't leave yet." if not can_leave else "Exit"

func _on_static_body_3d_interacted(body):
	if can_leave:
		get_tree().change_scene_to_file("res://Levels/Win/win.tscn")
	else:
		print("You can't leave yet")
