extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.current_level = "res://scenes/levels/level_0.tscn"
	Game.save_game()


func _on_quit_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	queue_free()
