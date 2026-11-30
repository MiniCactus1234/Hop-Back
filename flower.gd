extends Area2D

signal came_alive

var is_alive = false

@onready var grey_sprite: Sprite2D = $GreySprite
@onready var colour_sprite: Sprite2D = $ColourSprite


func _ready() -> void:
	colour_sprite.modulate.a = 0.0


func come_alive():
	if is_alive:
		return

	is_alive = true
	came_alive.emit()
	if $AliveSound.stream:
		$AliveSound.play()

	var fade = create_tween().set_parallel()
	fade.tween_property(colour_sprite, "modulate:a", 1.0, 0.5)
	fade.tween_property(grey_sprite, "modulate:a", 0.0, 0.5)
