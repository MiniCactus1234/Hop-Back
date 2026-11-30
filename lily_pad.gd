extends StaticBody2D

@export var bounce_strength: float = -700.0
var is_alive: bool = false
signal came_alive

@onready var visual: Node2D = $Visual
@onready var grey_sprite: Sprite2D = $Visual/GreySprite
@onready var colour_sprite: Sprite2D = $Visual/ColourSprite

func _ready() -> void:
	colour_sprite.modulate.a = 0.0

func bounce() -> float:
	if not is_alive:
		come_alive()
	# Little squash so the pad reacts to the frog
	var squash := create_tween()
	squash.tween_property(visual, "scale", Vector2(1.3, 0.7), 0.06)
	squash.tween_property(visual, "scale", Vector2.ONE, 0.12)
	return bounce_strength

func come_alive() -> void:
	is_alive = true
	came_alive.emit()
	if $AudioStreamPlayer2D.stream:
		$AudioStreamPlayer2D.play()
	# cross-fade from the grey drawing to the colour one
	var fade := create_tween().set_parallel()
	fade.tween_property(colour_sprite, "modulate:a", 1.0, 0.4)
	fade.tween_property(grey_sprite, "modulate:a", 0.0, 0.4)
