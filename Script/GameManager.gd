extends Node

# --- Player stats ---
var player1_lives: int = 2
var player2_lives: int = 2
var player_coins: int = 0
var player_keys: int = 0

# --- Signals ---
signal game_over
signal player_died_signal(player_id)
signal player_respawned(player_id)
signal player_lives_changed(player_id, new_lives)
signal player_coins_changed(new_coins)
signal player_keys_changed(new_keys)

@export var respawn_delay: float = 1.0
@export var respawn_offset: float = 50.0  # المسافة اللي يحاول يرسبن فيها

# --- Map bounds ---
@export var map_top_left: Vector2 = Vector2(0, 0)
@export var map_size: Vector2 = Vector2(1024, 768)

# --- Player lives ---
func get_player_lives(player_id: int) -> int:
	return player1_lives if player_id == 1 else player2_lives

func player_died(player_id: int) -> void:
	if player_id == 1:
		player1_lives = max(0, player1_lives - 1)
		emit_signal("player_lives_changed", 1, player1_lives)
	elif player_id == 2:
		player2_lives = max(0, player2_lives - 1)
		emit_signal("player_lives_changed", 2, player2_lives)

	if player1_lives <= 0 or player2_lives <= 0:
		check_game_over()
	else:
		var respawn_timer = get_tree().create_timer(respawn_delay)
		respawn_timer.timeout.connect(player_respawn.bind(player_id))
		emit_signal("player_died_signal", player_id)

# --- Respawn helpers ---
func get_respawn_position(living_player_pos: Vector2) -> Vector2:
	var offsets = [
		Vector2(respawn_offset, 0),    # يمين
		Vector2(-respawn_offset, 0),   # يسار
		Vector2(0, respawn_offset),    # تحت
		Vector2(0, -respawn_offset)    # فوق
	]

	for off in offsets:
		var pos = living_player_pos + off
		pos.x = clamp(pos.x, map_top_left.x, map_top_left.x + map_size.x)
		pos.y = clamp(pos.y, map_top_left.y, map_top_left.y + map_size.y)
		
		if pos.x > map_top_left.x and pos.x < map_top_left.x + map_size.x and \
		   pos.y > map_top_left.y and pos.y < map_top_left.y + map_size.y:
			return pos

	# لو ما لقى مكان مناسب، يرسبن فوق اللاعب الثاني مباشرة
	return living_player_pos

func player_respawn(player_id_to_respawn: int) -> void:
	var dead_player: Node = null
	var living_player: Node = null

	for p in get_tree().get_nodes_in_group("players"):
		if p.player_id == player_id_to_respawn:
			dead_player = p
		elif not p.is_dead:
			living_player = p

	if not dead_player:
		print("Error: Could not find player to respawn.")
		return

	var spawn_position: Vector2 = dead_player.initial_position
	if living_player:
		spawn_position = get_respawn_position(living_player.global_position)

	dead_player.respawn(spawn_position)
	emit_signal("player_respawned", player_id_to_respawn)

# --- Game Over ---
func check_game_over() -> void:
	emit_signal("game_over")
	get_tree().change_scene_to_file("res://Scenes/game_over_screen.tscn")  

# --- Coins ---
func get_player_coins() -> int:
	return player_coins

func collect_coin() -> void:
	player_coins += 1
	emit_signal("player_coins_changed", player_coins)

# --- Keys ---
func get_player_keys() -> int:
	return player_keys

func collect_key() -> void:
	player_keys += 1
	emit_signal("player_keys_changed", player_keys)

# --- Reset game ---
func reset() -> void:
	player1_lives = 2
	player2_lives = 2
	player_coins = 0
	player_keys = 0
	
	emit_signal("player_lives_changed", 1, player1_lives)
	emit_signal("player_lives_changed", 2, player2_lives)
	emit_signal("player_coins_changed", player_coins)
	emit_signal("player_keys_changed", player_keys)
	
	print("Game state has been reset!")
