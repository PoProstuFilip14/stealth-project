#Kod testu został napisany wykorzystując asystenta ChatGPT
extends GutTest

var entry: Node2D


func before_each() -> void:
	entry = load("res://scripts/entry.gd").new()
	add_child_autofree(entry)


func test_body_is_player() -> void:
	var body = load("res://scenes/player.tscn").instantiate()
	add_child_autofree(body)
	body.onEntry = false

	entry._on_area_2d_body_entered(body)

	assert_true(body.onEntry)


func test_body_is_not_player() -> void:
	var body = load("res://scenes/player.tscn").instantiate()
	add_child_autofree(body)
	body.onEntry = false

	body.remove_from_group("player")

	entry._on_area_2d_body_entered(body)

	assert_false(body.onEntry)
