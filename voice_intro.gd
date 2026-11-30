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
@export var letter_time: float = 0.06   # seconds per letter
@export var comma_pause: float = 0.15
@export var stop_pause: float = 0.35    # after . ? !

var index: int = 0
var asking_name: bool = false
var typing_now: bool = false
var line_id: int = 0   # changes every new line, so an old typing loop knows to stop
var leaving: bool = false


func _ready() -> void:
	$NameEdit.visible = false
	$NameEdit.text_submitted.connect(_on_name_submitted)
	start_snoring()
	show_line()


# z z z floats up and fades, over and over
func start_snoring() -> void:
	var start_y: float = $Zzz.position.y
	var snore := create_tween().set_loops()
	snore.tween_property($Zzz, "position:y", start_y - 20, 1.2)
	snore.parallel().tween_property($Zzz, "modulate:a", 0.0, 1.2)
	snore.tween_callback(func():
		$Zzz.position.y = start_y
		$Zzz.modulate.a = 1.0)


func _input(event: InputEvent) -> void:
	if asking_name:
		return   # let the player type their name

	if event.is_action_pressed("ui_cancel"):
		go_on()   # Esc skips
		return

	if event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton):
		if typing_now:
			# still typing: show the whole line at once
			typing_now = false
			line_id += 1
			$Text.visible_characters = -1
			after_typing()
		else:
			next_line()


func show_line() -> void:
	var line := lines[index].replace("{name}", GameData.player_name)
	$Text.text = line
	$Text.visible_characters = 0
	type_line(line)


# Types one letter at a time, with little pauses after punctuation
func type_line(line: String) -> void:
	line_id += 1
	var my_id := line_id
	typing_now = true

	for i in line.length():
		$Text.visible_characters = i + 1

		var letter := line[i]
		if letter != " " and i % 2 == 0 and $Blip.stream:
			$Blip.play()

		var wait := letter_time
		if letter == ",":
			wait = comma_pause
		elif letter in [".", "?", "!"]:
			wait = stop_pause

		await get_tree().create_timer(wait).timeout
		if my_id != line_id:
			return   # skipped or moved on

	typing_now = false
	after_typing()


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

	# the name colours in, then disappears
	$NameEdit.editable = false
	$NameEdit.modulate = Color(0.6, 0.6, 0.6)
	var colour_in := create_tween()
	colour_in.tween_property($NameEdit, "modulate", Color(0.4, 1.0, 0.5), 0.6)
	await colour_in.finished

	$NameEdit.visible = false
	$NameEdit.modulate = Color.WHITE
	$NameEdit.editable = true
	$NameEdit.release_focus()
	asking_name = false
	next_line()


func next_line() -> void:
	show_splash(index)
	index += 1
	if index >= lines.size():
		go_on()
	else:
		show_line()


# Each finished line brings a bit of colour back
func show_splash(i: int) -> void:
	if i >= $Splashes.get_child_count():
		return
	var splash: Control = $Splashes.get_child(i)
	splash.scale = Vector2(0.6, 0.6)
	var pop := create_tween().set_parallel()
	pop.tween_property(splash, "modulate:a", 1.0, 0.5)
	pop.tween_property(splash, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func go_on() -> void:
	if leaving:
		return
	leaving = true
	set_process_input(false)
	line_id += 1   # stop any typing still going

	# the frog wakes up with a little hop
	$Zzz.visible = false
	var frog_y: float = $SleepyFrog.position.y
	var hop := create_tween()
	hop.tween_property($SleepyFrog, "position:y", frog_y - 25, 0.15).set_ease(Tween.EASE_OUT)
	hop.tween_property($SleepyFrog, "position:y", frog_y, 0.15).set_ease(Tween.EASE_IN)
	await hop.finished

	get_tree().change_scene_to_file("res://intro.tscn")
