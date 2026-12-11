extends Node

@export var player_scene: PackedScene
@export var spawn_root: Node

var avatars: Dictionary = {}

func _ready():
	NetworkEvents.on_client_start.connect(_handle_connected)
	NetworkEvents.on_server_start.connect(_handle_host)
	NetworkEvents.on_peer_join.connect(_handle_new_peer)
	NetworkEvents.on_peer_leave.connect(_handle_leave)
	NetworkEvents.on_client_stop.connect(_handle_stop)
	NetworkEvents.on_server_stop.connect(_handle_stop)

func _handle_connected(id: int):
	# Spawn an avatar for us
	_spawn(id)
	get_parent().get_parent().camera.target = avatars[id]

func _handle_host():
	# Spawn own avatar on host machine
	_spawn(1)
	get_parent().get_parent().camera.target = avatars[1]

func _handle_new_peer(id: int):
	# Spawn an avatar for new player
	_spawn(id)

func _handle_leave(id: int):
	if not avatars.has(id):
		return
	
	var avatar = avatars[id] as Node
	avatar.queue_free()
	avatars.erase(id)

func _handle_stop():
	# Remove all avatars on game end
	for avatar in avatars.values():
		avatar.queue_free()
	avatars.clear()

func _spawn(id: int):
	var avatar = player_scene.instantiate() as Node
	avatars[id] = avatar
	avatar.name += " #%d" % id
	# Assign authority before add_child: RollbackSynchronizer reads it in _ready().
	avatar.set_multiplayer_authority(1)
	var input = avatar.find_child("Input")
	if input != null:
		input.set_multiplayer_authority(id)
	spawn_root.add_child(avatar)

	print("Spawned avatar %s at %s" % [avatar.name, multiplayer.get_unique_id()])
	if input != null:
		print("Set input(%s) ownership to %s" % [input.name, id])
