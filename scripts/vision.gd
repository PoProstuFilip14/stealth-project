extends Area2D


signal player_detected(body: Node2D)


@onready var specialCollision: CollisionPolygon2D = $SpecialCollision
@onready var raycasts = [$RayCast2D, $RayCast2D2, $RayCast2D3]


var playerNode: Node2D
@export var timeToNotice = 100
var timeCounter = 0


func _physics_process(delta: float) -> void:
	if not playerNode:
		return
	
	var isDetected = is_detected(playerNode)
	
	if isDetected:
		player_detected.emit(playerNode)


func is_detected(player):
	raycasts[0].look_at(player.global_position - 2 * transform.y)
	raycasts[1].look_at(player.global_position)
	raycasts[2].look_at(player.global_position + 2 * transform.y)
	
	for raycast in raycasts:
		raycast.force_raycast_update()
		if raycast.is_colliding():
			if raycast.get_collider().is_in_group("player"):
				return true
	return false


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		playerNode = body


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		playerNode = null
