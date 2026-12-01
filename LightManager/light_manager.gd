extends Node3D

@export var flicker_frequency: Vector2
@export var flicker_time: Vector2
@export var power_per_log: float = 80 # in seconds

const jam_chance: float = 0.5

var power: float = 120
var power_on: bool = true
var flickering: bool = false
var flicker_timer = 5
var lights_out_time = 0
var backlog: int = 0
var jammed: bool = false

func _ready():
	call_deferred("rebuild")

func _process(delta):
	$"../Level/Jammed Signs".jammed = jammed
	
	if power <= 20:
		if not $PowerLow.playing and power_on:
			$PowerLow.play(0.0)
	else:
		$PowerLow.stop()
		
	if power > 0:
		if not power_on and not flickering:
			power_on = true
			turn_lights_on()
	
	if power_on:
		power -= delta
		flicker_timer -= delta
		if flicker_timer <= 0:
			flickering = true
		
		
	if flickering:
		lights_out_time -= delta
		if power_on:
			power_on = false
			lights_out_time = randf_range(flicker_time.x, flicker_time.y)
			print("Set lights out timer to ", flicker_timer)
			turn_lights_off()
	
	if lights_out_time <= 0:
		if flickering:
			flickering = false
			flicker_timer = randf_range(flicker_frequency.x, flicker_frequency.y)
			print("Set flicker timer to ", flicker_timer)
	
	if power <= 0 and power_on:
		print("Power out")
		power = 0
		$Blackout.play(0.0)
		$PowerLow.stop()
		power_on = false
		turn_lights_off()

func turn_lights_on():
	print("Turning lights on")
	get_tree().call_group("lights", "turn_on")
	rebuild()

func turn_lights_off():
	print("Turning lights off")
	get_tree().call_group("lights", "turn_off")
	rebuild()

func rebuild():
	await get_tree().process_frame
	get_tree().call_group("navmesh", "bake_navigation_mesh")

func _on_wood_detector_body_entered(body: CollisionObject3D):
	if body.get_parent() is Firewood:
		print("Added log. power: ", power)
		if randf() <= jam_chance or jammed:
			print("Jammed")
			jammed = true
			$WoodChipperjammed.play(0.0)
			$WoodChipperAlert.play(0.0)
			backlog += 1
		else:
			power += power_per_log
			$WoodChipper.play(0.0)

func _on_button_interactor_interacted(body):
	$WoodChipper.play(0.0)
	power += power_per_log * backlog
	jammed = false
	backlog = 0
