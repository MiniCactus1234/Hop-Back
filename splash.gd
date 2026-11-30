extends Control

@export var fade_time: float = 0.8
@export var hold_time: float = 1.2

var leaving: bool = false


func _ready() -> void:
	$Label.modulate.a = 0.0

	var tween := create_tween()
	tween.tween_property($Label, "modulate:a", 1.0, fade_time)
	tween.tween_interval(hold_time)
	tween.tween_property($Label, "modulate:a", 0.0, fade_time)
	tween.tween_callback(go_to_menu)


# Skip with any key or click
func _input(event: InputEvent) -> void:
	if event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton):
		go_to_menu()


func go_to_menu() -> void:
	if leaving:
		return
	leaving = true
	get_tree().change_scene_to_file("res://main_menu.tscn")
