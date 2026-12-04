#Kod testu został napisany wykorzystując asystenta ChatGPT
extends GutTest

var player: CharacterBody2D
var enemy: Node2D
var other_body: Node2D


func before_each() -> void:
	player = load("res://scenes/player.tscn").instantiate()
	add_child_autofree(player)

	enemy = Node2D.new()
	enemy.add_to_group("enemy")

	other_body = Node2D.new()


func test_body_is_last_enemy() -> void:
	player.enemyCounter = 1
	player.catchTimer.start()

	player._on_area_2d_body_exited(enemy)

	assert_eq(player.enemyCounter, 0)
	assert_true(player.catchTimer.is_stopped())


func test_body_is_not_last_enemy() -> void:
	player.enemyCounter = 2
	player.catchTimer.start()

	player._on_area_2d_body_exited(enemy)

	assert_eq(player.enemyCounter, 1)
	assert_false(player.catchTimer.is_stopped())


func test_body_is_not_enemy() -> void:
	player.enemyCounter = 1
	player.catchTimer.start()

	player._on_area_2d_body_exited(other_body)

	assert_eq(player.enemyCounter, 1)
	assert_false(player.catchTimer.is_stopped())
	
func after_each() -> void:
	enemy.free()
	other_body.free()
