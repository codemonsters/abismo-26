extends Node
class_name PlayerInput

var movement: Vector3 = Vector3.ZERO
var jump_pressed := false
var swim_forward := false
var swim_turn := 0.0
var weapon_slot := 0
var is_firing := false

func _ready():
	NetworkTime.before_tick_loop.connect(_gather)

func _gather():
	if not is_multiplayer_authority():
		return
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	#var mx = Input.get_axis("ui_left", "ui_right")
	var mz = Input.get_axis("ui_right", "ui_left")
	movement = Vector3(0, 0, mz)
	jump_pressed = Input.is_action_pressed("up_arrow")
	swim_forward = Input.is_action_pressed("ui_up")
	swim_turn = Input.get_axis("ui_right", "ui_left")
	if Input.is_action_pressed("slot1"):
		weapon_slot = 1
	elif Input.is_action_pressed("slot2"):
		weapon_slot = 2
	else:
		weapon_slot = 0
	is_firing = Input.is_action_pressed("disparar")
