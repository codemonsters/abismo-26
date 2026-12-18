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

# Animación que debe verse. Se decide en _rollback_tick y se sincroniza como estado,
# así todos los ordenadores ven la misma animación aunque no simulen a este pingüino.
var anim := "stand by"
var _shown_anim := ""

# Daño recibido fuera del tick de rollback (señales de colisión), indexado por tick:
# { tick: [daño, retroceso] }. Al ir ligado a un tick, se vuelve a aplicar
# si netfox resimula ese tick (antes se perdía al resimular).
var _damage_by_tick := {}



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

	# Reproducir la animación sincronizada (fuera del rollback, que se resimula varias veces)
	# (se compara con la última pedida, no con current_animation, para no repetir
	# en bucle animaciones que no son cíclicas, como el salto)
	if _shown_anim != anim:
		_shown_anim = anim
		$blockbench_export/AnimationPlayer.play(anim)


func _rollback_tick(delta, tick, _is_fresh):
	# is_on_floor() solo se actualiza al llamar a move_and_slide(); al resimular un tick
	# pasado guardaría el valor del último tick, así que lo recalculamos.
	_force_update_is_on_floor()

	if _damage_by_tick.has(tick):
		life_percentage -= _damage_by_tick[tick][0]
		velocity = _damage_by_tick[tick][1]
	for t in _damage_by_tick.keys():
		if t < tick - NetworkRollback.history_limit:
			_damage_by_tick.erase(t)

	weapon = input.weapon_slot
	var gun_suffix = " with gun" if weapon == 1 or weapon == 2 else ""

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
				anim = "walk" + gun_suffix
		else:
			velocity.z = move_toward(velocity.z, 0, speed)
			if is_on_floor():
				anim = "stand by" + gun_suffix
		
		if velocity.z < 0:
			$blockbench_export.rotation_degrees.y = 0
		elif velocity.z > 0:
			$blockbench_export.rotation_degrees.y = -180
			
		if is_on_floor():
			
			if input.jump_pressed:
				anim = "jump" + gun_suffix
				if is_on_wall():
					velocity.y = jump_power
				else:
					velocity.y = jump_power
	elif current_level_number >= 1:
		# Add the gravity.
		if not is_on_floor():
			velocity.y -= gravity * delta
		if input.swim_forward:
			if velocity.y < 5 and velocity.y > -5:
				velocity.y = delta * velocity.y + sin(($blockbench_export.rotation_degrees.x + 90) / 180 * 3.141592) * speed * 0.75 
			if velocity.z < 3 and velocity.z > -3:
				velocity.z += -cos(($blockbench_export.rotation_degrees.x + 90) / 180 * 3.141592) * speed
			anim = "swim" + gun_suffix
		else:
			velocity.z = move_toward(velocity.z, 0, speed)
			anim = "stand by water" if gun_suffix == "" else "stand by with gun"
	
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


func _force_update_is_on_floor():
	var old_velocity = velocity
	velocity = Vector3.ZERO
	move_and_slide()
	velocity = old_velocity


func apply_damage(damage_percentage, vector):
	# El servidor decide el daño; la vida y la velocidad llegan a los clientes
	# como estado sincronizado (state_properties del RollbackSynchronizer).
	if not multiplayer.is_server():
		return
	# Se aplicará al simular el tick actual (y en cada resimulación de ese tick)
	var t = NetworkTime.tick
	if _damage_by_tick.has(t):
		_damage_by_tick[t][0] += damage_percentage
		_damage_by_tick[t][1] = vector
	else:
		_damage_by_tick[t] = [damage_percentage, vector]
