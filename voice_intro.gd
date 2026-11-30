extends Control

# {name} gets replaced with the player's name
@export var lines: Array[String] = [
	"...Hello? Can you hear me?",
	"Don't be scared. I'm the little light inside you.",
	"What should I call you?",
	"{name}... that's a good name.",
	"The pond has been grey for so long. Let me show you why.",
]
@export var name_line: int = 2          # which line asks for the name
@export var letter_time: float = 0.03   # seconds per letter

var index: int = 0
var asking_name: bool = false
var typing: Tween


func _ready() -> void:
	$NameEdit.visible = false
	$NameEdit.text_submitted.connect(_on_name_submitted)
	show_line()


func _input(event: InputEvent) -> void:
	if asking_name:
		return   # let the player type their name

	if event.is_action_pressed("ui_cancel"):
		go_on()   # Esc skips
		return

	if event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton):
		if typing and typing.is_running():
			# still typing: show the whole line at once
			typing.kill()
			$Text.visible_characters = -1
			after_typing()
		else:
			next_line()


func show_line() -> void:
	var line := lines[index].replace("{name}", GameData.player_name)
	$Text.text = line
	$Text.visible_characters = 0

	typing = create_tween()
	typing.tween_method(set_letters, 0, line.length(), line.length() * letter_time)
	typing.tween_callback(after_typing)


func set_letters(count: int) -> void:
	if count != $Text.visible_characters and count % 2 == 0 and $Blip.stream:
		$Blip.play()
	$Text.visible_characters = count


func after_typing() -> void:
	if index == name_line and not asking_name:
		asking_name = true
		$NameEdit.text = GameData.player_name
		$NameEdit.visible = true
		$NameEdit.grab_focus()
		$NameEdit.select_all()


func _on_name_submitted(new_name: String) -> void:
	if new_name.strip_edges() == "":
		return   # need a name!
	GameData.player_name = new_name.strip_edges()
	GameData.save_game()
	$NameEdit.visible = false
	$NameEdit.release_focus()
	asking_name = false
	next_line()


func next_line() -> void:
	index += 1
	if index >= lines.size():
		go_on()
	else:
		show_line()


func go_on() -> void:
	set_process_input(false)
	get_tree().change_scene_to_file("res://intro.tscn")
