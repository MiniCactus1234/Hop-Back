extends Area2D
@export_file("*.tscn") var next_level: String
var is_open: bool = false
func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$OpenSprite.modulate.a = 0.0
func open() -> void:
	is_open = true
	var tween = create_tween().set_parallel()
	tween.tween_property($OpenSprite, "modulate:a", 1.0, 0.3)
	tween.tween_property($ClosedSprite, "modulate:a", 0.0, 0.3)
func _on_body_entered(body):
	if body.name == "Frog" and is_open:
		save_progress()
		if next_level != "":
			get_tree().change_scene_to_file(next_level)

# Works out the level number from the file name (level_3.tscn -> 3)
func save_progress() -> void:
	var file_name: String = get_tree().current_scene.scene_file_path.get_file()
	if file_name.begins_with("level_"):
		var number := file_name.trim_prefix("level_").get_basename().to_int()
		GameData.finish_level(number)
