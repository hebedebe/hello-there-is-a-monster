extends Area3D

var jumpscare_scene = preload("res://Levels/Stalker Jumpscare/stalker_jumpscare.tscn")

func _on_body_entered(body):
	if body is PlayerController and $"..".can_move:
		call_deferred("jumpscare")

func jumpscare():
	get_tree().change_scene_to_packed(jumpscare_scene)
