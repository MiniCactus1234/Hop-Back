extends Control

var hat_names = [
	"none",
	"top hat",
	"flower crown",
	"leaf",
]
# Hat drawings, same order as the frog's hats (without "none"). Empty for now.
@export var hats: Array[Texture2D]
# Placeholder colours until the drawings exist
var hat_colours = [
	Color(0.15, 0.15, 0.15),
	Color(1.0, 0.55, 0.75),
	Color(0.3, 0.75, 0.3),
]


func _ready() -> void:
	%PlayButton.pressed.connect(_on_play_button_pressed)
	%HatButton.pressed.connect(_on_hat_button_pressed)
	%ContinueButton.pressed.connect(_on_continue_button_pressed)
	%NameEdit.text_changed.connect(_on_name_changed)

	%NameEdit.text = GameData.player_name
	%ContinueButton.visible = GameData.level_reached > 1
	update_hat_button()
	update_name_label()


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://voice_intro.tscn")


func _on_continue_button_pressed() -> void:
	get_tree().change_scene_to_file("res://level_%d.tscn" % GameData.level_reached)


func _on_hat_button_pressed() -> void:
	GameData.hat = (GameData.hat + 1) % 4
	update_hat_button()
	GameData.save_game()


func _on_name_changed(new_text: String) -> void:
	GameData.player_name = new_text
	GameData.save_game()
	update_name_label()


func update_hat_button() -> void:
	%HatButton.text = "Hat: " + hat_names[GameData.hat]

	# Show the hat on the frog preview
	if GameData.hat == 0:
		%HatPreview.visible = false
		return
	%HatPreview.visible = true
	var i: int = GameData.hat - 1
	if i < hats.size() and hats[i]:
		%HatPreview.texture = hats[i]
		%HatPreview.self_modulate = Color.WHITE
	else:
		%HatPreview.self_modulate = hat_colours[i]


func update_name_label() -> void:
	var shown := GameData.player_name
	if shown.strip_edges() == "":
		shown = "Froggy"
	%Banner.text = shown
	%FrogName.text = shown
