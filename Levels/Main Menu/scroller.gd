extends Node3D

@export var scroll_speed = 20.0
@export var segment_length = 10.0

@onready var segments: Array

func _ready():
	segments = get_children()

func _process(delta):
	for segment in segments:
		segment.translate(Vector3(0, 0, scroll_speed * delta))

		if segment.global_transform.origin.z > segment_length * len(segments) / 2:
			segment.translate(Vector3(0, 0, -segment_length * len(segments)))
