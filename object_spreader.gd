extends Node3D

@export var object_to_spawn: PackedScene
@export var amount: int = 10

# Define the rectangular region as local space extents
@export var region_size: Vector3 = Vector3(10, 0, 10)
@export var region_center: Vector3 = Vector3.ZERO

func _ready():
	if object_to_spawn == null:
		print("No object_to_spawn set!")
		return

	for i in range(amount):
		var random_position = Vector3(
			randf_range(-region_size.x / 2, region_size.x / 2),
			randf_range(-region_size.y / 2, region_size.y / 2),
			randf_range(-region_size.z / 2, region_size.z / 2)
		) + region_center
		if random_position.distance_squared_to(get_tree().root.get_node("World/Stalker").global_position) < 3:
			print("Prevented object spawn (too close to stalker)")
			continue
		var instance = object_to_spawn.instantiate()
		instance.global_position = global_transform.origin + random_position
		add_child(instance)
	print("Map populated")
