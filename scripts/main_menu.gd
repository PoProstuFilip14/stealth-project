extends Node2D


@onready var continueButton = $MainMenuUI/Menu/ContinueButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print_orphan_nodes()
	Game.load_game()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if Game.current_level == "res://scenes/levels/level_1.tscn":
		continueButton.disabled = true


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_new_game_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/level_1.tscn")
	queue_free()


func _on_continue_button_pressed() -> void:
	if Game.current_level != "res://scenes/levels/level_1.tscn":
		get_tree().change_scene_to_file(Game.current_level)
		queue_free()
