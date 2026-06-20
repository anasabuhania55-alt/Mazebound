extends Area2D

signal collected

func _ready() -> void:
	add_to_group("Coins")
	collision_layer = 5
	collision_mask = 2
	body_entered.connect(_on_body_entered)
@onready var  animation_player = $AnimationPlayer2
func _on_body_entered(body: Node) -> void:
	if body.is_in_group("players"):
		GameManager.collect_coin()
		emit_signal("collected")
		animation_player.play("CollectCoin")
