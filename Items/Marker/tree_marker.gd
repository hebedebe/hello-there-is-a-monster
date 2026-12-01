extends HeldItem
class_name TreeMarker

func on_equip():
	var interactor = player.get_node("Neck/Head/InteractRay") as InteractRay
	interactor.can_interact = false
	
func _process(delta):
	if equipped:
		var interactor = player.get_node("Neck/Head/InteractRay") as InteractRay
		if interactor.target:
			interactor.can_interact = interactor.target.get_parent() is NormalTree
		else:
			interactor.can_interact = false
	
func on_unequip():
	var interactor = player.get_node("Neck/Head/InteractRay") as InteractRay
	interactor.can_interact = true

func tree_marked():
	$MarkSound.play()
