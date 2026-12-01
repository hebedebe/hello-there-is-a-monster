extends HeldItem

@export var light_energy: float = 1.0
@export var flashlight_on_texture: Texture2D

var light_on: bool = false
var battery: float = 100.0
var battery_drain_rate: float = 1.0

@onready var light: SpotLight3D = $Light
@onready var light_area: LightArea = $Light/Area3D
@onready var flashlight_label = $Control/Label

func on_ready():
	turn_light_off()

func turn_light_on():
	light_on = true
	light.light_energy = light_energy
	get_ui().texture = flashlight_on_texture
	light_area.turn_on()
	print("Turned light on")
	
func turn_light_off():
	light_on = false
	light.light_energy = 0.0
	get_ui().texture = texture
	light_area.turn_off()
	print("Turned light off")
	
func toggle_light():
	$AudioStreamPlayer3D.play()
	if battery > 0:
		if light_on:
			turn_light_off()
		else:
			turn_light_on()
	
func _process(delta):
	flashlight_label.text = "Flashlight battery: {0}%".format([int(battery)])
	if not equipped:
		return
	if Input.is_action_just_pressed("use"):
		toggle_light()
	if light_on:
		battery -= battery_drain_rate * delta
	if battery <= 0:
		battery = 0
		if self.light_on:
			turn_light_off()

func on_equip():
	var interactor = player.get_node("Neck/Head/InteractRay") as InteractRay
	interactor.can_interact = false
	
func on_unequip():
	turn_light_off()
	var interactor = player.get_node("Neck/Head/InteractRay") as InteractRay
	interactor.can_interact = true
