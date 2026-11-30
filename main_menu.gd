
extends Control

var hat_names = [
	"none",
	"top hat",
	"flower crown",
    "leaf"
]
func _ready() -> void:
	$VBoxContainer/PlayButton.pressed.connect(_on_play_button_pressed)
	$VBoxContainer/HatButton.pressed.connect(_on_hat_button_pressed)
	$VBoxContainer/ContinueButton.pressed.connect(_on_continue_button_pressed)
	$VBoxContainer/NameEdit.text_changed.connect(_on_name_changed)

	$VBoxContainer/NameEdit.text = GameData.player_name
	$VBoxContainer/ContinueButton.visible = GameData.level_reached > 1
	update_hat_button()
	update_name_label()


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://voice_intro.tscn")
func _on_hat_button_pressed() -> void:
	GameData.hat = (GameData.hat + 1) % 4
	update_hat_button()
	GameData.save_game()
func update_hat_button() -> void:
	$VBoxContainer/HatButton.text = "Hat: " + hat_names[GameData.hat]


func _on_continue_button_pressed() -> void:
	get_tree().change_scene_to_file("res://level_%d.tscn" % GameData.level_reached)


func _on_name_changed(new_text: String) -> void:
	GameData.player_name = new_text
	GameData.save_game()
	update_name_label()


func update_name_label() -> void:
	var shown := GameData.player_name
	if shown.strip_edges() == "":
		shown = "Froggy"
	$VBoxContainer/NameLabel.text = shown
