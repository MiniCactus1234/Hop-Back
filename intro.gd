extends Control

# Write your 4 sentences here (or in the Inspector)
@export var pages: Array[String] = [
	"Long ago, the Frog God grew angry and took every colour from the pond as punishment.",
	"One spring, a single colourful frog hatched... but for a whole year, nothing changed. He mostly napped.",
	"Then, digging through Grandpa's old vault, he found a dusty scroll: the Colour Prophecy.",
	"With the last colour shard in his pocket, our not-so-brave frog hopped off on his journey.",
]
# Pictures for each page, same order (leave empty for now)
@export var pictures: Array[Texture2D] = []

var index: int = 0


func _ready() -> void:
	show_page()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		start_game()   # Esc skips the whole intro
	elif event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton):
		next_page()


func next_page() -> void:
	index += 1
	if index >= pages.size():
		start_game()
	else:
		show_page()


func show_page() -> void:
	$Label.text = pages[index]
	if index < pictures.size():
		$Picture.texture = pictures[index]
	else:
		$Picture.texture = null

	# little fade in for each page
	$Label.modulate.a = 0.0
	create_tween().tween_property($Label, "modulate:a", 1.0, 0.4)


func start_game() -> void:
	set_process_input(false)
	get_tree().change_scene_to_file("res://level_1.tscn")
