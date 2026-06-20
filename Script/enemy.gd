# Enemy.gd (Final Debug Test)
extends CharacterBody2D

# ... (all the code at the top is the same) ...
@export var speed: float = 14.0
@export var attack_distance: float = 20.0
@export var chase_distance: float = 100.0
@export var attack_cooldown: float = 1.0

@onready var sprite: AnimatedSprite2D = $sprite
@onready var attack_area_R: Area2D = $AttackAreaR
@onready var attack_area_L: Area2D = $AttackAreaL

var target: CharacterBody2D = null
var last_attack_time: float = -100.0
var is_dead: bool = false
var is_attacking: bool = false
var facing_direction: String = "R"

func _ready() -> void:
	add_to_group("Enemies")
	attack_area_R.body_entered.connect(_on_attack_area_body_entered)
	attack_area_L.body_entered.connect(_on_attack_area_body_entered)
	sprite.animation_finished.connect(_on_animation_finished)
	_disable_all_attack_areas()

# ... (physics_process, find_target, etc. are all the same) ...

func _physics_process(_delta: float) -> void:
	if is_dead or is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	_find_target()
	if target:
		var to_target = target.global_position - global_position
		if to_target.x < 0:
			facing_direction = "L"
		else:
			facing_direction = "R"
		if to_target.length() <= attack_distance:
			velocity = Vector2.ZERO
			_attack()
		elif to_target.length() < chase_distance:
			velocity = to_target.normalized() * speed
			sprite.play("Walk" + facing_direction)
		else:
			velocity = Vector2.ZERO
			sprite.play("Idle" + facing_direction)
			target = null
	else:
		velocity = Vector2.ZERO
		sprite.play("Idle" + facing_direction)
	move_and_slide()

func _find_target() -> void:
	var best_d = chase_distance
	var potential_target = null
	for p in get_tree().get_nodes_in_group("players"):
		if p is CharacterBody2D and not p.is_dead:
			var d = p.global_position.distance_to(global_position)
			if d < best_d:
				best_d = d
				potential_target = p
	target = potential_target

func _attack() -> void:
	var now = Time.get_ticks_msec() / 1000.0
	if now - last_attack_time < attack_cooldown:
		return
	last_attack_time = now
	is_attacking = true
	sprite.play("Attack" + facing_direction)

	# Delay before enabling hitbox (adjust 0.3 to match swing frame)
	await get_tree().create_timer(0.8).timeout
	if not is_dead: # make sure enemy didn’t die mid-animation
		if facing_direction == "L":
			attack_area_L.monitoring = true
		else:
			attack_area_R.monitoring = true

	# Active window for the attack (adjust 0.2 for how long hitbox stays)
	await get_tree().create_timer(0.2).timeout
	_disable_all_attack_areas()

	# Reset state after attack
	if not is_dead:
		is_attacking = false
		sprite.play("Idle" + facing_direction)

func _disable_all_attack_areas() -> void:
	attack_area_R.monitoring = false
	attack_area_L.monitoring = false

func receive_hit() -> void:
	if is_dead: return
	_die()

func _die() -> void:
	is_dead = true
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	_disable_all_attack_areas()
	sprite.play("Death" + facing_direction)

# --- THIS IS THE IMPORTANT PART ---
func _on_attack_area_body_entered(body: Node) -> void:
	# This message will print WHENEVER the attack area touches ANY physics body.
	print("!!! ENEMY ATTACK AREA DETECTED A BODY NAMED: ", body.name, " !!!")
	
	# The original logic is still here.
	if is_attacking and body.is_in_group("players") and body.has_method("play_death"):
		print("SUCCESS: Body is a player. Calling play_death().")
		body.play_death()

func _on_animation_finished() -> void:
	if sprite.animation.begins_with("Attack"):
		is_attacking = false
		_disable_all_attack_areas()
		if not is_dead:
			sprite.play("Idle" + facing_direction)
	elif sprite.animation.begins_with("Death"):
		queue_free()
