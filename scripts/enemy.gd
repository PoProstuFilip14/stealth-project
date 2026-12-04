extends CharacterBody2D


var waypointTimer: Timer


@onready var _game = $".."
@onready var _animated_sprite = $AnimatedSprite2D
@onready var _sprite = $Vision/Sprite2D
@onready var _sprite_2 = $Vision/Sprite2D2
@onready var vision: Area2D = $Vision
@onready var visionSpecialCollision: CollisionPolygon2D = $Vision/SpecialCollision
@onready var navigation_agent: NavigationAgent2D = get_node("NavigationAgent2D")
@onready var _walk_player = $WalkPlayer
@onready var _step_timer = $stepTimer
@export var SPEED = 20.0
@export var SPRINT_SPEED = 30.0

var waypoints = Array([], TYPE_OBJECT, "Node", null)
var GAP = 1.0
var currentWaypointIndex = 0
var nextWaypointIndex = 1
var returnPosition: Vector2 = Vector2.ZERO
var moving = true
var chasing = false
var lost = false
var searching = false
var returning = false
var rotationCounter = 0
var inVision = false
var startedWalking = false
var global_delta = 1.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	waypointTimer = get_node("WaypointTimer")
	GAP = navigation_agent.target_desired_distance
	var children = get_children()
	for child in children:
		if child.get_class() == "Node2D":
			waypoints.append(child)
	if(!waypoints.is_empty()):
		navigation_agent.set_target_position(waypoints[0].global_position)
		#print(waypoints[0].global_position)


func _physics_process(delta: float) -> void:
	if inVision:
		inVision = false
		if _sprite.visible == false:
			_sprite.visible = true
			_sprite_2.visible = false
			_game.chasers -= 1
	if moving or chasing or returning:
		#print("GAP: " + str(navigation_agent.distance_to_target()))
		if navigation_agent.distance_to_target() < GAP:
			if _animated_sprite.get_animation() == "run_front":
				_animated_sprite.play("guard_idle")
				vision.rotation = deg_to_rad(0)
			elif _animated_sprite.get_animation() == "run_left":
				_animated_sprite.play("guard_idle_left")
				vision.rotation = deg_to_rad(90)
			elif _animated_sprite.get_animation() == "run_right":
				_animated_sprite.play("guard_idle_right")
				vision.rotation = deg_to_rad(270)
			else:
				_animated_sprite.play("guard_idle_back")
				vision.rotation = deg_to_rad(180)
			if chasing:
				lost = true
				chasing = false
				rotationCounter = 0
			elif returning:
				global_position = returnPosition
				moving = true
				returning = false
				returnPosition = Vector2.ZERO
				rotation = 0.0
				navigation_agent.set_target_position(waypoints[currentWaypointIndex].global_position)
				#print(waypoints[currentWaypointIndex].global_position)
			elif moving:
				currentWaypointIndex = nextWaypointIndex
				nextWaypointIndex = (currentWaypointIndex + 1) % waypoints.size()
				
				moving = false
				waypointTimer.start()
			return
		
		if NavigationServer2D.map_get_iteration_id(navigation_agent.get_navigation_map()) == 0:
			return
		if navigation_agent.is_navigation_finished():
			return
		
		var next_path_position: Vector2 = navigation_agent.get_next_path_position()
		var new_velocity: Vector2 = global_position.direction_to(next_path_position) * SPEED
		if chasing:
			new_velocity = global_position.direction_to(next_path_position) * SPRINT_SPEED
		if navigation_agent.avoidance_enabled:
			navigation_agent.set_velocity(new_velocity)
		else:
			_on_navigation_agent_2d_velocity_computed(new_velocity)
			
		move_and_collide(velocity * delta)
		
		if new_velocity == Vector2.ZERO:
			_animated_sprite.play("guard_idle")
			vision.rotation = deg_to_rad(0)
		elif new_velocity.x > 0 and abs(new_velocity.x) > abs(new_velocity.y):
			_animated_sprite.play("run_right")
			vision.rotation = deg_to_rad(270)
		elif new_velocity.x < 0 and abs(new_velocity.x) > abs(new_velocity.y):
			_animated_sprite.play("run_left")
			vision.rotation = deg_to_rad(90)
		elif new_velocity.y > 0 and abs(new_velocity.y) > abs(new_velocity.x):
			_animated_sprite.play("run_front")
			vision.rotation = deg_to_rad(0)
		else:
			_animated_sprite.play("run_back")
			vision.rotation = deg_to_rad(180)
			
	elif lost:
		searching = true
		lost = false
		waypointTimer.start()
		
	if (moving or chasing or returning) and not startedWalking:
		startedWalking = true
		_walk_player.pitch_scale = randf_range(0.1, 10)
		_walk_player.play()
		_step_timer.start()


func _on_waypoint_timer_timeout() -> void:
	if rotationCounter < 3:
		rotationCounter += 1
		#print(rad_to_deg(vision.rotation))
		if rad_to_deg(vision.rotation) > 45 and rad_to_deg(vision.rotation) <= 135:
			vision.rotation = deg_to_rad(180)
			_animated_sprite.play("guard_idle_back")
		elif rad_to_deg(vision.rotation) > 135 and rad_to_deg(vision.rotation) <= 225:
			vision.rotation = deg_to_rad(270)
			_animated_sprite.play("guard_idle_right")
		elif rad_to_deg(vision.rotation) > 225 and rad_to_deg(vision.rotation) <= 315:
			vision.rotation = deg_to_rad(0)
			_animated_sprite.play("guard_idle")
		else:
			vision.rotation = deg_to_rad(90)
			_animated_sprite.play("guard_idle_left")
		#print(rad_to_deg(vision.rotation))
		waypointTimer.start()
	else:
		rotationCounter = 0
		if returnPosition == Vector2.ZERO:
			moving = true
			navigation_agent.set_target_position(waypoints[currentWaypointIndex].global_position)
			#print(waypoints[currentWaypointIndex].global_position)
		if searching:
			returning = true
			navigation_agent.set_target_position(returnPosition)
			searching = false
			


func _on_vision_player_detected(body: Node2D) -> void:
	if body.is_in_group("player"):
		if _sprite.visible == true:
			_sprite.visible = false
			_sprite_2.visible = true
			_game.chasers += 1
		inVision = true
		navigation_agent.set_target_position(body.global_position)
		waypointTimer.stop()
		if not chasing && not lost && not searching && not returning:
			returnPosition = global_position
		chasing = true
		moving = false
		lost = false
		returning = false
		searching = false
	
func heard_sound(player_position: Vector2):
	if not inVision:
		navigation_agent.set_target_position(player_position)
		waypointTimer.stop()
		if not chasing && not lost && not searching && not returning:
			returnPosition = global_position
		chasing = true
		moving = false
		lost = false
		returning = false
		searching = false


func _on_step_timer_timeout() -> void:
	if moving or chasing or returning:
		_walk_player.pitch_scale = randf_range(0.5, 2)
		_walk_player.play()
	else:
		startedWalking = false


func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
