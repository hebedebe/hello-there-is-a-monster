extends CharacterBody3D
class_name PlayerController

@export var can_look = true
@export var can_move = true
@export var enabled = true

# movement variables
var speed
const WALK_SPEED = 5.0
const SPRINT_SPEED = 8.0
const JUMP_VELOCITY = 0
const SENSITIVITY = 0.005
const GRAVITY = 9.8
const DRAG_SMOOTHING = 10.0

#bob variables
const BOB_FREQ = 2.0
const BOB_AMP = 0.08
const BOB_PASSIVE_AMP = 0.04
const BOB_PASSIVE_FREQ = 0.5
var t_bob = 0.0
var amp = 0.0

# FOV Variables
const BASE_FOV = 85.0
const FOV_CHANGE = 1.5

var dirt_walk = preload("res://Player/walk_dirt.mp3")
var dirt_sprint = preload("res://Player/sprint_dirt.mp3")

# Node references
@onready var neck = $Neck
@onready var head = $Neck/Head
@onready var camera = $Neck/Head/Camera3D
@onready var footsteps = $Neck/Head/Footsteps

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event):
	if not can_look or not enabled:
		return
	if event is InputEventMouseMotion:
		neck.rotate_y(-event.relative.x * SENSITIVITY)
		head.rotate_x(-event.relative.y * SENSITIVITY)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))

func _physics_process(delta):
	if not enabled:
		return
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	# Handle jump.
	if can_move:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
			
		# handle sprint
		if Input.is_action_pressed("sprint") and Input.is_action_pressed("up"):
			speed = SPRINT_SPEED
			if footsteps.stream != dirt_sprint:
				footsteps.stream = dirt_sprint
		else:
			speed = WALK_SPEED
			if footsteps.stream != dirt_walk:
				footsteps.stream = dirt_walk

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir = Input.get_vector("left", "right", "up", "down")
	var direction = (neck.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		if not footsteps.playing:
			footsteps.play()
	else:
		velocity.x = lerp(velocity.x, 0.0, DRAG_SMOOTHING * delta)
		velocity.z = lerp(velocity.z, 0.0, DRAG_SMOOTHING * delta)
		if footsteps.playing:
			footsteps.stop()
		
	# Head bob
	t_bob += delta * ((velocity.length() * float(is_on_floor())) + BOB_PASSIVE_FREQ)
	var target_amp = BOB_PASSIVE_AMP
	if velocity.length() > 0.001:
		target_amp = BOB_AMP
	amp = lerpf(amp, target_amp, 8.0 * delta)
	camera.transform.origin = _headbob(t_bob)

	#fov
	var velocity_clamped = clamp(velocity.length(), WALK_SPEED, SPRINT_SPEED * 2)
	var target_fov = BASE_FOV + FOV_CHANGE * velocity_clamped
	camera.fov = lerp(camera.fov, target_fov, delta * 1.0)

	move_and_slide()

func _headbob(time) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(time * BOB_FREQ) * amp
	pos.x = cos(time * BOB_FREQ/2) * amp
	return pos
