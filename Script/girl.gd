# player.gd (Corrected with Respawn Logic)
extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_range_R: Area2D = $AttackRangeR
@onready var attack_range_L: Area2D = $AttackRangeL
@onready var attack_range_U: Area2D = $AttackRangeU
@onready var attack_range_D: Area2D = $AttackRangeD
@onready var hurtbox: Area2D = $Hurtbox
@onready var GameManager = get_node("/root/GameManager")

var player_id: int = 2
var last_direction: String = "D"
var is_dead: bool = false
var is_attacking: bool = false
var initial_position: Vector2

const SPEED: float = 130.0

func _ready() -> void:
	add_to_group("players")
	initial_position = global_position
	_disable_all_attack_ranges()
	animated_sprite.connect("animation_finished", _on_attack_finished)

	for ar in [attack_range_R, attack_range_L, attack_range_U, attack_range_D]:
		ar.body_entered.connect(_on_attack_hit)
		ar.monitoring = false

	hurtbox.body_entered.connect(_on_hurtbox_body_entered)

func _physics_process(_delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var input_vector = Vector2(
		Input.get_axis("Move L" + str(player_id), "Move R" + str(player_id)),
		Input.get_axis("Move Up" + str(player_id), "Move Down" + str(player_id))
	).normalized()

	if Input.is_action_just_pressed("Attack" + str(player_id)):
		play_attack()

	velocity = (input_vector * SPEED) if not is_attacking else Vector2.ZERO

	if not is_dead and not is_attacking:
		if input_vector != Vector2.ZERO:
			play_run(input_vector)
		else:
			play_idle()

	move_and_slide()

func update_last_direction(input_vector: Vector2) -> void:
	if abs(input_vector.x) > abs(input_vector.y):
		last_direction = "R" if input_vector.x > 0 else "L"
	else:
		last_direction = "D" if input_vector.y > 0 else "U"

func play_run(input_vector: Vector2) -> void:
	update_last_direction(input_vector)
	animated_sprite.play("Run " + last_direction)

func play_idle() -> void:
	animated_sprite.play("Idle " + last_direction)

func play_attack() -> void:
	if is_attacking or is_dead: return
	is_attacking = true
	animated_sprite.play("Attack " + last_direction)
	_enable_attack_range(last_direction)
	$SwordSound.play()

func _enable_attack_range(direction: String) -> void:
	_disable_all_attack_ranges()
	var target: Area2D
	match direction:
		"R": target = attack_range_R
		"L": target = attack_range_L
		"D": target = attack_range_U
		"U": target = attack_range_D
	if target:
		target.monitoring = true

func _disable_all_attack_ranges() -> void:
	for ar in [attack_range_R, attack_range_L, attack_range_U, attack_range_D]:
		if ar:
			ar.monitoring = false

func _on_attack_hit(body: Node) -> void:
	if is_attacking and body.is_in_group("Enemies") and body.has_method("receive_hit"):
		body.receive_hit()

func _on_attack_finished() -> void:
	if animated_sprite.animation.begins_with("Attack"):
		is_attacking = false
		_disable_all_attack_ranges()
		play_idle()

func _on_hurtbox_body_entered(body: Node) -> void:
	if is_dead: return
	if body.is_in_group("Coins"):
		collect_coin()
		body.queue_free()
	elif body.is_in_group("Traps"):
		play_death()

func collect_coin() -> void:
	GameManager.collect_coin(player_id)

func play_death() -> void:
	if is_dead: return
	is_dead = true
	# Disable collision
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	animated_sprite.play("Death " + last_direction)
	await animated_sprite.animation_finished
	# Tell the GameManager the player has finished dying
	GameManager.player_died(player_id)

# --- NEW RESPAWN FUNCTION ---
# In your player.gd script

# --- UPDATED RESPAWN FUNCTION ---
# It now accepts a position to spawn at.
func respawn(spawn_position: Vector2) -> void:
	# Reset state
	is_dead = false
	# Use the new position provided by the GameManager
	global_position = spawn_position
	$LoseHeart.play()
	# Re-enable collision
	set_collision_layer_value(1, true)
	set_collision_mask_value(1, true)
	
	# Play idle animation
	play_idle()
