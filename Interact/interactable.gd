extends CollisionObject3D
class_name Interactable

signal interacted(body)

@export var enabled = true
@export var prompt_message = "Interact"
@export var hover_texture: Texture2D
@export var interact_texture: Texture2D

func interact(body):
	interacted.emit(body)
