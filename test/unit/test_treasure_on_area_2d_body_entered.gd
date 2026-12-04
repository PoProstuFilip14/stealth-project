#Kod testu został napisany wykorzystując asystenta ChatGPT
extends GutTest

var treasure: Node2D


func before_each() -> void:
	treasure = load("res://scripts/treasure.gd").new()
	add_child_autofree(treasure)


func test_body_is_player() -> void:
	var body = load("res://scenes/player.tscn").instantiate()
	add_child_autofree(body)
	body.isTreasure = false

	treasure._on_area_2d_body_entered(body)

	assert_true(body.isTreasure)
	assert_true(treasure.is_queued_for_deletion())


func test_body_is_not_player() -> void:
	var body = load("res://scenes/player.tscn").instantiate()
	add_child_autofree(body)
	body.isTreasure = false

	body.remove_from_group("player")

	treasure._on_area_2d_body_entered(body)

	assert_false(body.isTreasure)
	assert_false(treasure.is_queued_for_deletion())
