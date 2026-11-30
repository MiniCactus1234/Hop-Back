extends Control


func _ready() -> void:
	$VBoxContainer/MenuButton.pressed.connect(_on_menu_button_pressed)


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
