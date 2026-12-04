extends GutTest

var vision: Area2D

func before_each() -> void:
	vision = autofree(load("res://scripts/vision.gd").new())
	
func test_body_is_player() -> void:
	var body = Node2D.new()
	body.add_to_group("player")
	vision.playerNode = null
	
	vision._on_body_entered(body)
	
	assert_eq(vision.playerNode, body)
	
	body.free()
	
func test_body_is_not_player_and_player_node_is_null() -> void:
	var body = Node2D.new()
	vision.playerNode = null
	
	vision._on_body_entered(body)
	
	assert_eq(vision.playerNode, null)
	
	body.free()
	
func test_body_is_not_player_and_player_node_is_body() -> void:
	var body = Node2D.new()
	vision.playerNode = body
	
	vision._on_body_entered(body)
	
	assert_eq(vision.playerNode, body)
	
	body.free()
