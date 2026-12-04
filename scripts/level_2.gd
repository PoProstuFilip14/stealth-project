extends Node2D

var chasers = 0

func _ready() -> void:
	Game.current_level = "res://scenes/levels/level_2.tscn"
	Game.save_game()

func finish_level():
	get_tree().change_scene_to_file("res://scenes/victory_screen.tscn")
	queue_free()
