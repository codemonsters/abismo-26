extends CharacterBody3D
signal disparando

@export var life_percentage := 100
@export var speed := 4.0
@export var jump_power := 1.5
@export var input: PlayerInput

# vamos a hacer que pueda tener armas
var weapons = [
	nothing,
	pistol,
	principal_w
]
var pistol = ""
var nothing = ""
var principal_w = ""
var weapon = 0

var held_wep_stats: Firearm = null

# Daño recibido fuera del tick de rollback (señales de colisión).
# Se aplica en el siguiente _rollback_tick para que netfox lo registre en el estado.
var _pending_damage := 0
var _pending_knockback = null



func _ready():
	position = Vector3(0, 7, 0)
	
	if input == null:
		input = $Input
		

func _process(_delta):
	# Solo el pingüino de este jugador actualiza la barra de vida del HUD
	if input != null and input.is_multiplayer_authority():
		var bar = get_node_or_null("/root/Main/ScreenRoot/current_screen/Environment/Camera3D/hud_canva/ProgressBar")
		if bar != null:
			bar.value = life_percentage


func _rollback_tick(delta, _tick, _is_fresh):
	if _pending_knockback != null:
		life_percentage -= _pending_damage
		velocity = _pending_knockback
		_pending_damage = 0
		_pending_knockback = null

	var gravity = get_parent().get_node("/root/Main/ScreenRoot/current_screen").gravity
	var current_level_number = get_parent().get_node("/root/Main/ScreenRoot/current_screen").current_level_number
	
	if current_level_number == 0:
		# Add the gravity.
		if not is_on_floor():
			velocity.y -= gravity * delta

		var input_dir = input.movement
		var direction = (transform.basis * Vector3(0, 0, input_dir.z)).normalized()
		if direction:
			velocity.z = direction.z * speed
			if is_on_floor():
				if weapon == 0:
					$blockbench_export/AnimationPlayer.play("walk")
				elif weapon == 1 or weapon == 2:
					$blockbench_export/AnimationPlayer.play("walk with gun")
		else:
			velocity.z = move_toward(velocity.z, 0, speed)
			if is_on_floor():
				if weapon == 0:
					$blockbench_export/AnimationPlayer.play("stand by")
				elif weapon == 1 or weapon == 2:
					$blockbench_export/AnimationPlayer.play("stand by with gun")
		
		if velocity.z < 0:
			$blockbench_export.rotation_degrees.y = 0
		elif velocity.z > 0:
			$blockbench_export.rotation_degrees.y = -180
			
		if is_on_floor():
			
			if input.jump_pressed:
				if weapon == 0:
					$blockbench_export/AnimationPlayer.play("jump")
				elif weapon == 1 or weapon == 2:
					$blockbench_export/AnimationPlayer.play("jump with gun")
				if is_on_wall():
					velocity.y = jump_power
				else:
					velocity.y = jump_power
	elif current_level_number >= 1:
		# Add the gravity.
		print(sin(($blockbench_export.rotation_degrees.x + 90) / 180 * 3.141592) * speed)
		if not is_on_floor():
			velocity.y -= gravity * delta
		if input.swim_forward:
			if velocity.y < 5 and velocity.y > -5:
				velocity.y = delta * velocity.y + sin(($blockbench_export.rotation_degrees.x + 90) / 180 * 3.141592) * speed * 0.75 
			if velocity.z < 3 and velocity.z > -3:
				velocity.z += -cos(($blockbench_export.rotation_degrees.x + 90) / 180 * 3.141592) * speed
			if weapon == 0:
				$blockbench_export/AnimationPlayer.play("swim")
			elif weapon == 1 or weapon == 2:
				$blockbench_export/AnimationPlayer.play("swim with gun")
		else:
			velocity.z = move_toward(velocity.z, 0, speed)
			if weapon == 0:
				$blockbench_export/AnimationPlayer.play("stand by water")
			elif weapon == 1 or weapon == 2:
				$blockbench_export/AnimationPlayer.play("stand by with gun")
	
		$blockbench_export.rotation_degrees.x += 8 * input.swim_turn
		velocity.z = velocity.z * 0.95
		
		#if is_on_floor():
			#if Input.is_action_pressed("up_arrow"):
				#if weapon == 0:
					#$blockbench_export/AnimationPlayer.play("jump")
				#elif weapon == 1 or weapon == 2:
					#$blockbench_export/AnimationPlayer.play("jump with gun")
				#if is_on_wall():
					#velocity.y = jump_power
				#else:
					#velocity.y = jump_power
				
	weapon = input.weapon_slot
	
	# vamos a hacer que puedas disparar
	if input.is_firing:
		disparando.emit()
	
	# move_and_slide assumes physics delta
	# multiplying velocity by NetworkTime.physics_factor compensates for it
	velocity *= NetworkTime.physics_factor
	
	# reducir velocidad en el eje X para evitar "drifting"

	velocity.x = velocity.x * 0.95
	move_and_slide()
	
	global_position.x = 0
	velocity /= NetworkTime.physics_factor


func apply_damage(damage_percentage, vector):
	# El servidor decide el daño; la vida y la velocidad llegan a los clientes
	# como estado sincronizado (state_properties del RollbackSynchronizer).
	if not multiplayer.is_server():
		return
	_pending_damage += damage_percentage
	_pending_knockback = vector
