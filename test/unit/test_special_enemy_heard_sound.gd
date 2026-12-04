extends GutTest

var enemy: Node2D

func before_each() -> void:
	enemy = autofree(load("res://scripts/special_enemy.gd").new())

func test_in_vision() -> void:
	enemy.navigation_agent = NavigationAgent2D.new()
	enemy.navigation_agent.set_target_position(Vector2.LEFT)
	enemy.waypointTimer = Timer.new()
	
	enemy.returnPosition = Vector2.ZERO
	enemy.chasing = false
	enemy.moving = true
	enemy.lost = true
	enemy.returning = true
	enemy.searching = true
	enemy.inVision = true
	enemy.global_position = Vector2.DOWN
	
	enemy.heard_sound(Vector2.UP)
	
	assert_eq(enemy.navigation_agent.get_target_position(), Vector2.LEFT)
	assert_eq(enemy.returnPosition, Vector2.ZERO)
	assert_false(enemy.chasing)
	assert_true(enemy.moving)
	assert_true(enemy.lost)
	assert_true(enemy.returning)
	assert_true(enemy.searching)
	
	enemy.navigation_agent.free()
	enemy.waypointTimer.free()

func test_not_in_vision() -> void:
	enemy.navigation_agent = NavigationAgent2D.new()
	enemy.navigation_agent.set_target_position(Vector2.LEFT)
	enemy.waypointTimer = Timer.new()
	
	enemy.returnPosition = Vector2.ZERO
	enemy.chasing = false
	enemy.moving = true
	enemy.lost = true
	enemy.returning = true
	enemy.searching = true
	enemy.inVision = false
	enemy.global_position = Vector2.DOWN
	
	enemy.heard_sound(Vector2.UP)
	
	assert_eq(enemy.navigation_agent.get_target_position(), Vector2.UP)
	assert_eq(enemy.returnPosition, Vector2.ZERO)
	assert_true(enemy.chasing)
	assert_false(enemy.moving)
	assert_false(enemy.lost)
	assert_false(enemy.returning)
	assert_false(enemy.searching)
	
	enemy.navigation_agent.free()
	enemy.waypointTimer.free()

func test_not_in_vision_and_moving() -> void:
	enemy.navigation_agent = NavigationAgent2D.new()
	enemy.navigation_agent.set_target_position(Vector2.LEFT)
	enemy.waypointTimer = Timer.new()
	
	enemy.returnPosition = Vector2.ZERO
	enemy.chasing = false
	enemy.moving = true
	enemy.lost = false
	enemy.returning = false
	enemy.searching = false
	enemy.inVision = false
	enemy.global_position = Vector2.DOWN
	
	enemy.heard_sound(Vector2.UP)
	
	assert_eq(enemy.navigation_agent.get_target_position(), Vector2.UP)
	assert_eq(enemy.returnPosition, Vector2.DOWN)
	assert_true(enemy.chasing)
	assert_false(enemy.moving)
	assert_false(enemy.lost)
	assert_false(enemy.returning)
	assert_false(enemy.searching)
	
	enemy.navigation_agent.free()
	enemy.waypointTimer.free()
