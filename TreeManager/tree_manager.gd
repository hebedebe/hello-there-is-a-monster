extends Node3D
class_name TreeManager

const MIN_DISEASED_TREES: int = 5

func check_diseased_trees() -> bool:
	var diseased_trees = get_tree().get_nodes_in_group("diseased tree")
	var num_diseased_trees: int = 0
	for tree: NormalTree in diseased_trees:
		if tree.marked:
			num_diseased_trees += 1
	return (num_diseased_trees >= MIN_DISEASED_TREES)
