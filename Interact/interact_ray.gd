extends RayCast3D
class_name InteractRay

@export var can_interact: bool = true

var hovering: bool = false
var interacting: bool = false

var target: Interactable

@onready var prompt = $Control/Prompt

func _physics_process(_delta):
	prompt.text = ""
	hovering = false
	
	if not can_interact or Input.is_action_just_released("interact"):
		interacting = false
		
	if is_colliding():
		var collider = get_collider()
		if collider is Interactable:
			hovering = true
			target = collider
			if can_interact and collider.enabled:
				prompt.text = collider.prompt_message
				
				if Input.is_action_just_pressed("interact"):
					collider.interact(owner)
					interacting = true
	else:
		if not Input.is_action_pressed("interact"):
			target = null
