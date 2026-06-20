extends Area2D

@export var required_coins: int = 13    # عدد الكوينز المطلوب
@export var required_keys: int = 2      # عدد المفاتيح المطلوب

@onready var game_manager = get_node("/root/GameManager")
@onready var message_label = $Message   # Label أو Control لعرض الرسالة

func _ready():
	message_label.visible = false

func _on_body_entered(body):
	if not body.is_in_group("players"):
		return

	var current_coins = game_manager.get_player_coins()
	var current_keys = game_manager.get_player_keys()

	if current_coins >= required_coins and current_keys >= required_keys:
		win_game()
	else:
		show_message("You must collect all coins and keys!")

func win_game():
	# تأجيل تغيير المشهد لتجنب مشاكل الفيزياء
	call_deferred("_go_to_win_scene")

func _go_to_win_scene():
	get_tree().change_scene_to_file("res://Scenes/win_screen.tscn")

func show_message(text: String):
	message_label.text = text
	message_label.visible = true
	# إخفاء الرسالة بعد 2 ثانية
	var t = get_tree().create_timer(2.0)
	t.timeout.connect(func(): message_label.visible = false)
