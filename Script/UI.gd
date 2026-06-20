extends CanvasLayer


# --- قلوب اللاعب 1 ---
@onready var hearts_p1 = [
	$HBoxContainer/Player1_UI/P1_Heart1,
	$HBoxContainer/Player1_UI/P1_Heart2
]

# --- قلوب اللاعب 2 ---
@onready var hearts_p2 = [
	$HBoxContainer/Player2_UI/P2_Heart2,
	$HBoxContainer/Player2_UI/P2_Heart2
]



# --- UI العملات والمفاتيح ---
@onready var coin_label = $"HBoxContainer/Player1_UI/C/CoinLabel"
@onready var key_label = $"HBoxContainer/Player2_UI/K/KeyLabel"

# --- صور القلوب ---
@onready var full_heart_texture_p1 = preload("res://Ui/blueheartt.png")
@onready var full_heart_texture_p2 = preload("res://Ui/pink heart.png")
@onready var empty_heart_texture = preload("res://Ui/emptyheart-removebg-preview.png")

# --- GameManager ---
@onready var GameManager = get_node("/root/GameManager")

func _process(_delta):
	update_hearts()
	update_coins()
	update_keys()

func update_hearts():
	for i in range(hearts_p1.size()):
		var heart_sprite = hearts_p1[i]
		if heart_sprite:
			heart_sprite.texture = full_heart_texture_p1 if i < GameManager.player1_lives else empty_heart_texture

	for i in range(hearts_p2.size()):
		var heart_sprite = hearts_p2[i]
		if heart_sprite:
			heart_sprite.texture = full_heart_texture_p2 if i < GameManager.player2_lives else empty_heart_texture

func update_coins():
	if coin_label:
		coin_label.text =  str(GameManager.player_coins) +"/13" 

func update_keys():
	if key_label:
		key_label.text = str(GameManager.player_keys)+"/2"
