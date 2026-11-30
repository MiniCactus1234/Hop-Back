
extends Node

# Remembers which hat the frog has chosen
# 0 = no hat
# 1 = top hat
# 2 = flower crown
# 3 = another hat

var hat: int = 0
var player_name: String = "Froggy"
var level_reached: int = 1

const SAVE_PATH := "user://save.cfg"
const LAST_LEVEL := 5


func _ready() -> void:
	load_game()


func save_game() -> void:
	var file := ConfigFile.new()
	file.set_value("player", "name", player_name)
	file.set_value("player", "hat", hat)
	file.set_value("progress", "level_reached", level_reached)
	file.save(SAVE_PATH)


func load_game() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) == OK:
		player_name = file.get_value("player", "name", player_name)
		hat = file.get_value("player", "hat", hat)
		level_reached = file.get_value("progress", "level_reached", level_reached)


# Call when a level is finished. Only goes up, never down.
func finish_level(level_number: int) -> void:
	var next := mini(level_number + 1, LAST_LEVEL)
	if next > level_reached:
		level_reached = next
		save_game()
