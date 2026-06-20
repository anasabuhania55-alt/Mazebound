extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_range_R: Area2D = $AttackRangeR
@onready var attack_range_L: Area2D = $AttackRangeL
@onready var attack_range_U: Area2D = $AttackRangeU
@onready var attack_range_D: Area2D = $AttackRangeD
@onready var hurtbox: Area2D = $Hurtbox
@onready var GameManager = get_node("/root/GameManager")
@onready var sword_sound: AudioStreamPlayer2D = $SwordSound
@onready var lose_heart_sound: AudioStreamPlayer2D = $LoseHeart

var player_id: int = 1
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

# 🗡 تشغيل الصوت بنفس مدة أنميشن السيف
func play_attack() -> void:
	if is_attacking or is_dead: 
		return
	is_attacking = true
	var anim_name = "Attack " + last_direction
	animated_sprite.play(anim_name)
	_enable_attack_range(last_direction)
	
	if sword_sound:
		sword_sound.play()
		
	# احسب مدة الأنميشن وشغّل التايمر لنفس المدة
	var sprite_frames = animated_sprite.sprite_frames
	var frame_count = sprite_frames.get_frame_count(anim_name)
	var fps = sprite_frames.get_animation_speed(anim_name)
	var attack_length = frame_count / fps
	
	await get_tree().create_timer(attack_length).timeout
	is_attacking = false
	_disable_all_attack_ranges()
	play_idle()

func _enable_attack_range(direction: String) -> void:
	_disable_all_attack_ranges()
	var target: Area2D
	match direction:
		"R": target = attack_range_R
		"L": target = attack_range_L
		"D": target = attack_range_D
		"U": target = attack_range_U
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
	if is_dead: 
		return
	if body.is_in_group("Coins"):
		collect_coin()
		body.queue_free()
	elif body.is_in_group("Traps"):
		play_death()

func collect_coin() -> void:
	GameManager.collect_coin(player_id)

# 💔 تشغيل صوت خسارة القلب بنفس مدة أنميشن الموت
func play_death() -> void:
	if is_dead: 
		return
	is_dead = true
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	var anim_name = "Death " + last_direction
	animated_sprite.play(anim_name)
	
	if lose_heart_sound:
		lose_heart_sound.play()
	
	var sprite_frames = animated_sprite.sprite_frames
	var frame_count = sprite_frames.get_frame_count(anim_name)
	var fps = sprite_frames.get_animation_speed(anim_name)
	var death_length = frame_count / fps
	
	await get_tree().create_timer(death_length).timeout
	GameManager.player_died(player_id)

func respawn(spawn_position: Vector2) -> void:
	is_dead = false
	global_position = spawn_position
	set_collision_layer_value(1, true)
	set_collision_mask_value(1, true)
	play_idle()
