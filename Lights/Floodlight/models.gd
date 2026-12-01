extends Node3D

@onready var floodlight_on = $floodlight_on
@onready var floodlight_off = $floodlight_off

@onready var light_area: LightArea = $"../LightArea"

func _process(_delta):
	floodlight_on.visible = light_area.light_on
	floodlight_off.visible = not light_area.light_on
