extends StaticBody3D
class_name ChuteCover

@export var max_lift_pos: Vector3

const SENSITIVITY = 0.005
const DOWNWARD_SPEED = 1
const UPWARD_SPEED = 1.7
const OPEN_TIME = 4 # time it stays down for in seconds
const SMOOTHING = 20
const MAX_DIST = 4

var is_interacting: bool = false
var target_pos: Vector3 = Vector3.ZERO
var openness = 0.0
var open_timer = 0.0

@onready var player: PlayerController

func _ready():
	player = get_tree().get_first_node_in_group("player")
	print(player.name)
	if player == null:
		print("Player is null")

func _on_handle_interacted(_body):
	is_interacting = true
	player.can_look = false;
	$Handle/Grab.play()
	
func _input(event):
	if not is_interacting:
		return
	if event is InputEventMouseMotion:
		var speed = DOWNWARD_SPEED
		if event.relative.y < 0:
			speed = UPWARD_SPEED
		speed *= SENSITIVITY * event.relative.y
		openness += speed
		openness = clampf(openness, 0.0, 1.0)
		target_pos = Vector3.ZERO.lerp(max_lift_pos, openness)
		
func _process(delta):
	if not is_interacting:
		if open_timer >= OPEN_TIME:
			if openness != 0:
				openness = 0
				target_pos = Vector3.ZERO
				$Handle/SlamShut.play()
		else:
			open_timer += delta
	else:
		open_timer = 0
	if not Input.is_action_pressed("interact"):
		is_interacting = false
		player.can_look = true;
	var player_dist = global_transform.origin.distance_to(player.global_transform.origin)
	if player_dist > MAX_DIST:
		is_interacting = false
		player.can_look = true;
	self.transform.origin = self.transform.origin.lerp(target_pos, clampf(SMOOTHING * delta, 0.0, 1.0))
