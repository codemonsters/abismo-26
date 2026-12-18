extends Node2D

@onready var _animated_intro = $AnimatedSprite2D

var next_scene

signal change_screen_requested(scene, next_scene)

func _process(delta: float) -> void:
	_animated_intro.play("intro")

func _on_timer_timeout() -> void:
	emit_signal("change_screen_requested", next_scene, null)

func _input(event: InputEvent) -> void:
	# Skip intro on space or click
	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed):
		_on_timer_timeout()

func _intro_animation_finished() -> void:
	_animated_intro.stop()
