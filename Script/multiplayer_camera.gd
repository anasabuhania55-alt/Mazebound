class_name MultiplayerCamera
extends Camera2D

# Camera settings
const FRAME_MARGIN: int = 128
const MIN_ZOOM: float = 4
const MAX_ZOOM: float = 4


# Array to store all active players
var player_characters: Array[Node2D] = []

@onready var viewport_size: Vector2 = get_viewport_rect().size

func _ready():
	# Automatically find all players in the "players" group
	player_characters.clear()
	for pc in get_tree().get_nodes_in_group("players"):
		player_characters.append(pc)

func _physics_process(delta: float):
	if not player_characters:
		return

	# Calculate center position between all players
	var new_position: Vector2 = Vector2.ZERO
	for pc in player_characters:
		new_position += pc.position
	new_position /= player_characters.size()

	# Smoothly move camera
	if position_smoothing_enabled:
		position = lerp(position, new_position, position_smoothing_speed * delta)
	else:
		position = new_position

	# Calculate bounding frame to fit all players
	var frame = Rect2(new_position, Vector2.ZERO)
	for pc in player_characters:
		frame = frame.expand(pc.position)
	frame = frame.grow_individual(FRAME_MARGIN, FRAME_MARGIN, FRAME_MARGIN, FRAME_MARGIN)

	# Adjust zoom to fit all players
	var new_zoom: float
	if frame.size.x > frame.size.y * viewport_size.aspect():
		new_zoom = clamp(viewport_size.x / frame.size.x, MAX_ZOOM, MIN_ZOOM)
	else:
		new_zoom = clamp(viewport_size.y / frame.size.y, MAX_ZOOM, MIN_ZOOM)

	zoom = lerp(zoom, Vector2.ONE * new_zoom, 0.5)
