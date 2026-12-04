extends Node


const SAVE_PATH = "user://savegame.save"
var current_level = "res://scenes/levels/level_1.tscn"


func save_game():
	var save_file = ConfigFile.new()
	save_file.set_value("level", "current_level", current_level)
	var err = save_file.save(SAVE_PATH)
	
	if err != OK:
		print("An error occurred while saving the game")
	else:
		print("Saving game.")

func load_game():
	var save_file = ConfigFile.new()
	var err = save_file.load(SAVE_PATH)

	if err == OK:
		print("Loading game.")
		
		var saved_level = save_file.get_value("level", "current_level", "res://scenes/levels/level_1.tscn")
		current_level = saved_level
	else:
		print("An error occurred while loading the game")
