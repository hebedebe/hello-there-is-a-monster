extends CharacterBody3D
class_name Stalker

@export var can_move: bool = true
@export var enabled: bool = true

const SPEED = 3.0
const CHASE_SPEED = 17.0
const MEMORY_TIME = 5.0 # in seconds
const BLIND_DISTANCE_THRESHOLD = 1.0
const START_RAND_DISTANCE_FROM_PLAYER = 150**2
const END_RAND_DISTANCE_FROM_PLAYER = 30**2
const TIME_TO_END_DIST = 60*4 # 4 minutes
const PLAYER_DETECT_SCREECH_COOLDOWN = 1
const CHEAT_DISTANCE = 40**2 # distance away from the player where it will move even in light
const FLEE_TIME = 3.5

var can_see_player: bool = false
var player_sight_timer: float = 0
var player_in_hearing_range: bool = false
var player_in_sight_range: bool = false
var speed: float
var lights: Array
var time_since_last_player_detect: float = 99
var max_distance_from_player: float = START_RAND_DISTANCE_FROM_PLAYER
var distance_smoothing: float = 0
var flee_timer: float = 0.0
var fleeing: bool = false
var flee_location: Vector3

var walk_sound = preload("res://Stalker/stalker_footstep_walk.mp3")
var run_sound = preload("res://Stalker/stalker_footstep_run.mp3")

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var stalker_animator: AnimationPlayer = $stalker/AnimationPlayer2
@onready var footstep_source : AudioStreamPlayer3D = $stalker/FootstepSource
@onready var player: Node

func _ready():
	player = get_tree().get_first_node_in_group("player")
	print(player.name)
	if player == null:
		print("Player is null")

func flee():
	print("Stalker fleeing!")
	flee_timer = FLEE_TIME
	flee_location = get_flank_position()
	update_target_location(Vector3(1000, 1000, 1000))
	get_rand_target()
	stalker_animator.play("stalker_anims/run")
	fleeing = true
	speed = CHASE_SPEED

func get_flank_position():
	var to_player = (player.global_position - global_position).normalized()
	var flank_dir = to_player.rotated(Vector3.UP, deg_to_rad(randf_range(30, 60)))
	var target = player.global_position + flank_dir * 10.0
	var map = get_tree().get_first_node_in_group("navmesh").get_navigation_map()
	return NavigationServer3D.map_get_closest_point(map, target)


func _physics_process(delta):
	distance_smoothing += delta / TIME_TO_END_DIST
	distance_smoothing = clampf(distance_smoothing, 0.0, 1.0)
	max_distance_from_player = lerpf(START_RAND_DISTANCE_FROM_PLAYER, END_RAND_DISTANCE_FROM_PLAYER, distance_smoothing)
	
	if not enabled:
		return
	player_sight_timer -= delta
	if player_sight_timer <= 0:
		can_see_player = false
		#speed = SPEED
	
	if lights.size() > 0 and global_position.distance_squared_to(player.global_position) < CHEAT_DISTANCE:
		if can_move and can_see_player:
			get_rand_target()
		can_move = false
		stalker_animator.pause()
		footstep_source.stop()
		can_see_player = false
		return
	else:
		can_move = true
		if not footstep_source.playing:
			footstep_source.play()
		if stalker_animator.current_animation == null and not fleeing:
			stalker_animator.play("stalker_anims/walk")
		else:
			stalker_animator.play()
		
	if fleeing:
		stalker_animator.play("stalker_anims/run")
		speed = CHASE_SPEED
		flee_timer -= delta
		if player_in_hearing_range or player_in_sight_range:
			flee_location = get_flank_position()
		if flee_timer <= 0:
			fleeing = false
			update_target_location(flee_location)
	else:
		if player_in_sight_range or player_in_hearing_range:
			player_detected()
			
		if can_see_player:
			update_target_location(player.global_transform.origin)
			stalker_animator.play("stalker_anims/run")
		else:
			if nav_agent.target_position.distance_squared_to(player.global_position) > max_distance_from_player:
				get_rand_target()
			time_since_last_player_detect += delta
		
	var current_location = global_transform.origin
	var next_location = nav_agent.get_next_path_position()
	
	var direction = next_location - current_location
	
	if not fleeing:
		# If the stalker cant see the player and is close enough to its target, find new random position
		if not can_see_player and direction.length() <= BLIND_DISTANCE_THRESHOLD:
			get_rand_target()
		
	if abs(direction.length()) > 0.4:
		look_at(next_location)
	else:
		look_at(player.global_transform.origin)
	
	var new_velocity = direction.normalized() * speed
	
	velocity = new_velocity
	
	if direction.length() < 0.4:
		stalker_animator.play("stalker_anims/idle")
		footstep_source.stop()
		
	if speed == SPEED:
		if footstep_source.stream != walk_sound:
			footstep_source.stream = walk_sound
			footstep_source.play()
	elif speed == CHASE_SPEED:
		if footstep_source.stream != run_sound:
			footstep_source.stream = run_sound
			footstep_source.play()
	
	move_and_slide()

func get_rand_target():
	var map = get_tree().get_first_node_in_group("navmesh").get_navigation_map()
	var target = NavigationServer3D.map_get_random_point(map, 1, true)
	var iter = 2
	while target.distance_squared_to(player.global_position) > max_distance_from_player and iter > 0:
		iter -= 1
		target = NavigationServer3D.map_get_random_point(map, 1, true)
	print(target, ", ", target.distance_to(player.global_transform.origin), " units from player")
	if (target.distance_to(player.global_position) < nav_agent.target_position.distance_to(player.global_position)):
		update_target_location(target)
	stalker_animator.play("stalker_anims/walk")
	speed = SPEED

func update_target_location(target_location: Vector3):
	nav_agent.target_position = target_location

func player_detected():
	if not can_see_player and time_since_last_player_detect >= PLAYER_DETECT_SCREECH_COOLDOWN:
		$stalker/ScreechSource.play()
	time_since_last_player_detect = 0
	can_see_player = true
	player_sight_timer = MEMORY_TIME
	speed = CHASE_SPEED

# Alert stalker when player flushes chute
func _on_button_interactor_interacted(_body):
	player_detected()

func _on_sight_body_entered(body: CollisionObject3D):
	if body is PlayerController:
		print("Player entered sight area")
		player_in_sight_range = true


func _on_sight_body_exited(body):
	if body is PlayerController:
		print("Player exited sight area")
		player_in_sight_range = false


func _on_hearing_body_entered(body):
	if body is PlayerController:
		print("Player entered hearing area")
		player_in_hearing_range = true


func _on_hearing_body_exited(body):
	if body is PlayerController:
		print("Player exited hearing area")
		player_in_hearing_range = false
