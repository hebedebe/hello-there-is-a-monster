extends Area3D
class_name LightArea

@export var light_on: bool = true
@export var light_triggers_flee: bool = false

var touching_stalker: bool = false

@onready var obstacle: NavigationObstacle3D = $NavigationObstacle3D
@onready var stalker: Stalker
@onready var light_flicker: LightFlicker = $"../Light"

func _ready():
	stalker = get_tree().get_first_node_in_group("stalker")
	if light_on:
		turn_on()
	else:
		turn_off()

func turn_on():
	light_on = true
	if light_flicker:
		light_flicker.light_on = true
	if obstacle:
		obstacle.avoidance_enabled = true
		obstacle.affect_navigation_mesh = true
	if not self in stalker.lights:
		if touching_stalker:
			if light_triggers_flee:
				if stalker.can_move:
					stalker.flee()
			stalker.lights.append(self)
	
func turn_off():
	light_on = false
	if light_flicker:
		light_flicker.light_on = false
	if obstacle:
		obstacle.avoidance_enabled = false
		obstacle.affect_navigation_mesh = false
	if self in stalker.lights:
		if self.light_triggers_flee:
			stalker.fleeing = false #The player has to back away for him to flee not just flash him
		stalker.lights.erase(self)

func _on_body_entered(body):
	if body is Stalker:
		touching_stalker = true
		if light_on:
			if light_triggers_flee:
				if stalker.can_move:
					stalker.flee()
			body.lights.append(self)

func _on_body_exited(body):
	if body is Stalker:
		touching_stalker = false
		if self in body.lights:
			body.lights.erase(self)
