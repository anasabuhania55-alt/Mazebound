extends Area2D

func _ready() -> void:
	add_to_group("Traps")             # Make sure player can detect
	collision_layer = 6               # Trap layer
	collision_mask = 2                # Detect Player Hurtbox
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("players") and body.has_method("play_death"):
		body.play_death()            # Kill the player
